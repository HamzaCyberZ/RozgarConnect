import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../state/app_state.dart';

class JobDetailsScreen extends StatelessWidget {
  final Map<String, String> job;

  const JobDetailsScreen({
    super.key,
    required this.job,
  });

  void _openContactDialog(
    BuildContext context,
    AppState state,
    String jobTitle,
    String workerName,
  ) {
    final phoneCtrl = TextEditingController(text: state.householdPhone);
    final addressCtrl = TextEditingController(text: state.householdAddress);
    final notesCtrl = TextEditingController(text: state.householdNotes);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Contact Details & Reach Out'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Add your number and address so $workerName can coordinate for "$jobTitle".',
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Your Phone Number',
                  hintText: '03XX-XXXXXXX',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: addressCtrl,
                decoration: const InputDecoration(
                  labelText: 'House / Street Address',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Instructions / Timing',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              state.saveHouseholdContactDetails(
                phone: phoneCtrl.text,
                address: addressCtrl.text,
                notes: notesCtrl.text,
              );
              state.markJobContacted(jobTitle);
              Navigator.pop(ctx);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Details saved. Ready to contact $workerName.'),
                ),
              );

              Nav.go(context, Routes.messages);
            },
            child: const Text('Save & Contact'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    final title = job['title'] ?? 'Job Details';
    final name = job['name'] ?? 'User';
    final location = job['location'] ?? 'Not specified';
    final price = job['price'] ?? 'Not specified';
    final status = job['status'] ?? 'Active';
    final description = job['description'] ?? 'No description available.';

    AcceptedJobNotification? matchedAccepted;
    for (final item in s.acceptedJobs) {
      if (item.jobTitle == title) {
        matchedAccepted = item;
        break;
      }
    }

    final isActive = status == 'Active' || status == 'Accepted';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Job Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFFDDF3E5)
                          : const Color(0xFFEDEDED),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      matchedAccepted != null
                          ? (matchedAccepted.isContacted
                              ? 'Accepted • Contacted'
                              : 'Accepted')
                          : status,
                      style: TextStyle(
                        color: isActive
                            ? const Color(0xFF16834A)
                            : Colors.grey.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _detailRow(Icons.person_outline, 'Posted by', name),
                  const SizedBox(height: 16),
                  _detailRow(Icons.location_on_outlined, 'Location', location),
                  const SizedBox(height: 16),
                  _detailRow(Icons.payments_outlined, 'Budget', price),
                  if (matchedAccepted != null) ...[
                    const SizedBox(height: 16),
                    _detailRow(
                      Icons.engineering_outlined,
                      'Accepted by Worker',
                      matchedAccepted.workerName,
                    ),
                  ],
                  if (s.householdPhone.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _detailRow(
                      Icons.phone_outlined,
                      'Saved Contact Number',
                      s.householdPhone,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Job Description',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                description,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openContactDialog(
                  context,
                  s,
                  title,
                  matchedAccepted?.workerName ?? name,
                ),
                icon: const Icon(Icons.phone_in_talk_outlined),
                label: const Text('Add Contact Details & Reach Out'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.grey, size: 21),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}