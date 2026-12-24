
import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../state/app_state.dart';

class MyJobsScreen extends StatelessWidget {
  const MyJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    final name = s.nameController.text.trim().isEmpty
        ? 'User'
        : s.nameController.text.trim();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () {
            Nav.back(context, Routes.workerHome);
          },
        ),
        title: const Text(
          'My Jobs',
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
            const Text(
              'Active Jobs',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),

            _jobCard(
              context,
              name: name,
              title: 'Electrician Required',
              location: 'Peshawar',
              price: 'Rs. 2,500',
              status: 'Active',
              description:
                  'Electrician required for home electrical work. '
                  'The worker needs to inspect wiring, repair electrical '
                  'connections and check switches.',
            ),

            const SizedBox(height: 20),

            const Text(
              'Completed Jobs',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),

            _jobCard(
              context,
              name: name,
              title: 'Home Maintenance',
              location: 'Peshawar',
              price: 'Rs. 1,500',
              status: 'Completed',
              description:
                  'Home maintenance work including general repairs '
                  'and household maintenance tasks.',
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Nav.back(context, Routes.workerHome);
                },
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Back'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _jobCard(
    BuildContext context, {
    required String name,
    required String title,
    required String location,
    required String price,
    required String status,
    required String description,
  }) {
    final isActive = status == 'Active';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFFDDF3E5)
                      : const Color(0xFFEDEDED),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: isActive
                        ? const Color(0xFF16834A)
                        : Colors.grey.shade700,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(
                Icons.person_outline,
                size: 17,
                color: Colors.grey,
              ),
              const SizedBox(width: 6),
              Expanded(child: Text(name)),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 17,
                color: Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(location),
              const Spacer(),
              Text(
                price,
                style: const TextStyle(
                  color: Color(0xFF16834A),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Nav.go(
                  context,
                  Routes.jobDetails,
                  arguments: <String, String>{
                    'title': title,
                    'name': name,
                    'location': location,
                    'price': price,
                    'status': status,
                    'description': description,
                  },
                );
              },
              child: const Text('View Details'),
            ),
          ),
        ],
      ),
    );
  }
}
