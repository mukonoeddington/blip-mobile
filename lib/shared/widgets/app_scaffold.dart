import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/blip_theme.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.title,
    required this.child,
    this.actions = const [],
    this.showAppBar = true,
    super.key,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: showAppBar ? AppBar(title: Text(title), actions: actions) : null,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.15,
            colors: [Color(0xFF111A34), BlipColors.background],
          ),
        ),
        child: SafeArea(child: child),
      ),
      bottomNavigationBar: const _BlipBottomNav(),
    );
  }
}

class _BlipBottomNav extends StatelessWidget {
  const _BlipBottomNav();

  static const _items = [
    _NavItem('Dashboard', Icons.home_rounded, '/dashboard'),
    _NavItem('Transactions', Icons.receipt_long_rounded, '/transactions'),
    _NavItem('Debts', Icons.groups_rounded, '/debts'),
    _NavItem('Categories', Icons.category_rounded, '/categories'),
    _NavItem('More', Icons.more_horiz_rounded, '/payment-methods'),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: BlipColors.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: BlipColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final item in _items)
                _BottomNavButton(
                  item: item,
                  isActive:
                      location == item.path ||
                      (location == '/' && item.path == '/dashboard'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavButton extends StatelessWidget {
  const _BottomNavButton({required this.item, required this.isActive});

  final _NavItem item;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? BlipColors.purpleLight : BlipColors.secondaryText;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go(item.path),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, color: color, size: 21),
              const SizedBox(height: 4),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon, this.path);

  final String label;
  final IconData icon;
  final String path;
}
