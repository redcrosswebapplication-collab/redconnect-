import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../widgets/common.dart';
import 'card_form.dart';
import 'my_requests.dart';

class _CardData {
  final List<CardType> types;
  final CardRequest? pending;
  _CardData(this.types, this.pending);
}

class CardTab extends StatefulWidget {
  final VoidCallback onMenu;
  const CardTab({super.key, required this.onMenu});
  @override
  State<CardTab> createState() => _CardTabState();
}

class _CardTabState extends State<CardTab> {
  late Future<_CardData> _data;
  final _page = PageController(viewportFraction: .88);
  int _i = 0;

  @override
  void initState() {
    super.initState();
    _data = _fetch();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<_CardData> _fetch() async {
    final api = context.read<AppState>().api;
    final types = await api.cardTypes();
    final reqs = await api.cardRequests();
    CardRequest? pending;
    for (final r in reqs) {
      if (r.status == 'awaiting_review') {
        pending = r;
        break;
      }
    }
    return _CardData(types, pending);
  }

  void _reload() {
    final f = _fetch();
    setState(() {
      _data = f;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar:
          redAppBar(context, 'GET MY CARD', back: false, onMenu: widget.onMenu),
      body: FutureBuilder<_CardData>(
        future: _data,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snap.hasError) {
            final msg = snap.error is ApiException
                ? (snap.error as ApiException).message
                : 'Could not load cards.';
            return ErrorRetry(message: msg, onRetry: _reload);
          }
          final d = snap.data!;
          final pending = d.pending;
          return Column(children: [
            const SizedBox(height: 14),
            const Text('Choose Your RedCross Card',
                style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: Colors.black)),
            const Padding(
              padding: EdgeInsets.fromLTRB(28, 4, 28, 10),
              child: ParagraphText(
                  'Select a membership card and enjoy exclusive benefits.',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87)),
            ),
            if (pending != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Material(
                  color: const Color(0xFFFBEFD5),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const MyRequestsScreen(initialTab: 2))),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        const Icon(Icons.schedule_rounded,
                            color: Color(0xFF8A5A00)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(
                                'Your ${pending.cardName} card request is awaiting review.',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF6B4500),
                                    fontSize: 13))),
                        const Icon(Icons.chevron_right_rounded,
                            color: Color(0xFF8A5A00)),
                      ]),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: PageView.builder(
                controller: _page,
                itemCount: d.types.length,
                onPageChanged: (i) => setState(() => _i = i),
                itemBuilder: (_, i) => _CardPanel(type: d.types[i]),
              ),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < d.types.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                  width: i == _i ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                      color: i == _i ? C.wine : Colors.black26,
                      borderRadius: BorderRadius.circular(8)),
                ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 0, 26, 16),
              child: PrimaryButton(
                label: pending != null ? 'View my request' : 'Get My Card',
                trailing: Icons.arrow_forward_rounded,
                onPressed: () async {
                  if (pending != null) {
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const MyRequestsScreen(initialTab: 2)));
                  } else {
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => CardFormScreen(
                                card: d.types[_i], cards: d.types)));
                  }
                  if (mounted) _reload();
                },
              ),
            ),
          ]);
        },
      ),
    );
  }
}

class _CardPanel extends StatelessWidget {
  final CardType type;
  const _CardPanel({required this.type});

  @override
  Widget build(BuildContext context) {
    final color = _cardColor(type);
    final benefits = cardBenefitsFor(type);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: C.opacity(color, .3))),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          CardArt(type: type),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${type.name.toUpperCase()} CARD BENEFITS',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: C.ink,
                  ),
                ),
              ),
              Text(
                peso(type.price),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < benefits.length; i++)
            _BenefitRow(
              benefit: benefits[i],
              color: color,
              icon: _benefitIcons[i % _benefitIcons.length],
            ),
        ]),
      ),
    );
  }
}

const _benefitIcons = [
  Icons.health_and_safety_rounded,
  Icons.gavel_rounded,
  Icons.medical_services_rounded,
  Icons.emoji_events_rounded,
  Icons.bed_rounded,
  Icons.water_drop_rounded,
  Icons.emergency_rounded,
];

List<String> cardBenefitsFor(CardType type) => switch (type.code) {
      'bronze' => const [
          '₱300,000 — Accidental death, disability and dismemberment',
          '₱300,000 — Unprovoked murder and assault',
          '₱10,000 — Accidental medical reimbursement',
          '₱5,000 — Accidental burial assistance',
          '₱200/day — Hospital allowance (maximum of 60 days)',
          'Free — 1 bag of blood',
          'Free — 1 ambulance service',
        ],
      'silver' => const [
          '₱100,000 — Accidental death, disability and dismemberment',
          '₱100,000 — Unprovoked murder and assault',
          '₱10,000 — Accidental medical reimbursement',
          '₱5,000 — Burial assistance (if accident)',
          '₱200/day — Hospital daily allowance',
        ],
      'gold' => const [
          '₱200,000 — Accidental death, disability and dismemberment',
          '₱200,000 — Unprovoked murder and assault',
          '₱10,000 — Accidental medical reimbursement',
          '₱5,000 — Accidental burial assistance',
          '₱200/day — Hospital daily allowance',
        ],
      _ => type.benefits,
    };

