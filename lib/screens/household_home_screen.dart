
import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_text.dart';
import '../state/app_state.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/common.dart';

/// Household Dashboard - RozgarConnect
class HouseholdHomeScreen extends StatelessWidget {
  const HouseholdHomeScreen({super.key});

  void _openContactDialog(
    BuildContext context,
    AppState s,
    AcceptedJobNotification job,
  ) {
    final phoneCtrl = TextEditingController(text: s.householdPhone);
    final addressCtrl = TextEditingController(text: s.householdAddress);
    final notesCtrl = TextEditingController(text: s.householdNotes);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Contact Information',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F7F0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.person_pin_circle_rounded,
                      color: Color(0xFF047857),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        '${job.workerName} accepted "${job.jobTitle}".',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF065F46),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _dialogField(
                controller: phoneCtrl,
                label: 'Your Phone Number',
                hint: '03XX-XXXXXXX',
                icon: Icons.phone_outlined,
                type: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              _dialogField(
                controller: addressCtrl,
                label: 'House / Street Address',
                hint: 'Enter complete address',
                icon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 12),
              _dialogField(
                controller: notesCtrl,
                label: 'Instructions / Timing',
                hint: 'Any additional instructions...',
                icon: Icons.notes_rounded,
                maxLines: 3,
              ),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              if (phoneCtrl.text.trim().isEmpty ||
                  addressCtrl.text.trim().isEmpty) {
                showToast(context, 'Please enter phone and address.');
                return;
              }

              s.saveHouseholdContactDetails(
                phone: phoneCtrl.text.trim(),
                address: addressCtrl.text.trim(),
                notes: notesCtrl.text.trim(),
              );

              s.markJobContacted(job.jobTitle);
              Navigator.pop(ctx);

              showToast(context, 'Contact details saved successfully.');
              Nav.go(context, Routes.messages);
            },
            icon: const Icon(Icons.check_rounded, size: 17),
            label: const Text('Save & Contact'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emerald700,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    ).then((_) {
      phoneCtrl.dispose();
      addressCtrl.dispose();
      notesCtrl.dispose();
    });
  }

  Widget _dialogField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? type,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: type,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 19),
        filled: true,
        fillColor: const Color(0xFFF7F9FC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    final userName = s.nameController.text.trim().isNotEmpty
        ? s.nameController.text.trim()
        : 'User';

    final acceptedJobs = s.acceptedJobs;
    final acceptedCount = acceptedJobs.length;
    final pendingCount =
        acceptedJobs.where((job) => !job.isContacted).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F9),
      bottomNavigationBar: AppBottomNav.household(0),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(
                context,
                acceptedCount,
                pendingCount,
              ),
              const SizedBox(height: 22),
              _buildWelcomeCard(userName),
              const SizedBox(height: 20),
              _buildStatistics(acceptedCount, pendingCount),
              const SizedBox(height: 25),
              _buildSectionHeading('Quick Actions', 'Manage your work'),
              const SizedBox(height: 13),
              _buildQuickActions(context),
              const SizedBox(height: 26),
              _buildSectionHeading(
                'Worker Responses',
                '$acceptedCount accepted',
              ),
              const SizedBox(height: 13),
              if (acceptedJobs.isEmpty)
                _buildEmptyWorkers(context)
              else
                ...acceptedJobs.map(
                  (job) => _buildAcceptedJobCard(context, s, job),
                ),
              const SizedBox(height: 25),
              _buildTrackingCard(context, acceptedCount),
              const SizedBox(height: 25),
              _buildSectionHeading(
                'Your Contact Details',
                'Saved information',
              ),
              const SizedBox(height: 12),
              _buildContactSummary(s),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'ROZGARCONNECT  •  CONNECTING PEOPLE WITH WORK',
                  textAlign: TextAlign.center,
                  style: appText(
                    9,
                    weight: FontWeight.w700,
                    color: const Color(0xFF94A3B8),
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // HEADER WITH ORIGINAL ROZGARCONNECT LOGO
  Widget _buildHeader(
    BuildContext context,
    int acceptedCount,
    int pendingCount,
  ) {
    return Row(
      children: [
        Container(
          width: 49,
          height: 49,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFD1FAE5),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF059669).withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/logo.png',
              width: 43,
              height: 43,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.home_work_rounded,
                  color: Color(0xFF059669),
                  size: 27,
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ROZGARCONNECT',
                style: appText(
                  11,
                  weight: FontWeight.w900,
                  color: AppColors.emerald700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Household Dashboard',
                style: appText(10, color: AppColors.secondaryText),
              ),
            ],
          ),
        ),
        _HeaderIcon(
          icon: Icons.notifications_none_rounded,
          badge: pendingCount,
          onTap: () {
            showToast(
              context,
              acceptedCount == 0
                  ? 'No worker responses yet.'
                  : '$acceptedCount worker(s) accepted your job.',
            );
          },
        ),
        const SizedBox(width: 9),
        _HeaderIcon(
          icon: Icons.person_outline_rounded,
          onTap: () => Nav.go(context, Routes.profile),
        ),
      ],
    );
  }

  Widget _buildWelcomeCard(String userName) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF064E3B),
            Color(0xFF047857),
            Color(0xFF0F766E),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF047857).withValues(alpha: 0.20),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -25,
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            right: 28,
            bottom: -52,
            child: Container(
              width: 105,
              height: 105,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.waving_hand_rounded,
                      color: Color(0xFFFDE68A),
                      size: 13,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'WELCOME BACK',
                      style: appText(
                        9,
                        weight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Hello, $userName!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appText(
                  22,
                  weight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Find trusted workers for your daily needs.',
                style: appText(11, color: const Color(0xFFD1FAE5)),
              ),
              const SizedBox(height: 19),
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_rounded,
                    size: 15,
                    color: Color(0xFF6EE7B7),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Your work. Your choice. Your community.',
                    style: appText(
                      9,
                      weight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(int accepted, int pending) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.assignment_outlined,
            title: 'Worker Responses',
            value: accepted.toString(),
            color: const Color(0xFF2563EB),
            background: const Color(0xFFEFF6FF),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Icons.mark_email_unread_outlined,
            title: 'New Responses',
            value: pending.toString(),
            color: const Color(0xFFD97706),
            background: const Color(0xFFFFF7ED),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Icons.check_circle_outline_rounded,
            title: 'Contacted',
            value: (accepted - pending).toString(),
            color: const Color(0xFF059669),
            background: const Color(0xFFECFDF5),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeading(String title, String subtitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: appText(
            15,
            weight: FontWeight.w800,
            color: const Color(0xFF172B3A),
          ),
        ),
        Text(
          subtitle,
          style: appText(
            10,
            weight: FontWeight.w600,
            color: AppColors.secondaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            icon: Icons.add_task_rounded,
            title: 'Post a Job',
            subtitle: 'Hire a worker',
            color: const Color(0xFF059669),
            background: const Color(0xFFE7F8EF),
            onTap: () => Nav.go(context, Routes.postJob),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionCard(
            icon: Icons.people_alt_outlined,
            title: 'My Workers',
            subtitle: 'View responses',
            color: const Color(0xFF2563EB),
            background: const Color(0xFFEFF6FF),
            onTap: () {
              showToast(
                context,
                'Your accepted workers are listed below.',
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionCard(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Messages',
            subtitle: 'Open chat',
            color: const Color(0xFF9333EA),
            background: const Color(0xFFF5F0FF),
            onTap: () => Nav.go(context, Routes.messages),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyWorkers(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE5EBEF)),
      ),
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F7F0),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_search_rounded,
              color: Color(0xFF059669),
              size: 31,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            'No worker responses yet',
            style: appText(
              14,
              weight: FontWeight.w800,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Post a job and workers can respond to your request.',
            textAlign: TextAlign.center,
            style: appText(11, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => Nav.go(context, Routes.postJob),
            icon: const Icon(Icons.add, size: 17),
            label: const Text('Post Your First Job'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emerald700,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAcceptedJobCard(
    BuildContext context,
    AppState s,
    AcceptedJobNotification job,
  ) {
    final name = job.workerName.trim();
    final initials = name.isEmpty
        ? '?'
        : name
            .split(' ')
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join();

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EBEF)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF059669), Color(0xFF0F766E)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  initials,
                  style: appText(
                    16,
                    weight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'Worker' : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appText(
                        14,
                        weight: FontWeight.w800,
                        color: const Color(0xFF172B3A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Accepted your job request',
                      style: appText(
                        10,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusBadge(
                label: job.isContacted ? 'CONTACTED' : 'NEW',
                isNew: !job.isContacted,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEDF1F4)),
          const SizedBox(height: 13),
          Text(
            job.jobTitle,
            style: appText(
              13,
              weight: FontWeight.w800,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 15,
                color: Color(0xFF059669),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  job.location.isNotEmpty
                      ? job.location
                      : 'Location not provided',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appText(
                    10,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.payments_outlined,
                size: 15,
                color: Color(0xFF059669),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  job.price.isNotEmpty ? job.price : 'Not specified',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appText(
                    10,
                    weight: FontWeight.w700,
                    color: const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openContactDialog(context, s, job),
                  icon: Icon(
                    job.isContacted
                        ? Icons.edit_outlined
                        : Icons.phone_in_talk_outlined,
                    size: 15,
                  ),
                  label: Text(
                    job.isContacted ? 'Update Details' : 'Contact Worker',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.emerald700,
                    side: const BorderSide(
                      color: Color(0xFFB7E4D0),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Nav.go(context, Routes.liveMap),
                  icon: const Icon(Icons.near_me_rounded, size: 15),
                  label: const Text('Track Worker'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald700,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                s.clearAcceptedJob(job.jobTitle);
                showToast(context, 'Worker response dismissed.');
              },
              icon: const Icon(Icons.close, size: 14),
              label: const Text('Dismiss'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF94A3B8),
                textStyle: appText(10, weight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingCard(BuildContext context, int acceptedCount) {
    final hasWorker = acceptedCount > 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF102B36), Color(0xFF164E48)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.map_rounded,
                  color: Color(0xFF6EE7B7),
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Worker Tracking',
                      style: appText(
                        14,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hasWorker
                          ? 'View your accepted worker'
                          : 'Tracking will be available after acceptance',
                      style: appText(
                        9,
                        color: const Color(0xFFB7D8D0),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.gps_fixed_rounded,
                color: Color(0xFF6EE7B7),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 17),
          Container(
            width: double.infinity,
            height: 95,
            decoration: BoxDecoration(
              color: const Color(0xFF183D43),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _MiniMapPainter()),
                ),
                const Positioned(
                  left: 35,
                  top: 25,
                  child: Icon(
                    Icons.location_on_rounded,
                    color: Color(0xFF6EE7B7),
                    size: 24,
                  ),
                ),
                const Positioned(
                  right: 38,
                  bottom: 18,
                  child: Icon(
                    Icons.home_work_rounded,
                    color: Color(0xFFFCA5A5),
                    size: 24,
                  ),
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xDD102B36),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      hasWorker ? 'TRACKING PREVIEW' : 'NO WORKER ASSIGNED',
                      style: appText(
                        8,
                        weight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (!hasWorker) {
                  showToast(
                    context,
                    'No worker has accepted your job yet.',
                  );
                  return;
                }
                Nav.go(context, Routes.liveMap);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF34D399),
                foregroundColor: const Color(0xFF064E3B),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.navigation_rounded, size: 17),
                  const SizedBox(width: 8),
                  Text(
                    'Open Live Map',
                    style: appText(
                      12,
                      weight: FontWeight.w800,
                      color: const Color(0xFF064E3B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSummary(AppState s) {
    final hasDetails =
        s.householdPhone.isNotEmpty || s.householdAddress.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBEF)),
      ),
      child: Column(
        children: [
          _ContactRow(
            icon: Icons.phone_outlined,
            title: 'Phone Number',
            value: s.householdPhone.isNotEmpty
                ? s.householdPhone
                : 'Not added yet',
          ),
          const Divider(height: 20, color: Color(0xFFEDF1F4)),
          _ContactRow(
            icon: Icons.location_on_outlined,
            title: 'Home Address',
            value: s.householdAddress.isNotEmpty
                ? s.householdAddress
                : 'Not added yet',
          ),
          if (s.householdNotes.isNotEmpty) ...[
            const Divider(height: 20, color: Color(0xFFEDF1F4)),
            _ContactRow(
              icon: Icons.notes_rounded,
              title: 'Instructions',
              value: s.householdNotes,
            ),
          ],
          if (!hasDetails) ...[
            const SizedBox(height: 12),
            Text(
              'Add your contact information when a worker accepts your job.',
              style: appText(10, color: AppColors.secondaryText),
            ),
          ],
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// Reusable UI Components
// ------------------------------------------------------------

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFE5EBEF)),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              icon,
              color: const Color(0xFF334155),
              size: 21,
            ),
            if (badge > 0)
              Positioned(
                top: -6,
                right: -7,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEF4444),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    badge > 9 ? '9+' : '$badge',
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 13, 8, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE7EDF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: appText(
              21,
              weight: FontWeight.w900,
              color: const Color(0xFF172B3A),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: appText(
              9,
              weight: FontWeight.w600,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 7,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE7EDF1)),
          ),
          child: Column(
            children: [
              Container(
                width: 37,
                height: 37,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: color, size: 19),
              ),
              const SizedBox(height: 9),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appText(
                  10,
                  weight: FontWeight.w800,
                  color: const Color(0xFF263746),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appText(8, color: AppColors.secondaryText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.isNew,
  });

  final String label;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final color = isNew
        ? const Color(0xFFD97706)
        : const Color(0xFF059669);

    final background = isNew
        ? const Color(0xFFFFF7ED)
        : const Color(0xFFECFDF5);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: appText(
          8,
          weight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFE8F7F0),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: AppColors.emerald700,
            size: 17,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: appText(9, color: AppColors.secondaryText),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: appText(
                  11,
                  weight: FontWeight.w700,
                  color: const Color(0xFF263746),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = const Color(0xFF37615D)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final routePaint = Paint()
      ..color = const Color(0xFF6EE7B7)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paths = [
      Path()
        ..moveTo(-10, size.height * 0.25)
        ..lineTo(size.width * 0.35, size.height * 0.55)
        ..lineTo(size.width + 10, size.height * 0.2),
      Path()
        ..moveTo(size.width * 0.2, -10)
        ..lineTo(size.width * 0.55, size.height * 0.4)
        ..lineTo(size.width * 0.8, size.height + 10),
    ];

    for (final path in paths) {
      canvas.drawPath(path, roadPaint);
    }

    final route = Path()
      ..moveTo(size.width * 0.15, size.height * 0.65)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.05,
        size.width * 0.85,
        size.height * 0.55,
      );

    canvas.drawPath(route, routePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
