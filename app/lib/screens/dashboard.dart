import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/brand.dart';
import 'donor_verification.dart';
import 'notifications.dart';
import 'shell.dart' show UserAvatar;

const _dashboardRed = Color(0xFFB32632);
const _cardColors = [
  (Color(0xFFF8E3E0), Color(0xFFB9362D)),
  (Color(0xFFDFF1EF), Color(0xFF14796E)),
  (Color(0xFFF8EBCD), Color(0xFFA86110)),
  (Color(0xFFF0E1F2), Color(0xFF8A3B8A)),
];

class DashboardTab extends StatefulWidget {
  final VoidCallback onMenu;
  const DashboardTab({super.key, required this.onMenu});
  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppState>().refreshUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final user = s.user!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        color: _dashboardRed,
        onRefresh: s.refreshUser,
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _DashboardHeader(
              user: user,
              onMenu: widget.onMenu,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: InkWell(
                onTap: context.read<AppState>().openProfile,
                borderRadius: BorderRadius.circular(14),
                child: Row(
                  children: [
                    UserAvatar(user: user, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: C.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            user.isDonor ? 'Verified donor' : 'GUEST',
                            style: const TextStyle(
                              color: C.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.16,
                children: [
                  _Tile(
                    Icons.badge_rounded,
                    'Get my card',
                    'Enjoy your membership benefits.',
                    _cardColors[0],
                    () => context.read<AppState>().setTab(1),
                  ),
                  _Tile(
                    Icons.work_history_rounded,
                    'Appointment',
                    'View and manage your bookings.',
                    _cardColors[1],
                    () => context.read<AppState>().setTab(3),
                  ),
                  _Tile(
                    Icons.emergency_rounded,
                    'Request blood',
                    'Request blood in an emergency.',
                    _cardColors[2],
                    () => context.read<AppState>().setTab(2),
                  ),
                  _Tile(
                    Icons.volunteer_activism_rounded,
                    'Be a blood donor',
                    'Your donation can save lives.',
                    _cardColors[3],
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DonorVerificationScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final AppUser user;
  final VoidCallback onMenu;
  const _DashboardHeader({required this.user, required this.onMenu});

  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Menu',
                onPressed: onMenu,
                color: C.ink,
                icon: const Icon(Icons.menu_rounded, size: 24),
              ),
              Expanded(
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppLogo(size: 44),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                              children: [
                                TextSpan(
                                  text: 'REDCROSS ',
                                  style: TextStyle(color: C.ink),
                                ),
                                TextSpan(
                                  text: 'Connect+',
                                  style: TextStyle(color: _dashboardRed),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'PRC-KALINGA CHAPTER',
                            style: TextStyle(
                              color: C.muted,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.15,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Notifications',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                ),
                color: C.ink,
                icon: Badge(
                  isLabelVisible: user.unreadCount > 0,
                  label: Text('${user.unreadCount}'),
                  child: const Icon(Icons.notifications_none_rounded, size: 24),
                ),
              ),
            ],
          ),
        ),
      );
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final (Color, Color) colors;
  final VoidCallback onTap;
  const _Tile(this.icon, this.title, this.subtitle, this.colors, this.onTap);

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(18);

    return Material(
      color: colors.$1,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: borderRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: C.opacity(Colors.white, .8),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: colors.$2, size: 23),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: C.ink,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: C.muted,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
