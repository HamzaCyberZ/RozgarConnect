import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_text.dart';
import 'common.dart';

class NavItem {
  const NavItem(this.icon, this.label, this.route);

  final FaIconData icon;
  final String label;
  final String route;
}

/// Sticky bottom navigation shared by worker and household screens.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.items, required this.active});

  /// Worker: Home, My Jobs, Messages, Profile
  factory AppBottomNav.worker(int active) =>
      AppBottomNav(items: _workerItems, active: active);

  /// Household: Home, Post Job, My Jobs, Profile
  factory AppBottomNav.household(int active) =>
      AppBottomNav(items: _householdItems, active: active);

  /// Picks the right bar for the logged in role.
  factory AppBottomNav.forRole({
    required bool household,
    required int worker,
    required int house,
  }) => household ? AppBottomNav.household(house) : AppBottomNav.worker(worker);

  final List<NavItem> items;
  final int active;

  static const List<NavItem> _workerItems = [
    NavItem(FontAwesomeIcons.solidHouse, 'Home', Routes.workerHome),
    NavItem(FontAwesomeIcons.briefcase, 'My Jobs', Routes.myJobs),
    NavItem(FontAwesomeIcons.solidComments, 'Messages', Routes.messages),
    NavItem(FontAwesomeIcons.solidUser, 'Profile', Routes.profile),
  ];

  static const List<NavItem> _householdItems = [
    NavItem(FontAwesomeIcons.solidHouse, 'Home', Routes.householdHome),
    NavItem(FontAwesomeIcons.circlePlus, 'Post Job', Routes.postJob),
    NavItem(FontAwesomeIcons.briefcase, 'My Jobs', Routes.myJobs),
    NavItem(FontAwesomeIcons.solidUser, 'Profile', Routes.profile),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.slate200)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < items.length; i++)
                Tappable(
                  onTap: () {
                    if (i != active) Nav.replace(context, items[i].route);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: i == active
                          ? AppColors.softMint
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FaIcon(
                          items[i].icon,
                          size: 16,
                          color: i == active
                              ? AppColors.emerald700
                              : AppColors.secondaryText,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          items[i].label,
                          style: appText(
                            10,
                            weight: i == active
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: i == active
                                ? AppColors.emerald700
                                : AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}