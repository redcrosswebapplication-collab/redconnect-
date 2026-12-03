import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/device_support.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/auth_backdrop.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import 'auth.dart';
import 'shell.dart';
import 'privacy_policy.dart';

class DeviceAvailabilityGate extends StatelessWidget {
  final Widget child;
  const DeviceAvailabilityGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (!supportsAndroidDevices(
      isWeb: kIsWeb,
      platform: defaultTargetPlatform,
      screenSize: size,
      allowWebPreview: const bool.fromEnvironment('ENABLE_WEB_PREVIEW'),
    )) {
      return const _UnsupportedDeviceScreen();
    }
    return child;
  }
}

class _UnsupportedDeviceScreen extends StatelessWidget {
  const _UnsupportedDeviceScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.phone_android_rounded, size: 64, color: C.maroon),
              SizedBox(height: 20),
              Text(
                'Android device required',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: C.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 10),
              ParagraphText(
                'RedCross Connect+ is available on Android phones and tablets.',
                style: TextStyle(color: C.muted, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Root widget: splash while restoring the session, then either the welcome
/// screen (logged out) or the main app (logged in).
class Gate extends StatelessWidget {
  const Gate({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    Widget child;
    if (s.booting) {
      child = const _SplashLoading(key: ValueKey('boot'));
    } else if (!s.hasAcceptedCurrentPrivacyPolicy) {
      child = const PrivacyPolicyScreen(key: ValueKey('privacy-policy'));
    } else if (s.bootError != null) {
      child = _OfflineRetry(
        key: const ValueKey('offline'),
        message: s.bootError!,
        onRetry: s.init,
      );
    } else if (s.user != null) {
      child = const MainShell(key: ValueKey('shell'));
    } else {
      child = const WelcomeScreen(key: ValueKey('welcome'));
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: child,
    );
  }
}

class _Backdrop extends StatelessWidget {
  final Widget child;
  const _Backdrop({required this.child});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFC94343), Color(0xFFA40000), Color(0xFF6E0000)],
        ),
      ),
      child: Stack(
        children: [
          // soft oversized crosses as texture (stands in for the photo in the mock-up)
          Positioned(
            right: -70,
            top: 80,
            child: Icon(
              Icons.add_rounded,
              size: 300,
              color: C.opacity(Colors.white, .05),
            ),
          ),
          Positioned(
            left: -90,
            bottom: 40,
            child: Icon(
              Icons.add_rounded,
              size: 260,
              color: C.opacity(Colors.white, .05),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    ),
  );
}

class _SplashLoading extends StatefulWidget {
  const _SplashLoading({super.key});

  @override
  State<_SplashLoading> createState() => _SplashLoadingState();
}

class _SplashLoadingState extends State<_SplashLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: _Backdrop(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    final value = Curves.easeInOut.transform(_animation.value);
                    return Opacity(
                      opacity: .84 + value * .16,
                      child: Transform.scale(
                        scale: .96 + value * .04,
                        child: child,
                      ),
                    );
                  },
                  child: const BrandLockup(
                    logoSize: 150,
                    connectColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Getting things ready',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: .3,
                  ),
                ),
                const SizedBox(height: 18),
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _OfflineRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _OfflineRetry({
    super.key,
    required this.message,
    required this.onRetry,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    body: _Backdrop(
      child: ErrorRetry(message: message, onRetry: onRetry, dark: true),
    ),
  );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: AuthBackdrop(
          blur: 1,
          scale: 1,
          alignment: Alignment.center,
          fit: BoxFit.fill,
          scrimColors: const [
            C.welcomeScrimTop,
            C.welcomeScrimMid,
            C.welcomeScrimBottom,
          ],
          showRadialGlow: false,
          child: SafeArea(
            child: TweenAnimationBuilder<double>(
              // one orchestrated entrance, as the screen opens
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, 24 * (1 - t)),
                  child: child,
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final height = constraints.maxHeight;
                  final compact = height < 700;
                  final logoSize = (height * .19).clamp(112.0, 164.0);

                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: height),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            32,
                            compact ? 8 : 16,
                            32,
                            compact ? 12 : 20,
                          ),
                          child: Column(
                            children: [
                              const Spacer(flex: 2),
                              BrandLockup(
                                logoSize: logoSize,
                                connectColor: Colors.white,
                              ),
                              SizedBox(height: compact ? 12 : 20),
                              const Text(
                                'Donate Blood. Save Lives',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(flex: 3),
                              PrimaryButton(
                                label: 'Get Started',
                                color: C.welcomeActionRed,
                                height: 58,
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: .4,
                                ),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SignupScreen(),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              PrimaryButton(
                                label: 'Login',
                                color: C.opacity(Colors.white, .26),
                                height: 58,
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: .4,
                                ),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const LoginScreen(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
