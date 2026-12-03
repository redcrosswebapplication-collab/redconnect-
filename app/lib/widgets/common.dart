import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../core/utils.dart';

// ----------------------------------------------------------------------------
// Feedback
// ----------------------------------------------------------------------------
void toast(BuildContext context, String message, {bool error = false}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(
      message,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
    backgroundColor: error ? const Color(0xFFB3261E) : const Color(0xFF2B2B2B),
    duration: Duration(seconds: error ? 4 : 3),
  ));
}

Future<bool> confirm(BuildContext context,
    {required String title,
    required String message,
    String yes = 'Yes',
    String no = 'Cancel'}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      content: ParagraphText(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(no)),
        FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.deepRed),
            onPressed: () => Navigator.pop(c, true),
            child: Text(yes)),
      ],
    ),
  );
  return r ?? false;
}

// ----------------------------------------------------------------------------
// Validators
// ----------------------------------------------------------------------------
class V {
  static String? Function(String?) required(String label) =>
      (v) => (v == null || v.trim().isEmpty) ? '$label is required' : null;

  static String? Function(String?) minLen(String label, int n) => (v) {
        final t = (v ?? '').trim();
        if (t.isEmpty) return '$label is required';
        return t.length < n ? '$label must be at least $n characters' : null;
      };

  static String? email(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Email is required';
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(t)
        ? null
        : 'Enter a valid email address';
  }

  static String? Function(String?) emailOptional() =>
      (v) => (v ?? '').trim().isEmpty ? null : email(v);

  static String? Function(String?) phone({String label = 'Mobile number'}) =>
      (v) {
        final t = (v ?? '').replaceAll(RegExp(r'[\s-]'), '');
        if (t.isEmpty) return '$label is required';
        return RegExp(r'^(\+?63|0)9\d{9}$').hasMatch(t)
            ? null
            : 'Use a PH mobile number, e.g. 09171234567';
      };

  static String? password(String? v) {
    final t = v ?? '';
    if (t.length < 8) return 'At least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(t) || !RegExp(r'\d').hasMatch(t)) {
      return 'Use letters and at least one number';
    }
    return null;
  }
}

/// Lets a State hold server-side field errors (422 responses) next to client validation.
mixin FormErrors<T extends StatefulWidget> on State<T> {
  final Map<String, String> srv = {};
  void clearErr(String key) {
    if (srv.containsKey(key)) setState(() => srv.remove(key));
  }

  void applyApiError(ApiException e) {
    srv
      ..clear()
      ..addAll(e.fields);
  }
}

// ----------------------------------------------------------------------------
// Inputs
// ----------------------------------------------------------------------------
enum FieldStyle { pill, form, outlined, glass, auth }