Color _cardColor(CardType type) => switch (type.code) {
      'bronze' => const Color(0xFFC81020),
      'silver' => const Color(0xFF586273),
      'gold' => const Color(0xFFC58A13),
      _ => type.color,
    };

class _BenefitRow extends StatelessWidget {
  final String benefit;
  final Color color;
  final IconData icon;

  const _BenefitRow({
    required this.benefit,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final parts = benefit.split(' — ');
    final amount = parts.length > 1 ? parts.first : null;
    final description =
        parts.length > 1 ? parts.sublist(1).join(' — ') : benefit;
    final isFree = amount == 'Free';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: EdgeInsets.symmetric(
        horizontal: isFree ? 9 : 0,
        vertical: isFree ? 7 : 5,
      ),
      decoration: BoxDecoration(
        color: isFree ? const Color(0xFFFFE6E7) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 23, color: color),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (amount != null)
                  Text(
                    amount,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                Text(
                  description,
                  style: const TextStyle(
                    color: C.ink,
                    fontSize: 11.5,
                    height: 1.15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CardArt extends StatelessWidget {
  final CardType type;
  const CardArt({super.key, required this.type});

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1.62,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: C.opacity(_cardColor(type), .22),
                blurRadius: 14,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isSafe = type.code == 'bronze';
              final isSilver = type.code == 'silver';
              final titleColor =
                  isSafe ? Colors.white : const Color(0xFF242832);
              final lineColor = isSafe
                  ? C.opacity(Colors.white, .75)
                  : const Color(0xFF797B80);
              return Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: isSafe
                            ? const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFFED1B2F),
                                  Color(0xFFB40011),
                                ],
                              )
                            : LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: isSilver
                                    ? const [
                                        Color(0xFFF9FAFB),
                                        Color(0xFFE7E8EA),
                                      ]
                                    : const [
                                        Color(0xFFFFF1C5),
                                        Color(0xFFFFE39A),
                                      ],
                              ),
                      ),
                    ),
                  ),
                  if (!isSafe)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: constraints.maxHeight * .67,
                      child: ClipPath(
                        clipper: const _CardHeaderClipper(),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: isSilver
                                  ? const [
                                      Color(0xFF73777D),
                                      Color(0xFFB8BBC0),
                                    ]
                                  : const [
                                      Color(0xFFDAA11F),
                                      Color(0xFFB87908),
                                    ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    right: -constraints.maxWidth * .12,
                    top: -constraints.maxHeight * .3,
                    child: Container(
                      width: constraints.maxWidth * .65,
                      height: constraints.maxHeight * .85,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: C.opacity(Colors.white, .16),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(17, 15, 17, 14),
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (!isSafe)
                                      Text(
                                        'Premier',
                                        style: TextStyle(
                                          color: titleColor,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    Text(
                                      isSafe ? 'SAFE' : type.name.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isSafe
                                            ? Colors.white
                                            : Colors.white,
                                        fontSize: isSafe ? 25 : 27,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: .5,
                                        shadows: const [
                                          Shadow(
                                            color: Color(0x55000000),
                                            blurRadius: 3,
                                            offset: Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      isSafe ? 'CARD' : 'MEMBER',
                                      style: TextStyle(
                                        color: titleColor,
                                        fontSize: isSafe ? 22 : 14,
                                        fontWeight: FontWeight.w900,
                                        height: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const _PhilippineRedCrossSeal(size: 62),
                            ],
                          ),
                        ),
                        _CardDetailLine(label: 'NAME:', color: lineColor),
                        const SizedBox(height: 8),
                        _CardDetailLine(label: 'VALID THRU:', color: lineColor),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
}

class _CardDetailLine extends StatelessWidget {
  final String label;
  final Color color;

  const _CardDetailLine({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Container(
              height: 10,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: color, width: 1),
                ),
              ),
            ),
          ),
        ],
      );
}

class _PhilippineRedCrossSeal extends StatelessWidget {
  final double size;
  const _PhilippineRedCrossSeal({required this.size});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(3),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFF132D5B),
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: size * .21,
                height: size * .62,
                decoration: BoxDecoration(
                  color: const Color(0xFFD71920),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                width: size * .62,
                height: size * .21,
                decoration: BoxDecoration(
                  color: const Color(0xFFD71920),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Positioned(
                top: 2,
                child: Text(
                  'PHILIPPINE',
                  style: TextStyle(
                    color: const Color(0xFF132D5B),
                    fontSize: size * .085,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                child: Text(
                  'RED CROSS',
                  style: TextStyle(
                    color: const Color(0xFF132D5B),
                    fontSize: size * .085,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _CardHeaderClipper extends CustomClipper<Path> {
  const _CardHeaderClipper();

  @override
  Path getClip(Size size) => Path()
    ..lineTo(0, size.height * .78)
    ..quadraticBezierTo(
      size.width * .48,
      size.height * 1.18,
      size.width,
      size.height * .73,
    )
    ..lineTo(size.width, 0)
    ..close();

  @override
  bool shouldReclip(covariant _CardHeaderClipper oldClipper) => false;
}
