import 'package:flutter/material.dart';
import '../core/theme.dart';

/// RedCross Connect+ mark, shared across every in-app logo placement.
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 120});

  @override
  Widget build(BuildContext context) => SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/images/redcross_connect_logo.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ));
}

/// Logo + "REDCROSS / Connect+" wordmark.
class BrandLockup extends StatelessWidget {
  final double logoSize;
  final Color connectColor;
  const BrandLockup(
      {super.key,
      this.logoSize = 110,
      this.connectColor = const Color(0xFFC7B4B4)});

  @override
  Widget build(BuildContext context) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        AppLogo(size: logoSize),
        const SizedBox(height: 6),
        Text('REDCROSS',
            style: TextStyle(
                color: C.logoRed,
                fontSize: logoSize * .22,
                fontWeight: FontWeight.w800,
                height: 1.1)),
        Text('Connect+',
            style: TextStyle(
                color: connectColor,
                fontSize: logoSize * .2,
                fontWeight: FontWeight.w800,
                height: 1.1)),
      ]);
}

/// White text with a black outline (the "SAVE LIVES" / "NOW !" treatment).
class OutlinedText extends StatelessWidget {
  final String text;
  final double size;
  final double stroke;
  final TextAlign align;
  const OutlinedText(this.text,
      {super.key,
      this.size = 40,
      this.stroke = 5,
      this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) =>
      Stack(alignment: Alignment.center, children: [
        Text(text,
            textAlign: align,
            style: display(size).copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = stroke
                ..strokeJoin = StrokeJoin.round
                ..color = Colors.black,
            )),
        Text(text,
            textAlign: align,
            style: display(size, color: const Color(0xFFEDEDED))),
      ]);
}