class AppTextField extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final String? serverError;
  final ValueChanged<String>? onChanged;
  final FieldStyle style;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;
  final TextCapitalization capitalization;

  const AppTextField({
    super.key,
    required this.hint,
    this.controller,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.serverError,
    this.onChanged,
    this.style = FieldStyle.form,
    this.readOnly = false,
    this.onTap,
    this.suffix,
    this.textInputAction,
    this.autofillHints,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters,
    this.onSubmitted,
    this.capitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    late Color fill, hintColor, textColor, errorColor;
    late double radius;
    BorderSide border = BorderSide.none;
    switch (style) {
      case FieldStyle.pill:
        fill = C.field;
        hintColor = const Color(0xFF6B6B6B);
        textColor = Colors.black;
        errorColor = const Color(0xFFFFB4AB);
        radius = 30;
        break;
      case FieldStyle.form:
        fill = C.soft;
        hintColor = const Color(0xFF8A8484);
        textColor = C.ink;
        errorColor = const Color(0xFFB3261E);
        radius = 16;
        break;
      case FieldStyle.outlined:
        fill = const Color(0xFFE4DADA);
        hintColor = const Color(0xFF8A7E7E);
        textColor = C.ink;
        errorColor = const Color(0xFFB3261E);
        radius = 14;
        border = const BorderSide(color: Colors.black, width: 1);
        break;
      case FieldStyle.glass:
        fill = const Color(0x26FFFFFF);
        hintColor = Colors.white70;
        textColor = Colors.white;
        errorColor = const Color(0xFFFFD6D1);
        radius = 18;
        border = const BorderSide(color: Colors.black, width: 1);
        break;
      case FieldStyle.auth:
        fill = const Color(0xC7FFFFFF); // translucent, sits on the glass panel
        hintColor = C.authPlaceholder;
        textColor = C.ink;
        errorColor = const Color(0xFF8E1B12);
        radius = 12;
        border = BorderSide(color: C.opacity(Colors.white, .78));
        break;
    }
    OutlineInputBorder ob(BorderSide s) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius), borderSide: s);

    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      readOnly: readOnly,
      onTap: onTap,
      maxLines: obscure ? 1 : maxLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      textCapitalization: capitalization,
      onFieldSubmitted: onSubmitted,
      forceErrorText: serverError,
      validator: validator,
      onChanged: onChanged,
      style: TextStyle(
          color: textColor,
          fontWeight:
              style == FieldStyle.auth ? FontWeight.w500 : FontWeight.w700,
          fontSize: 14.5),
      cursorColor: textColor,
      decoration: InputDecoration(
        hintText: hint,
        counterText: '',
        hintStyle: TextStyle(
            color: hintColor,
            fontWeight:
                style == FieldStyle.auth ? FontWeight.w400 : FontWeight.w700),
        prefixIcon: icon == null
            ? null
            : Icon(icon,
                color: style == FieldStyle.pill ? Colors.black : hintColor,
                size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: fill,
        contentPadding: EdgeInsets.symmetric(
            horizontal: style == FieldStyle.auth ? 16 : 20,
            vertical: style == FieldStyle.auth
                ? 13
                : (style == FieldStyle.pill ? 14 : 13)),
        errorStyle: TextStyle(color: errorColor, fontWeight: FontWeight.w600),
        errorMaxLines: 2,
        border: ob(border),
        enabledBorder: ob(border),
        focusedBorder: ob(style == FieldStyle.pill
            ? const BorderSide(color: Colors.white, width: 2)
            : BorderSide(
                color: style == FieldStyle.glass
                    ? Colors.white
                    : style == FieldStyle.auth
                        ? C.maroon
                        : C.deepRed,
                width: 1.6)),
        errorBorder: ob(BorderSide(color: errorColor, width: 1.4)),
        focusedErrorBorder: ob(BorderSide(color: errorColor, width: 1.8)),
      ),
    );
  }
}

/// Label above a field (used on white cards).
class FieldLabel extends StatelessWidget {
  final String text;
  final String? hint;
  final double size;
  final FontWeight weight;
  const FieldLabel(this.text,
      {super.key, this.hint, this.size = 13, this.weight = FontWeight.w800});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6, top: 2),
        child: Text.rich(TextSpan(children: [
          TextSpan(
              text: text,
              style:
                  TextStyle(fontWeight: weight, fontSize: size, color: C.ink)),
          if (hint != null)
            TextSpan(
                text: '  $hint',
                style: const TextStyle(fontSize: 11, color: C.muted)),
        ])),
      );
}

// ----------------------------------------------------------------------------
// Buttons / chrome
// ----------------------------------------------------------------------------
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Color color;
  final Color foreground;
  final IconData? trailing;
  final BorderSide border;
  final double height;
  final TextStyle? textStyle;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.color = C.wine,
    this.foreground = Colors.white,
    this.trailing,
    this.border = BorderSide.none,
    this.height = 54,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: height,
        child: FilledButton(
          onPressed: loading ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: foreground,
            disabledBackgroundColor: C.opacity(color, .75),
            disabledForegroundColor: foreground,
            shape: StadiumBorder(side: border),
            textStyle: textStyle ??
                const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .6),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: loading
                ? SizedBox(
                    key: const ValueKey('l'),
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                        strokeWidth: 3, color: foreground))
                : Row(
                    key: const ValueKey('t'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                        Flexible(
                            child:
                                Text(label, overflow: TextOverflow.ellipsis)),
                        if (trailing != null) ...[
                          const SizedBox(width: 8),
                          Icon(trailing, size: 20)
                        ],
                      ]),
          ),
        ),
      );
}

/// Round translucent back button from the design.
class RoundBack extends StatelessWidget {
  final Color color;
  const RoundBack({super.key, this.color = Colors.white});
  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Back',
        style: IconButton.styleFrom(backgroundColor: C.opacity(color, .22)),
        icon: Icon(Icons.arrow_back_rounded, color: color, size: 20),
        onPressed: () => Navigator.maybePop(context),
      );
}

PreferredSizeWidget redAppBar(BuildContext context, String title,
    {Color color = C.maroon,
    bool back = true,
    VoidCallback? onMenu,
    List<Widget>? actions,
    PreferredSizeWidget? bottom}) {
  return AppBar(
    backgroundColor: color,
    title: Text(title),
    automaticallyImplyLeading: false,
    leading: back
        ? IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => Navigator.maybePop(context))
        : (onMenu != null
            ? IconButton(
                tooltip: 'Menu',
                icon: const Icon(Icons.menu_rounded),
                onPressed: onMenu)
            : null),
    actions: actions,
    bottom: bottom,
  );
}

