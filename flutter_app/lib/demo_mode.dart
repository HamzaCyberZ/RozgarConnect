import 'package:material_ui/material_ui.dart';

const green = Color(0xFF047857);
const deepGreen = Color(0xFF064E3B);

class DemoModeScreen extends StatefulWidget {
  const DemoModeScreen({super.key});
  @override
  State<DemoModeScreen> createState() => _DemoModeScreenState();
}

class _DemoModeScreenState extends State<DemoModeScreen> {
  int tab = 0;
  String role = 'Worker';
  final jobs = const [
    ('House wall painting', 'Painter', 'Hayatabad, Peshawar', 'PKR 2,500/day', 'Today • Full day'),
    ('Kitchen pipe repair', 'Plumber', 'University Town, Peshawar', 'PKR 3,000/day', 'Tomorrow • 4 hours'),
    ('Farm field assistance', 'Farm Worker', 'Charsadda Road', 'PKR 2,000/day', 'Today • 6 hours'),
    ('House electrical wiring', 'Electrician', 'Regi Model Town', 'PKR 3,500/day', 'Saturday • Full day'),
  ];
  void notice(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  @override
  Widget build(BuildContext context) {
    final pages = role == 'Worker' ? [workerJobs(), myJobs(), profile()] : [postJob(), myJobs(), profile()];
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Row(children: [
          Icon(Icons.handshake_rounded, color: green, size: 28),
          SizedBox(width: 9),
          Text('RozgarConnect', style: TextStyle(color: deepGreen, fontWeight: FontWeight.w800)),
        ]),
        actions: const [Padding(padding: EdgeInsets.only(right: 14), child: Center(child: Text('DEMO', style: TextStyle(color: green, fontWeight: FontWeight.bold))))],
      ),
      body: Column(children: [
        Container(
          width: double.infinity, margin: const EdgeInsets.all(14), padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [deepGreen, Color(0xFF0D9488)]), borderRadius: BorderRadius.circular(22)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(role == 'Worker' ? 'Find work near you' : 'Hire trusted local workers', style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
            const SizedBox(height: 7),
            const Text('Connecting people with daily-wage opportunities in Peshawar.', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 15),
            const Text('04 SAMPLE JOBS     •     LOCAL DEMO DATA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Worker', label: Text('Worker'), icon: Icon(Icons.engineering)),
              ButtonSegment(value: 'Household', label: Text('Household'), icon: Icon(Icons.home_work)),
            ],
            selected: {role},
            onSelectionChanged: (v) => setState(() { role = v.first; tab = 0; }),
          ),
        ),
        Expanded(child: IndexedStack(index: tab, children: pages)),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: [
          NavigationDestination(icon: Icon(role == 'Worker' ? Icons.search : Icons.add_circle_outline), label: role == 'Worker' ? 'Open Jobs' : 'Post Job'),
          const NavigationDestination(icon: Icon(Icons.work_outline), label: 'My Jobs'),
          const NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget workerJobs() => ListView(padding: const EdgeInsets.all(14), children: [
    const Padding(padding: EdgeInsets.only(bottom: 12), child: Text('Available opportunities', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
    ...jobs.map((j) => Card(
      elevation: 0, color: Colors.white, margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: const BorderSide(color: Color(0xFFE2E8F0))),
      child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const CircleAvatar(backgroundColor: Color(0xFFDCFCE7), child: Icon(Icons.work_outline, color: green)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(j.$1, style: const TextStyle(fontWeight: FontWeight.bold)), Text(j.$2, style: const TextStyle(color: green, fontSize: 12))]))]),
        const SizedBox(height: 12),
        Text('⌖  '+j.$3, style: const TextStyle(color: Colors.black54, fontSize: 12)),
        Text('◷  '+j.$5, style: const TextStyle(color: Colors.black54, fontSize: 12)),
        const SizedBox(height: 12),
        Row(children: [Expanded(child: Text(j.$4, style: const TextStyle(color: deepGreen, fontWeight: FontWeight.bold))), FilledButton(onPressed: () => notice('Demo only: application preview. No data was sent.'), child: const Text('Apply'))]),
      ])),
    )),
  ]);

  Widget postJob() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Create a work opportunity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    const Text('Enter job details to preview the posting form.'),
    const SizedBox(height: 14),
    field('Job title', 'e.g. House painting'),
    field('Required worker', 'Select profession'),
    field('Daily wage (PKR)', '2500', type: TextInputType.number),
    field('Location / Address', 'Peshawar'),
    field('Contact phone', '03XXXXXXXXX', type: TextInputType.phone),
    field('Work details', 'Describe the work', lines: 3),
    FilledButton.icon(onPressed: () => notice('Demo only: live job publishing requires a backend.'), icon: const Icon(Icons.publish), label: const Text('Preview Job Post')),
  ]);

  Widget field(String label, String hint, {TextInputType type = TextInputType.text, int lines = 1}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(keyboardType: type, maxLines: lines, decoration: InputDecoration(labelText: label, hintText: hint, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
  );

  Widget myJobs() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('My Jobs', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('Sample activity for assignment presentation.', style: TextStyle(color: Colors.black54)),
    Card(color: Colors.white, elevation: 0, child: ListTile(leading: const Icon(Icons.work, color: green), title: Text(jobs.first.$1), subtitle: const Text('Demo application • Pending review'))),
  ]);

  Widget profile() => ListView(padding: const EdgeInsets.all(20), children: [
    const SizedBox(height: 12),
    const CircleAvatar(radius: 42, backgroundColor: Color(0xFFDCFCE7), child: Icon(Icons.person, color: green, size: 44)),
    const SizedBox(height: 12),
    const Center(child: Text('RozgarConnect Demo User', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
    const Center(child: Text('Peshawar, Pakistan', style: TextStyle(color: Colors.black54))),
    const SizedBox(height: 20),
    const Card(color: Colors.white, elevation: 0, child: Column(children: [
      ListTile(leading: Icon(Icons.badge_outlined, color: green), title: Text('Account type'), subtitle: Text('Demo preview')),
      Divider(height: 1),
      ListTile(leading: Icon(Icons.language, color: green), title: Text('Language'), subtitle: Text('English')),
      Divider(height: 1),
      ListTile(leading: Icon(Icons.info_outline, color: green), title: Text('App version'), subtitle: Text('Frontend assignment build')),
    ])),
    OutlinedButton.icon(onPressed: () => notice('RozgarConnect frontend-only demo.'), icon: const Icon(Icons.info_outline), label: const Text('About')),
  ]);
}
