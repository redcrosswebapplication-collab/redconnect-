import 'package:flutter/material.dart';
import '../core/theme.dart';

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

class RedCrossSeal extends StatelessWidget {
  final double size;
  const RedCrossSeal({super.key, required this.size});

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Red Cross seal',
        image: true,
        child: SizedBox.square(
          dimension: size,
          child: Image.asset(
            'assets/images/red_cross_profile_logo.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      );
}

class PhilippineRedCrossSeal extends StatelessWidget {
  final double size;
  const PhilippineRedCrossSeal({super.key, required this.size});

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Philippine Red Cross seal',
        image: true,
        child: SizedBox.square(
          dimension: size,
          child: Image.asset(
            'assets/images/philippine_red_cross_seal.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      );
}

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
