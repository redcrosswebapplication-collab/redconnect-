import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/api.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/auth_backdrop.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import 'privacy_policy.dart';

/// Branded header and light authentication card shared by auth screens.
class AuthScaffold extends StatelessWidget {
  final String subtitle;
  final String title;
  final IconData icon;
  final Widget child;

  /// Rendered below the card, on the gradient (e.g. the sign-in/up switch link).
  final Widget? footer;
  const AuthScaffold({
    super.key,
    required this.subtitle,
    required this.title,
    required this.icon,
    required this.child,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).height < 760 ||
        MediaQuery.viewInsetsOf(context).bottom > 0;
    final logoSize = compact ? 82.0 : 96.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: AuthBackdrop(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          const Align(
                            alignment: Alignment.topLeft,
                            child: RoundBack(),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: compact ? 4 : 8),
                            child: BrandLockup(
                              logoSize: logoSize,
                              connectColor: Color(0xFFE2C35B),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: compact ? 8 : 12),
                      Text(
                        'Donate Blood. Save Lives',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: compact ? 15 : 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: compact ? 4 : 8),
                      Text(
                        'P R C  -  K A L I N G A  C H A P T E R',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFE2C35B),
                          fontSize: compact ? 9 : 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: compact ? 4 : 8),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: compact ? 14 : 22),
                      GlassPanel(
                        padding: EdgeInsets.fromLTRB(
                          compact ? 18 : 22,
                          compact ? 18 : 22,
                          compact ? 18 : 22,
                          compact ? 18 : 22,
                        ),
                        radius: 24,
                        blur: 12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: C.authRed,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    icon,
                                    color: Colors.white,
                                    size: 23,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    title,
                                    style: const TextStyle(
                                      color: Color(0xFF292535),
                                      fontSize: 19,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: compact ? 16 : 20),
                            child,
                          ],
                        ),
                      ),
                      if (footer != null) ...[
                        SizedBox(height: compact ? 12 : 18),
                        footer!,
                      ],
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PrivacyPolicyScreen(
                              onContinue: () => Navigator.pop(context),
                            ),
                          ),
                        ),
                        child: const Text(
                          'Privacy Policy',
                          style: TextStyle(
                            color: Colors.white,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _switchLink(String text, String action, VoidCallback onTap) => Wrap(
  alignment: WrapAlignment.center,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    Text('$text ', style: const TextStyle(color: Colors.white, fontSize: 14.5)),
    GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          action,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14.5,
            decoration: TextDecoration.underline,
            decorationColor: Colors.white,
            decorationThickness: 1.5,
          ),
        ),
      ),
    ),
  ],
);

Widget _authSubmitButton({
  required String label,
  required bool loading,
  required VoidCallback onPressed,
}) => SizedBox(
  height: 52,
  child: FilledButton(
    onPressed: loading ? null : onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: C.authRed,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600),
    ),
    child: loading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Colors.white,
            ),
          )
        : Text(label),
  ),
);

Widget _eye(bool hidden, VoidCallback toggle) => IconButton(
  tooltip: hidden ? 'Show password' : 'Hide password',
  splashRadius: 20,
  icon: Icon(
    hidden ? Icons.visibility_off_rounded : Icons.visibility_rounded,
    color: C.authHint,
    size: 20,
  ),
  onPressed: toggle,
);

