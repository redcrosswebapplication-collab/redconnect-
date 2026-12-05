import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redcross_connect/core/api.dart';
import 'package:redcross_connect/core/config.dart';
import 'package:redcross_connect/core/device_support.dart';
import 'package:redcross_connect/core/models.dart';
import 'package:redcross_connect/core/privacy_policy.dart';
import 'package:redcross_connect/core/utils.dart';
import 'package:redcross_connect/screens/appointment.dart';
import 'package:redcross_connect/screens/auth.dart';
import 'package:redcross_connect/screens/card_select.dart';
import 'package:redcross_connect/screens/gate.dart';
import 'package:redcross_connect/screens/my_requests.dart';
import 'package:redcross_connect/screens/privacy_policy.dart';
import 'package:redcross_connect/screens/shell.dart';
import 'package:redcross_connect/widgets/brand.dart';
import 'package:redcross_connect/widgets/common.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('loading view shows animated skeleton placeholders', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LoadingView())),
    );
    await tester.pump(const Duration(milliseconds: 450));

    expect(
        find.byKey(const ValueKey('loading-skeleton-card-0')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('loading-skeleton-card-1')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('loading-skeleton-card-2')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('updated donor card prices format in Philippine pesos', () {
    final safeCard = CardType.fromJson({
      'code': 'bronze',
      'name': 'Safe',
      'price': 1200,
      'color': '#A9703A',
      'benefits': const ['Digital donor ID', 'Appointment history'],
    });
    final silverCard = CardType.fromJson({
      'code': 'silver',
      'name': 'Silver',
      'price': 300,
      'color': '#9EA3AB',
      'benefits': const ['All Safe Card Benefits'],
    });

    expect(safeCard.name, 'Safe');
    expect(peso(safeCard.price), '₱1,200');
    expect(silverCard.name, 'Silver');
    expect(peso(silverCard.price), '₱300');
  });

  test('card tiers show the benefits from the reference', () {
    CardType card(String code) => CardType(
          code: code,
          name: code,
          price: 0,
          color: Colors.red,
          benefits: const [],
        );

    expect(
      cardBenefitsFor(card('bronze')),
      containsAll([
        '₱300,000 — Accidental death, disability and dismemberment',
        '₱300,000 — Unprovoked murder and assault',
        '₱10,000 — Accidental medical reimbursement',
        '₱5,000 — Accidental burial assistance',
        '₱200/day — Hospital allowance (maximum of 60 days)',
        'Free — 1 bag of blood',
        'Free — 1 ambulance service',
      ]),
    );
    expect(
      cardBenefitsFor(card('silver')),
      contains('₱100,000 — Unprovoked murder and assault'),
    );
    expect(
      cardBenefitsFor(card('gold')),
      contains('₱200,000 — Accidental death, disability and dismemberment'),
    );
  });

  testWidgets('membership card artwork includes the tier and validity fields',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const type = CardType(
      code: 'silver',
      name: 'Silver',
      price: 300,
      color: Color(0xFF9EA3AB),
      benefits: [],
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(width: 290, child: CardArt(type: type)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SILVER'), findsOneWidget);
    expect(find.byType(PhilippineRedCrossSeal), findsOneWidget);
    expect(find.text('VALID THRU:'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('donor empty state matches the reference text-only layout',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: DonorEmptyView()),
      ),
    );

    expect(find.text('Not a donor yet'), findsOneWidget);
    expect(
      find.text('Verify your identity to join our donor community.'),
      findsOneWidget,
    );
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byIcon(Icons.volunteer_activism_rounded), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('packages the card and profile Red Cross logos', () async {
    for (final asset in [
      'assets/images/philippine_red_cross_seal.png',
      'assets/images/red_cross_profile_logo.png',
    ]) {
      final image = await rootBundle.load(asset);
      expect(image.lengthInBytes, greaterThan(0));
    }
  });

  testWidgets('renders the original login screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Log in to your account'), findsOneWidget);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('Donate Blood. Save Lives'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Forgot password?'), findsOneWidget);
    final passwordLabel = tester.getRect(find.text('Password'));
    final forgotPassword = tester.getRect(find.text('Forgot password?'));
    final passwordField = tester.getRect(find.byType(TextFormField).last);
    final loginButton = tester.getRect(find.text('Log in'));
    expect(passwordField.top, greaterThanOrEqualTo(passwordLabel.bottom));
    expect(forgotPassword.top, greaterThanOrEqualTo(passwordField.bottom));
    expect(loginButton.top, greaterThanOrEqualTo(forgotPassword.bottom));
    expect(forgotPassword.center.dx, greaterThan(passwordField.center.dx));
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Create one'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('privacy policy shows exact content and requires agreement', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: PrivacyPolicyScreen()));
    await tester.pumpAndSettle();

    const paragraphs = [
      'Welcome to the Red Cross Blood Donation and Management System.',
      'Your privacy and the security of your personal information are important to us. This Privacy Policy explains how our application collects, uses, stores, processes, and protects your personal information when you use our services.',
      'By using this application, you acknowledge that you have read and understood this Privacy Policy.',
      'We are committed to protecting your information in accordance with the Philippine Data Privacy Act of 2012 (Republic Act No. 10173) and other applicable privacy regulations.',
    ];
    expect(find.text('Privacy Policy'), findsOneWidget);
    for (final paragraph in paragraphs) {
      expect(find.text(paragraph), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(paragraph)).textAlign,
        TextAlign.start,
      );
    }
    expect(
      find.text('I have read and agree to the Privacy Policy.'),
      findsOneWidget,
    );
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    tester.view.physicalSize = const Size(320, 640);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });

  test(
    'privacy policy acceptance persists status, date, and version',
    () async {
      SharedPreferences.setMockInitialValues({});
      final acceptedAt = await PrivacyPolicyAcceptance.accept();
      final acceptance = await PrivacyPolicyAcceptance.load();

      expect(acceptance.accepted, isTrue);
      expect(acceptance.version, PrivacyPolicyAcceptance.version);
      expect(acceptance.acceptedAt, acceptedAt);
      expect(DateTime.tryParse(acceptedAt), isNotNull);
    },
  );

  testWidgets('profile avatar uses the Red Cross seal or supplied photo', (
    tester,
  ) async {
    const user = AppUser(
      id: 1,
      fullName: 'Test User',
      email: 'test@example.com',
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: UserAvatar(user: user, size: 56)),
      ),
    );
    expect(find.byType(RedCrossSeal), findsOneWidget);
    final sealImage = tester.widget<Image>(find.byType(Image).first);
    expect(sealImage.image, isA<AssetImage>());
    expect(
      (sealImage.image as AssetImage).assetName,
      'assets/images/red_cross_profile_logo.png',
    );

    const photoUser = AppUser(
      id: 2,
      fullName: 'Photo User',
      email: 'photo@example.com',
      avatarUrl: 'https://example.com/avatar.png',
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: UserAvatar(user: photoUser)),
      ),
    );
    final photo = tester.widget<Image>(find.byType(Image));
    expect(photo.image, isA<NetworkImage>());
    expect((photo.image as NetworkImage).url, photoUser.avatarUrl);
  });

  testWidgets('signup screen uses email and password without Google sign-in', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SignupScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('OR'), findsNothing);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('welcome content does not overlap on phone-sized screens', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in [const Size(393, 852), const Size(320, 640)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
      await tester.pumpAndSettle();

      final wordmark = tester.getRect(find.text('Connect+'));
      final tagline = tester.getRect(find.text('Donate Blood. Save Lives'));
      expect(tagline.top, greaterThanOrEqualTo(wordmark.bottom));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('preferred time grid shows all slots and preserves selection', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const slots = [
      Slot('09:00', 3),
      Slot('10:00', 2),
      Slot('11:00', 1),
      Slot('12:00', 4),
      Slot('13:00', 2),
      Slot('14:00', 0),
      Slot('15:00', 1),
    ];
    String? selectedTime;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: PreferredTimeGrid(
                slots: slots,
                selectedTime: selectedTime,
                onSelected: (time) => setState(() => selectedTime = time),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final slot in slots) {
      expect(find.text(fmtTime(slot.time)), findsOneWidget);
    }

    await tester.tap(find.text(fmtTime('09:00')));
    await tester.pumpAndSettle();
    expect(selectedTime, '09:00');
    expect(
      tester
          .widgetList<Semantics>(find.byType(Semantics))
          .where((semantics) => semantics.properties.selected == true),
      isNotEmpty,
    );

    tester.view.physicalSize = const Size(393, 852);
    await tester.pumpAndSettle();
    for (final slot in slots) {
      expect(find.text(fmtTime(slot.time)), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  test('allows Android devices only, including tablets', () {
    expect(
      supportsAndroidDevices(
        isWeb: false,
        platform: TargetPlatform.android,
        screenSize: const Size(393, 852),
      ),
      isTrue,
    );
    expect(
      supportsAndroidDevices(
        isWeb: false,
        platform: TargetPlatform.iOS,
        screenSize: const Size(393, 852),
      ),
      isFalse,
    );
    expect(
      supportsAndroidDevices(
        isWeb: false,
        platform: TargetPlatform.android,
        screenSize: const Size(800, 1280),
      ),
      isTrue,
    );
    expect(
      supportsAndroidDevices(
        isWeb: false,
        platform: TargetPlatform.iOS,
        screenSize: const Size(800, 1280),
      ),
      isFalse,
    );
    expect(
      supportsAndroidDevices(
        isWeb: true,
        platform: TargetPlatform.android,
        screenSize: const Size(393, 852),
      ),
      isFalse,
    );
    expect(
      supportsAndroidDevices(
        isWeb: true,
        platform: TargetPlatform.android,
        screenSize: const Size(393, 852),
        allowWebPreview: true,
      ),
      isTrue,
    );
    expect(
      supportsAndroidDevices(
        isWeb: true,
        platform: TargetPlatform.android,
        screenSize: const Size(800, 1280),
        allowWebPreview: true,
      ),
      isFalse,
    );
  });

  test('uses the Supabase project configured for this app', () {
    expect(
      Uri.parse(AppConfig.supabaseUrl).host,
      'rndykhrrautjdpnszgcv.supabase.co',
    );
  });

  test('requires a Supabase URL and publishable key', () {
    expect(
      () => AppConfig.validateSupabaseConfig(url: '', publishableKey: ''),
      throwsA(isA<StateError>()),
    );
  });

  test('accepts a configured Supabase project', () {
    expect(
      () => AppConfig.validateSupabaseConfig(
        url: 'https://project.supabase.co',
        publishableKey: 'sb_publishable_test',
      ),
      returnsNormally,
    );
  });

  test('explains when Google sign-in is disabled in Supabase', () {
    expect(
      authErrorMessage(
        'Unsupported provider: provider is not enabled',
        code: 'validation_failed',
      ),
      contains('Enable Google'),
    );
  });

  test('reads the enabled state of an OAuth provider from auth settings', () {
    expect(
      oauthProviderEnabled({
        'external': {'google': true},
      }, 'google'),
      isTrue,
    );
    expect(
      oauthProviderEnabled({
        'external': {'google': false},
      }, 'google'),
      isFalse,
    );
    expect(oauthProviderEnabled({'external': {}}, 'google'), isNull);
    expect(oauthProviderEnabled(null, 'google'), isNull);
  });

  test('explains Supabase signup email rate limits', () {
    expect(
      authErrorMessage(
        'Email rate limit exceeded',
        code: 'over_email_send_rate_limit',
      ),
      contains('temporarily limited signup emails'),
    );
  });

  test('turns low-level network errors into a helpful auth message', () {
    expect(
      authErrorMessage('ClientException: XMLHttpRequest error.'),
      'Could not connect to RedCross Connect+. Check your internet connection and try again.',
    );
    expect(
      authErrorMessage('SocketException: Failed host lookup'),
      'Could not connect to RedCross Connect+. Check your internet connection and try again.',
    );
  });
}
