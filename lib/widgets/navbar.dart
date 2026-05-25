import 'package:flutter/material.dart';
import '../core/constants/colors.dart';

class CustomNavbar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavbarItem> items;

  const CustomNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      unselectedLabelStyle: const TextStyle(fontSize: 12),
      elevation: 12,
      items: items
          .map((item) => BottomNavigationBarItem(
                icon: Icon(item.icon),
                activeIcon: Icon(item.activeIcon ?? item.icon),
                label: item.label,
              ))
          .toList(),
    );
  }
}

class NavbarItem {
  final IconData icon;
  final IconData? activeIcon;
  final String label;

  const NavbarItem({
    required this.icon,
    this.activeIcon,
    required this.label,
  });
}

// ── Predefined navbars ────────────────────────────────────────

// Guard navbar
class GuardNavbar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const GuardNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomNavbar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: const [
        NavbarItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
        NavbarItem(icon: Icons.calendar_month_outlined, activeIcon: Icons.calendar_month, label: 'Schedule'),
        NavbarItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Account'),
      ],
    );
  }
}

// Supervisor navbar
class SupervisorNavbar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const SupervisorNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomNavbar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: const [
        NavbarItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
        NavbarItem(icon: Icons.calendar_month_outlined, activeIcon: Icons.calendar_month, label: 'Schedule'),
        NavbarItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Account'),
      ],
    );
  }
}