// ============================================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with FormErrors {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _hide = true, _busy = false;

  @override
  void dispose() {
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final state = context.read<AppState>();
    setState(() => _busy = true);
    try {
      await state.login(_id.text.trim(), _pw.text);
      nav.popUntil((r) => r.isFirst); // Gate swaps to the main app
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => applyApiError(e));
      toast(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Welcome back',
      icon: Icons.login_rounded,
      subtitle: 'Log in to your account',
      footer: _switchLink(
        "Don't have an account?",
        'Create one',
        () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const SignupScreen()),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Form(
            key: _form,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FieldLabel('Email', size: 15, weight: FontWeight.w600),
                  AppTextField(
                    hint: 'you@example.com',
                    controller: _id,
                    icon: Icons.mail_rounded,
                    style: FieldStyle.auth,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [
                      AutofillHints.username,
                      AutofillHints.email,
                    ],
                    validator: V.email,
                    serverError: srv['identifier'],
                    onChanged: (_) => clearErr('identifier'),
                  ),
                  const SizedBox(height: 14),
                  const FieldLabel(
                    'Password',
                    size: 15,
                    weight: FontWeight.w600,
                  ),
                  AppTextField(
                    hint: 'Enter your password',
                    controller: _pw,
                    icon: Icons.lock_rounded,
                    style: FieldStyle.auth,
                    obscure: _hide,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    validator: V.required('Password'),
                    serverError: srv['password'],
                    onChanged: (_) => clearErr('password'),
                    onSubmitted: (_) => _submit(),
                    suffix: _eye(_hide, () => setState(() => _hide = !_hide)),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: C.authLink,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ForgotPasswordScreen(
                              initialEmail: _id.text.contains('@')
                                  ? _id.text.trim()
                                  : '',
                            ),
                          ),
                        ),
                        child: const Text(
                          'Forgot password?',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _authSubmitButton(
                    label: 'Log in',
                    onPressed: _submit,
                    loading: _busy,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildNewDesign(BuildContext context) {
    const green = Color(0xFF00520B);
    const headerRed = Color(0xFF8F2114);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: headerRed,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: green,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: green,
        resizeToAvoidBottomInset: true,
        body: LayoutBuilder(
          builder: (context, _) => Stack(
            children: [
              const Positioned.fill(child: ColoredBox(color: green)),
              Positioned.fill(
                child: ClipPath(
                  clipper: _LoginHeaderClipper(),
                  child: const ColoredBox(color: headerRed),
                ),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final height = constraints.maxHeight;
                    final compact = height < 560;
                    return SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: height),
                        child: IntrinsicHeight(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                height: height * .32,
                                child: Stack(
                                  children: [
                                    Positioned(
                                      left: 2,
                                      top: height * .055,
                                      child: IconButton(
                                        tooltip: 'Back',
                                        onPressed: () =>
                                            Navigator.maybePop(context),
                                        style: IconButton.styleFrom(
                                          backgroundColor: C.opacity(
                                            Colors.white,
                                            .24,
                                          ),
                                          minimumSize: const Size(32, 32),
                                          padding: EdgeInsets.zero,
                                        ),
                                        icon: const Icon(
                                          Icons.arrow_back_rounded,
                                          color: Colors.white70,
                                          size: 19,
                                        ),
                                      ),
                                    ),
                                    Align(
                                      alignment: Alignment.topCenter,
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          top: height * .055,
                                        ),
                                        child: BrandLockup(
                                          logoSize: compact ? 68 : 78,
                                          connectColor: const Color(0xFFD4C8C8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: OutlinedText(
                                        'SAVE LIVES',
                                        size: compact ? 29 : 34,
                                        stroke: 3,
                                      ),
                                    ),
                                    const Text(
                                      'Log in to Continue',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: height * .045),
                                    Form(
                                      key: _form,
                                      child: AutofillGroup(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            AppTextField(
                                              hint: 'Email',
                                              controller: _id,
                                              icon: Icons.mail_rounded,
                                              style: FieldStyle.pill,
                                              keyboardType:
                                                  TextInputType.emailAddress,
                                              textInputAction:
                                                  TextInputAction.next,
                                              autofillHints: const [
                                                AutofillHints.username,
                                                AutofillHints.email,
                                              ],
                                              validator: V.email,
                                              serverError: srv['identifier'],
                                              onChanged: (_) =>
                                                  clearErr('identifier'),
                                            ),
                                            SizedBox(height: height * .032),
                                            AppTextField(
                                              hint: 'Password',
                                              controller: _pw,
                                              icon: Icons.lock_rounded,
                                              style: FieldStyle.pill,
                                              obscure: _hide,
                                              textInputAction:
                                                  TextInputAction.done,
                                              autofillHints: const [
                                                AutofillHints.password,
                                              ],
                                              validator: V.required('Password'),
                                              serverError: srv['password'],
                                              onChanged: (_) =>
                                                  clearErr('password'),
                                              onSubmitted: (_) => _submit(),
                                              suffix: _eye(
                                                _hide,
                                                () => setState(
                                                  () => _hide = !_hide,
                                                ),
                                              ),
                                            ),
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: TextButton(
                                                style: TextButton.styleFrom(
                                                  foregroundColor: const Color(
                                                    0xFFA9B9A5,
                                                  ),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2,
                                                      ),
                                                  minimumSize: Size.zero,
                                                  tapTargetSize:
                                                      MaterialTapTargetSize
                                                          .shrinkWrap,
                                                ),
                                                onPressed: () => Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        ForgotPasswordScreen(
                                                          initialEmail:
                                                              _id.text.contains(
                                                                '@',
                                                              )
                                                              ? _id.text.trim()
                                                              : '',
                                                        ),
                                                  ),
                                                ),
                                                child: const Text(
                                                  'Forgot Password',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Expanded(child: SizedBox.shrink()),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Column(
                                  children: [
                                    PrimaryButton(
                                      label: 'LOGIN',
                                      onPressed: _submit,
                                      loading: _busy,
                                      color: const Color(0xFFE10B00),
                                      border: const BorderSide(
                                        color: Colors.black,
                                        width: 1,
                                      ),
                                      height: 46,
                                      textStyle: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: .3,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Text(
                                          "Don't have an account? ",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () =>
                                              Navigator.pushReplacement(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const SignupScreen(),
                                                ),
                                              ),
                                          child: const Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 8,
                                            ),
                                            child: Text(
                                              'Sign up',
                                              style: TextStyle(
                                                color: Color(0xFFC5D1C1),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: height * .035),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final crest = size.height * .34;
    final curve = size.height * .075;
    return Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, crest)
      ..lineTo(size.width * .2, crest)
      ..quadraticBezierTo(size.width * .045, crest, 0, crest + curve)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// ============================================================================
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with FormErrors {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  bool _hide = true, _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final state = context.read<AppState>();
    setState(() => _busy = true);
    try {
      await state.signup(_name.text.trim(), _email.text.trim(), _pw.text);
      nav.popUntil((r) => r.isFirst);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => applyApiError(e));
      toast(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Create your account',
      icon: Icons.person_add_alt_1_rounded,
      subtitle: 'Join RedCross Connect+',
      footer: _switchLink(
        'Already have an account?',
        'Log in',
        () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Form(
            key: _form,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FieldLabel(
                    'Full name',
                    size: 15,
                    weight: FontWeight.w600,
                  ),
                  AppTextField(
                    hint: 'Your full name',
                    controller: _name,
                    icon: Icons.person_rounded,
                    style: FieldStyle.auth,
                    capitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    validator: V.minLen('Full name', 2),
                    serverError: srv['fullName'],
                    onChanged: (_) => clearErr('fullName'),
                  ),
                  const SizedBox(height: 14),
                  const FieldLabel('Email', size: 15, weight: FontWeight.w600),
                  AppTextField(
                    hint: 'you@example.com',
                    controller: _email,
                    icon: Icons.mail_rounded,
                    style: FieldStyle.auth,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: V.email,
                    serverError: srv['email'],
                    onChanged: (_) => clearErr('email'),
                  ),
                  const SizedBox(height: 14),
                  const FieldLabel(
                    'Password',
                    size: 15,
                    weight: FontWeight.w600,
                  ),
                  AppTextField(
                    hint: 'Create a password',
                    controller: _pw,
                    icon: Icons.lock_rounded,
                    style: FieldStyle.auth,
                    obscure: _hide,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: V.password,
                    serverError: srv['password'],
                    onChanged: (_) => clearErr('password'),
                    onSubmitted: (_) => _submit(),
                    suffix: _eye(_hide, () => setState(() => _hide = !_hide)),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 8, left: 4),
                    child: Text(
                      '8+ characters with letters and a number',
                      style: TextStyle(color: C.muted, fontSize: 11),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _authSubmitButton(
                    label: 'Create account',
                    onPressed: _submit,
                    loading: _busy,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
/// Two steps: ask for the email, then the 6-digit code + a new password.
class ForgotPasswordScreen extends StatefulWidget {
  final String initialEmail;
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with FormErrors {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _email = TextEditingController(
    text: widget.initialEmail,
  );
  final _code = TextEditingController();
  final _pw = TextEditingController();
  bool _codeSent = false, _hide = true, _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final api = context.read<AppState>().api;
    setState(() => _busy = true);
    try {
      if (!_codeSent) {
        final devCode = await api.forgotPassword(_email.text.trim());
        if (!mounted) return;
        setState(() => _codeSent = true);
        toast(
          context,
          devCode != null
              ? 'Dev mode: your code is $devCode'
              : 'If that email is registered, a code is on its way.',
        );
      } else {
        await api.resetPassword(
          _email.text.trim(),
          _code.text.trim(),
          _pw.text,
        );
        if (!mounted) return;
        toast(context, 'Password updated. Please log in.');
        Navigator.pop(context);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => applyApiError(e));
      toast(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: _codeSent ? 'Enter your code' : 'Reset password',
      icon: Icons.lock_reset_rounded,
      subtitle: _codeSent
          ? 'Enter the 6-digit code we sent you'
          : 'Enter your email to reset your password',
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FieldLabel('Email', size: 15, weight: FontWeight.w600),
            AppTextField(
              hint: 'you@example.com',
              controller: _email,
              icon: Icons.mail_rounded,
              style: FieldStyle.auth,
              readOnly: _codeSent,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: V.email,
              serverError: srv['email'],
              onChanged: (_) => clearErr('email'),
            ),
            if (_codeSent) ...[
              const SizedBox(height: 14),
              const FieldLabel(
                '6-digit code',
                size: 15,
                weight: FontWeight.w600,
              ),
              AppTextField(
                hint: '6-digit code',
                controller: _code,
                icon: Icons.pin_rounded,
                style: FieldStyle.auth,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.next,
                validator: (v) => (v ?? '').trim().length == 6
                    ? null
                    : 'Enter the 6-digit code',
                serverError: srv['code'],
                onChanged: (_) => clearErr('code'),
              ),
              const SizedBox(height: 14),
              const FieldLabel(
                'New password',
                size: 15,
                weight: FontWeight.w600,
              ),
              AppTextField(
                hint: 'New password',
                controller: _pw,
                icon: Icons.lock_rounded,
                style: FieldStyle.auth,
                obscure: _hide,
                validator: V.password,
                serverError: srv['newPassword'],
                onChanged: (_) => clearErr('newPassword'),
                onSubmitted: (_) => _submit(),
                suffix: _eye(_hide, () => setState(() => _hide = !_hide)),
              ),
            ],
            const SizedBox(height: 20),
            _authSubmitButton(
              label: _codeSent ? 'Reset password' : 'Send code',
              onPressed: _submit,
              loading: _busy,
            ),
            if (_codeSent)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: C.authLink),
                onPressed: _busy
                    ? null
                    : () => setState(() => _codeSent = false),
                child: const Text('Use a different email'),
              ),
          ],
        ),
      ),
    );
  }
}
