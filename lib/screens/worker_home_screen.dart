import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_text.dart';
import '../state/app_state.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/common.dart';

/// 09 - Worker Home
class WorkerHomeScreen extends StatefulWidget {
  const WorkerHomeScreen({super.key});

  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  static const List<String> _filters = [
    'All Jobs',
    'Mason',
    'Plumber',
    'Electrician',
    'Painter',
  ];

  int _filter = 0;

  // Track accepted jobs by title
  final Set<String> _acceptedJobs = {};

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  void _acceptJob(
    BuildContext context, {
    required String workerName,
    required String title,
    required String location,
    required String price,
    required String time,
  }) {
    setState(() {
      _acceptedJobs.add(title);
    });

    showToast(
      context,
      'Job accepted! Home user notified to contact $workerName.',
    );

    Nav.go(
      context,
      Routes.jobDetails,
      arguments: <String, String>{
        'title': title,
        'name': workerName,
        'location': location,
        'price': price,
        'time': time,
        'status': 'Accepted',
        'accepted': 'true',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final userName = s.nameController.text.trim().isEmpty
        ? 'User'
        : s.nameController.text.trim();

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      bottomNavigationBar: AppBottomNav.worker(0),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              _header(context, userName),
              const SizedBox(height: 16),
              const AppField(
                hint: 'Search daily-wage jobs in Peshawar...',
                icon: FontAwesomeIcons.magnifyingGlass,
                weight: FontWeight.w400,
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    for (var i = 0; i < _filters.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      _chip(i),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'FEATURED JOBS NEARBY',
                    style: appText(
                      12,
                      weight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  Text(
                    'View All (14)',
                    style: appText(
                      10,
                      weight: FontWeight.w700,
                      color: AppColors.emerald700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _JobCard(
                icon: FontAwesomeIcons.helmetSafety,
                title: 'Boundary Wall Masonry',
                location: 'Hayatabad Phase 3, Peshawar',
                price: 'PKR 2,500/day',
                distance: '1.2 km away',
                time: 'Today, 8:00 AM',
                isAccepted: _acceptedJobs.contains('Boundary Wall Masonry'),
                onTap: () => Nav.go(
                  context,
                  Routes.jobDetails,
                  arguments: <String, String>{
                    'title': 'Boundary Wall Masonry',
                    'name': userName,
                    'location': 'Hayatabad Phase 3, Peshawar',
                    'price': 'PKR 2,500/day',
                    'time': 'Today, 8:00 AM',
                    'status': _acceptedJobs.contains('Boundary Wall Masonry')
                        ? 'Accepted'
                        : 'Pending',
                    'accepted': _acceptedJobs.contains('Boundary Wall Masonry')
                        ? 'true'
                        : 'false',
                  },
                ),
                onAccept: () => _acceptJob(
                  context,
                  workerName: userName,
                  title: 'Boundary Wall Masonry',
                  location: 'Hayatabad Phase 3, Peshawar',
                  price: 'PKR 2,500/day',
                  time: 'Today, 8:00 AM',
                ),
              ),
              const SizedBox(height: 12),
              _JobCard(
                icon: FontAwesomeIcons.faucetDrip,
                title: 'Water Pipe Installation',
                location: 'University Town, Peshawar',
                price: 'PKR 2,200/day',
                distance: '2.8 km away',
                time: 'Tomorrow',
                isAccepted: _acceptedJobs.contains('Water Pipe Installation'),
                onTap: () => Nav.go(
                  context,
                  Routes.jobDetails,
                  arguments: <String, String>{
                    'title': 'Water Pipe Installation',
                    'name': userName,
                    'location': 'University Town, Peshawar',
                    'price': 'PKR 2,200/day',
                    'time': 'Tomorrow',
                    'status': _acceptedJobs.contains('Water Pipe Installation')
                        ? 'Accepted'
                        : 'Pending',
                    'accepted': _acceptedJobs.contains('Water Pipe Installation')
                        ? 'true'
                        : 'false',
                  },
                ),
                onAccept: () => _acceptJob(
                  context,
                  workerName: userName,
                  title: 'Water Pipe Installation',
                  location: 'University Town, Peshawar',
                  price: 'PKR 2,200/day',
                  time: 'Tomorrow',
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, String userName) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            InitialsAvatar(
              initials: _initials(userName),
              size: 44,
              borderColor: AppColors.emerald200,
              borderWidth: 2,
              shadow: AppShadows.sm,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assalam-o-Alaikum',
                  style: appText(
                    10,
                    weight: FontWeight.w500,
                    color: AppColors.secondaryText,
                  ),
                ),
                Text(userName, style: appText(14, weight: FontWeight.w700)),
              ],
            ),
          ],
        ),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.emerald100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const FaIcon(
                    FontAwesomeIcons.solidCircle,
                    size: 8,
                    color: AppColors.emerald600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Available',
                    style: appText(
                      10,
                      weight: FontWeight.w700,
                      color: AppColors.emerald800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Tappable(
              onTap: () => showToast(
                context,
                _acceptedJobs.isEmpty
                    ? 'No new notifications'
                    : '${_acceptedJobs.length} job(s) accepted. Home user notified.',
              ),
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: cardDeco(radius: 12),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const FaIcon(
                      FontAwesomeIcons.solidBell,
                      size: 14,
                      color: AppColors.primaryText,
                    ),
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.amber500,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _chip(int index) {
    final active = index == _filter;
    return Tappable(
      onTap: () => setState(() => _filter = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.emerald700 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: active ? null : Border.all(color: AppColors.slate200),
          boxShadow: AppShadows.sm,
        ),
        child: Text(
          _filters[index],
          style: appText(
            12,
            weight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? Colors.white : AppColors.secondaryText,
          ),
        ),
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({
    required this.icon,
    required this.title,
    required this.location,
    required this.price,
    required this.distance,
    required this.time,
    required this.isAccepted,
    required this.onTap,
    required this.onAccept,
  });

  final FaIconData icon;
  final String title;
  final String location;
  final String price;
  final String distance;
  final String time;
  final bool isAccepted;
  final VoidCallback onTap;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: cardDeco(),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      IconBox(icon: icon, iconSize: 14),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: appText(12, weight: FontWeight.w700),
                            ),
                            Text(
                              location,
                              style: appText(
                                10,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amber50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.amber200),
                  ),
                  child: Text(
                    price,
                    style: appText(
                      12,
                      weight: FontWeight.w700,
                      color: AppColors.amber700,
                      mono: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.only(top: 8),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.slate100)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _meta(FontAwesomeIcons.locationDot, distance),
                  _meta(FontAwesomeIcons.solidClock, time),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: isAccepted
                  ? Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.emerald100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Accepted • Home User Notified',
                        style: appText(
                          11,
                          weight: FontWeight.w700,
                          color: AppColors.emerald800,
                        ),
                      ),
                    )
                  : ElevatedButton(
                      onPressed: onAccept,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emerald700,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Accept Job',
                        style: appText(
                          12,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _meta(FaIconData icon, String text) {
    return Row(
      children: [
        FaIcon(icon, size: 10, color: AppColors.emerald600),
        const SizedBox(width: 4),
        Text(text, style: appText(10, color: AppColors.secondaryText)),
      ],
    );
  }
}