class WhiteCard extends StatelessWidget {
  final Widget child;
  final String? title;
  final EdgeInsets padding;
  const WhiteCard(
      {super.key,
      required this.child,
      this.title,
      this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 18)});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (title != null) ...[
            Text(title!,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.black)),
            const SizedBox(height: 10),
          ],
          child,
        ]),
      );
}

/// Frosted panel that lets a branded gradient show through behind it.
/// The shadow lives on an unclipped wrapper so the blur stays inside the radius.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final double blur;
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.radius = 26,
    this.blur = 18,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: C.opacity(Colors.black, .16),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [C.authGlassHighlight, C.authGlass],
                ),
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: C.authGlassEdge),
              ),
              child: child,
            ),
          ),
        ),
      );
}

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    switch (status) {
      case 'approved':
      case 'confirmed':
      case 'fulfilled':
      case 'issued':
      case 'completed':
        bg = const Color(0xFFE2F3E2);
        fg = const Color(0xFF1B6B24);
        break;
      case 'rejected':
      case 'cancelled':
        bg = const Color(0xFFF6DEDC);
        fg = const Color(0xFFA32A22);
        break;
      default: // pending, awaiting_review, open
        bg = const Color(0xFFFBEFD5);
        fg = const Color(0xFF8A5A00);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(prettyStatus(status),
          style:
              TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w800)),
    );
  }
}

class LoadingView extends StatefulWidget {
  final Color color;
  final bool compact;
  const LoadingView({super.key, this.color = C.deepRed, this.compact = false});

  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onDarkSurface = widget.color.computeLuminance() > .65;
    final base =
        onDarkSurface ? C.opacity(widget.color, .16) : const Color(0xFFE9E6E6);
    final highlight =
        onDarkSurface ? C.opacity(widget.color, .32) : const Color(0xFFF7F5F5);
    final surface = onDarkSurface ? C.opacity(Colors.white, .06) : Colors.white;
    final border =
        onDarkSurface ? C.opacity(Colors.white, .16) : const Color(0xFFF0EEEE);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 20,
          vertical: widget.compact ? 8 : 20,
        ),
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) {
            final tint = Color.lerp(base, highlight, _pulse.value)!;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                widget.compact ? 1 : 3,
                (index) => Padding(
                  padding: EdgeInsets.only(
                    bottom: index == (widget.compact ? 0 : 2) ? 0 : 10,
                  ),
                  child: _LoadingPlaceholder(
                    key: ValueKey('loading-skeleton-card-$index'),
                    tint: tint,
                    surface: surface,
                    border: border,
                    compact: widget.compact,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LoadingPlaceholder extends StatelessWidget {
  final Color tint;
  final Color surface;
  final Color border;
  final bool compact;

  const _LoadingPlaceholder({
    super.key,
    required this.tint,
    required this.surface,
    required this.border,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) => Container(
        height: compact ? 68 : 82,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 128,
                    height: 12,
                    decoration: BoxDecoration(
                      color: tint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 9,
                    decoration: BoxDecoration(
                      color: tint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 6),
                    FractionallySizedBox(
                      widthFactor: .62,
                      child: Container(
                        height: 9,
                        decoration: BoxDecoration(
                          color: tint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}

class ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final bool dark;
  const ErrorRetry(
      {super.key,
      required this.message,
      required this.onRetry,
      this.dark = false});
  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : C.ink;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.cloud_off_rounded, size: 46, color: C.opacity(fg, .7)),
          const SizedBox(height: 12),
          ParagraphText(message,
              style: TextStyle(color: fg, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: dark ? Colors.white : C.deepRed,
                foregroundColor: dark ? C.deepRed : Colors.white),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
          ),
        ]),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const EmptyView(
      {super.key,
      required this.icon,
      required this.title,
      required this.message});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 54, color: C.opacity(C.muted, .6)),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800, color: C.ink)),
            const SizedBox(height: 6),
            ParagraphText(message, style: const TextStyle(color: C.muted)),
          ]),
        ),
      );
}

class ParagraphText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  const ParagraphText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: TextAlign.start,
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      );
}

/// Runs [fn] while disabling double taps; shows server errors as toasts.
Future<T?> guard<T>(BuildContext context, Future<T> Function() fn) async {
  try {
    return await fn();
  } on ApiException catch (e) {
    if (context.mounted) toast(context, e.message, error: true);
    return null;
  }
}
