
import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../state/app_state.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));

    if (parts.isEmpty || parts.first.isEmpty) {
      return 'U';
    }

    return parts.take(2).map((e) => e[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    final name = s.nameController.text.trim().isEmpty
        ? 'User'
        : s.nameController.text.trim();

    final homeRoute = s.isHousehold
        ? Routes.householdHome
        : Routes.workerHome;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),

      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () {
            Nav.back(context, homeRoute);
          },
        ),
        title: const Text(
          'Messages',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search conversations...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),

                  leading: CircleAvatar(
                    radius: 27,
                    backgroundColor: const Color(0xFFDDF3E5),
                    child: Text(
                      _initials(name),
                      style: const TextStyle(
                        color: Color(0xFF16834A),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  title: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  subtitle: const Text(
                    'Tap to open conversation',
                  ),

                  trailing: const Text(
                    'Now',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),

                  onTap: () {
                    Nav.go(context, Routes.chat);
                  },
                ),

                const Divider(
                  indent: 75,
                  height: 1,
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Nav.back(context, homeRoute);
                },
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Back'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
