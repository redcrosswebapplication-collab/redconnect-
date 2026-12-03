import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/privacy_policy.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/auth_backdrop.dart';
import '../widgets/brand.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  final VoidCallback? onContinue;

  const PrivacyPolicyScreen({super.key, this.onContinue});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  bool _agreed = false;
  bool _saving = false;

  Future<void> _continue() async {
    if (!_agreed || _saving) return;
    setState(() => _saving = true);
    try {
      await context.read<AppState>().acceptPrivacyPolicy();
      if (mounted) widget.onContinue?.call();
    } on PrivacyPolicySaveException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save your acceptance. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: AuthBackdrop(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: AppLogo(size: 104)),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: C.opacity(Colors.black, .16),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Privacy Policy',
                              style: TextStyle(
                                color: C.deepRed,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 18),
                            _policyParagraph(
                              'Welcome to the Red Cross Blood Donation and Management System.',
                            ),
                            _policyParagraph(
                              'Your privacy and the security of your personal information are important to us. This Privacy Policy explains how our application collects, uses, stores, processes, and protects your personal information when you use our services.',
                            ),
                            _policyParagraph(
                              'By using this application, you acknowledge that you have read and understood this Privacy Policy.',
                            ),
                            _policyParagraph(
                              'We are committed to protecting your information in accordance with the Philippine Data Privacy Act of 2012 (Republic Act No. 10173) and other applicable privacy regulations.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      CheckboxListTile(
                        value: _agreed,
                        onChanged: _saving
                            ? null
                            : (value) =>
                                setState(() => _agreed = value ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 8),
                        activeColor: C.deepRed,
                        title: const Text(
                          'I have read and agree to the Privacy Policy.',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 54,
                        child: FilledButton(
                          onPressed: _agreed && !_saving ? _continue : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: C.welcomeActionRed,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                C.opacity(Colors.white, .35),
                            disabledForegroundColor:
                                C.opacity(Colors.white, .7),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 21,
                                  height: 21,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Continue'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _policyParagraph(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(
          text,
          textAlign: TextAlign.start,
          style: const TextStyle(
            color: C.ink,
            fontSize: 15,
            height: 1.5,
          ),
        ),
      );
}
