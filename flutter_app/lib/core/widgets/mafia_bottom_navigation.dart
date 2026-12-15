import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MafiaBottomNavigation extends StatelessWidget {
  const MafiaBottomNavigation({super.key, required this.currentIndex});

  final int currentIndex;

  static const _locations = <String>['/', '/rooms', '/social', '/profile'];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) => context.go(_locations[index]),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'خانه',
        ),
        NavigationDestination(
          icon: Icon(Icons.groups_outlined),
          selectedIcon: Icon(Icons.groups_rounded),
          label: 'بازی',
        ),
        NavigationDestination(
          icon: Icon(Icons.people_outline_rounded),
          selectedIcon: Icon(Icons.people_alt_rounded),
          label: 'دوستان',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'پروفایل',
        ),
      ],
    );
  }
}
