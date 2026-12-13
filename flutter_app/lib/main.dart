import 'dart:async';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'demo_mode.dart';

const String kSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String kSupabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const demoMode = bool.fromEnvironment('DEMO_MODE', defaultValue: false);
  var supabaseReady = false;
  if (!demoMode && kSupabaseUrl.isNotEmpty && kSupabaseAnonKey.isNotEmpty) {
    try {
      await Supabase.initialize(
        url: kSupabaseUrl,
        publishableKey: kSupabaseAnonKey,
      );
      supabaseReady = true;
    } catch (error, stackTrace) {
      debugPrint('Supabase initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  runApp(RozgarConnectApp(supabaseReady: supabaseReady, demoMode: demoMode));
}

class RozgarConnectApp extends StatelessWidget {
  final bool supabaseReady;
  final bool demoMode;

  const RozgarConnectApp({super.key, required this.supabaseReady, this.demoMode = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RozgarConnect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF047857),
          primary: const Color(0xFF047857),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: demoMode ? const DemoModeScreen() : (supabaseReady ? const RootRouter() : const SupabaseSetupScreen()),
    );
  }
}

/// Shown only when build-time Supabase configuration is missing or invalid.
/// The normal, configured app continues to use the existing UI unchanged.
class SupabaseSetupScreen extends StatelessWidget {
  const SupabaseSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.handshake, size: 64, color: Color(0xFF047857)),
                const SizedBox(height: 16),
                const Text(
                  'RozgarConnect',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Supabase is not configured. Build the app with SUPABASE_URL '
                  'and SUPABASE_ANON_KEY using --dart-define.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RootRouter extends StatefulWidget {
  const RootRouter({super.key});

  @override
  State<RootRouter> createState() => _RootRouterState();
}

class _RootRouterState extends State<RootRouter> {
  final SupabaseClient _sb = Supabase.instance.client;
  Map<String, dynamic>? _profile;
  bool _loading = true;
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _loadSession();
    _authSubscription = _sb.auth.onAuthStateChange.listen((_) => _loadSession());
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadSession() async {
    final user = _sb.auth.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() {
          _profile = null;
          _loading = false;
        });
      }
      return;
    }
    try {
      final row = await _sb
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (mounted) {
        setState(() {
          _profile = row ?? {'id': user.id, ...?user.userMetadata};
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _profile = {'id': user.id, ...?user.userMetadata};
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF064E3B),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.handshake, size: 64, color: Colors.white),
              SizedBox(height: 12),
              Text(
                'RozgarConnect',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      );
    }

    final user = _sb.auth.currentUser;
    if (user == null) {
      return const GetStartedScreen();
    }

    final role = (_profile?['role'] as String?) ?? 'worker';
    if (role == 'household') {
      // User / Home & Farm accounts go directly to User Home (never worker skill onboarding)
      return HouseholdShell(profile: _profile ?? {}, onRefreshProfile: _loadSession);
    }

    final hasProfession = (_profile?['profession'] as String?)?.isNotEmpty ?? false;
    final hasVoiceBio = (_profile?['voice_bio'] as String?)?.isNotEmpty ?? false;
    if (!hasProfession && !hasVoiceBio) {
      return WorkerOnboardingScreen(onDone: _loadSession);
    }

    return WorkerShell(profile: _profile ?? {}, onRefreshProfile: _loadSession);
  }
}

class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF047857), Color(0xFF0D9488)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RozgarConnect',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Trusted Daily-Wage Work in Peshawar — Home, Farm & Construction.',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.arrow_forward),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFF047857),
                      ),
                      label: const Text('Get Started'),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AuthScreen(initialRole: 'household'),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AuthScreen(initialRole: 'household', isLogin: true),
                        ),
                      );
                    },
                    child: const Text('Already have an account? Sign In'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  final String initialRole;
  final bool isLogin;
  const AuthScreen({super.key, required this.initialRole, this.isLogin = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _sb = Supabase.instance.client;
  late String _role;
  late bool _isLogin;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _busy = false;
  int _attempts = 0;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole;
    _isLogin = widget.isLogin;
  }

  Future<void> _submit() async {
    if (!_isLogin && _attempts >= 15) return;
    setState(() => _busy = true);
    try {
      if (_isLogin) {
        await _sb.auth.signInWithPassword(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
        );
        _attempts = 0;
      } else {
        await _sb.auth.signUp(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
          data: {
            'full_name': _nameCtrl.text.trim(),
            'role': _role,
            'language': 'en',
          },
        );
      }
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
    } on AuthException catch (e) {
      if (_isLogin) _attempts++;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${e.message} (Attempt $_attempts/15)')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? 'Sign In' : 'Create Account')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Register')),
              ButtonSegment(value: true, label: Text('Sign In')),
            ],
            selected: {_isLogin},
            onSelectionChanged: (s) => setState(() => _isLogin = s.first),
          ),
          const SizedBox(height: 16),
          if (!_isLogin) ...[
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'household',
                  icon: Icon(Icons.home_work),
                  label: Text('User / Home'),
                ),
                ButtonSegment(
                  value: 'worker',
                  icon: Icon(Icons.engineering),
                  label: Text('Worker'),
                ),
              ],
              selected: {_role},
              onSelectionChanged: (s) => setState(() => _role = s.first),
            ),
            const SizedBox(height: 8),
            Text(
              _role == 'household'
                  ? 'User / Home Account: Goes directly to Home & Post Job (no worker skill/field asked).'
                  : 'Worker Account: You will set your work field & intro after signup.',
              style: const TextStyle(fontSize: 12, color: Color(0xFF047857)),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password (min 8 chars)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(_busy
                ? 'Please wait...'
                : _isLogin
                    ? 'Sign In'
                    : _role == 'household'
                        ? 'Create User / Home Account'
                        : 'Create Worker Account'),
          ),
        ],
      ),
    );
  }
}

class WorkerOnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;
  const WorkerOnboardingScreen({super.key, required this.onDone});

  @override
  State<WorkerOnboardingScreen> createState() => _WorkerOnboardingScreenState();
}

class _WorkerOnboardingScreenState extends State<WorkerOnboardingScreen> {
  final _sb = Supabase.instance.client;
  String _profession = 'Mason (راج مستری)';
  final _bioCtrl = TextEditingController();
  bool _busy = false;

  static const _professions = [
    'Mason (راج مستری)',
    'Farm / Field Worker',
    'Plumber',
    'Carpenter',
    'Painter',
    'Electrician',
    'General Helper',
  ];

  Future<void> _save() async {
    final user = _sb.auth.currentUser;
    if (user == null) return;
    setState(() => _busy = true);
    await _sb.from('profiles').update({
      'profession': _profession,
      'voice_bio': _bioCtrl.text.trim(),
    }).eq('id', user.id);
    if (mounted) {
      setState(() => _busy = false);
      widget.onDone();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Worker Field Setup')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Select your work field / profession:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _professions
                .map((p) => ChoiceChip(
                      label: Text(p),
                      selected: _profession == p,
                      onSelected: (_) => setState(() => _profession = p),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _bioCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Short Work Intro (Optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Saving...' : 'Complete Worker Setup'),
          ),
        ],
      ),
    );
  }
}

class HouseholdShell extends StatefulWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onRefreshProfile;
  const HouseholdShell({super.key, required this.profile, required this.onRefreshProfile});

  @override
  State<HouseholdShell> createState() => _HouseholdShellState();
}

class _HouseholdShellState extends State<HouseholdShell> {
  final _sb = Supabase.instance.client;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      PostJobTab(profile: widget.profile, onPosted: () => setState(() => _tab = 1)),
      MyJobsTab(role: 'household'),
      ProfileTab(profile: widget.profile, onRefreshProfile: widget.onRefreshProfile),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Home • Post Jobs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _sb.auth.signOut(),
          ),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.add_circle), label: 'Post Job'),
          NavigationDestination(icon: Icon(Icons.work), label: 'My Jobs'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class PostJobTab extends StatefulWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onPosted;
  const PostJobTab({super.key, required this.profile, required this.onPosted});

  @override
  State<PostJobTab> createState() => _PostJobTabState();
}

class _PostJobTabState extends State<PostJobTab> {
  final _sb = Supabase.instance.client;
  String _category = 'Home Work';
  String _profession = 'Mason (راج مستری)';
  final _titleCtrl = TextEditingController();
  final _wageCtrl = TextEditingController(text: '2500');
  final _addressCtrl = TextEditingController(text: 'Hayatabad Phase 3, Peshawar');
  final _dateTimeCtrl = TextEditingController(text: 'Today, 08:00 AM');
  final _durationCtrl = TextEditingController(text: 'Full Day (8 Hours)');
  final _phoneCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  Uint8List? _spaceBytes;
  String? _spaceName;
  bool _busy = false;

  Future<void> _pickSpacePhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _spaceBytes = bytes;
      _spaceName = picked.name;
    });
  }

  Future<void> _publish() async {
    final user = _sb.auth.currentUser;
    if (user == null) return;
    setState(() => _busy = true);
    try {
      String? photoUrl;
      if (_spaceBytes != null) {
        final path = '${user.id}/space-${DateTime.now().millisecondsSinceEpoch}.jpg';
        await _sb.storage.from('job-photos').uploadBinary(
              path,
              _spaceBytes!,
              fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
            );
        photoUrl = _sb.storage.from('job-photos').getPublicUrl(path);
      }

      await _sb.from('jobs').insert({
        'household_id': user.id,
        'title': _titleCtrl.text.trim().isEmpty
            ? '$_category: $_profession'
            : _titleCtrl.text.trim(),
        'profession': _profession,
        'work_category': _category,
        'space_photo_url': photoUrl,
        'contact_phone': _phoneCtrl.text.trim(),
        'daily_wage_pkr': int.tryParse(_wageCtrl.text) ?? 2500,
        'location_address': _addressCtrl.text.trim(),
        'area': _addressCtrl.text.trim(),
        'work_date': _dateTimeCtrl.text.trim(),
        'duration_label': _durationCtrl.text.trim(),
        'description': _descCtrl.text.trim().isEmpty
            ? '$_category work at ${_addressCtrl.text.trim()}'
            : _descCtrl.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job published live to workers!')),
        );
        widget.onPosted();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Space Type (Home Work / Farm Work)', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: ['Home Work', 'Farm Work', 'Construction', 'Garden / Yard']
              .map((cat) => ChoiceChip(
                    label: Text(cat),
                    selected: _category == cat,
                    onSelected: (_) => setState(() {
                      _category = cat;
                      if (cat == 'Farm Work') _profession = 'Farm / Field Worker';
                    }),
                  ))
              .toList(),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _titleCtrl,
          decoration: const InputDecoration(labelText: 'Job Title', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _wageCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Daily Wage (PKR)', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _dateTimeCtrl,
          decoration: const InputDecoration(labelText: 'Date & Start Time', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _durationCtrl,
          decoration: const InputDecoration(labelText: 'Duration', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Contact Phone (for Call)', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _addressCtrl,
          decoration: const InputDecoration(labelText: 'Location / Address', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          icon: const Icon(Icons.photo_camera),
          label: Text(_spaceName ?? 'Upload Picture of Home / Farm Space'),
          onPressed: _pickSpacePhoto,
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _descCtrl,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Job Details & Instructions', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _publish,
          child: Text(_busy ? 'Publishing...' : 'Publish Job Now'),
        ),
      ],
    );
  }
}

class WorkerShell extends StatefulWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onRefreshProfile;
  const WorkerShell({super.key, required this.profile, required this.onRefreshProfile});

  @override
  State<WorkerShell> createState() => _WorkerShellState();
}

class _WorkerShellState extends State<WorkerShell> {
  final _sb = Supabase.instance.client;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const OpenJobsTab(),
      MyJobsTab(role: 'worker'),
      ProfileTab(profile: widget.profile, onRefreshProfile: widget.onRefreshProfile),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Worker Home • Nearby Jobs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _sb.auth.signOut(),
          ),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Open Jobs'),
          NavigationDestination(icon: Icon(Icons.work), label: 'My Jobs'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class OpenJobsTab extends StatelessWidget {
  const OpenJobsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final sb = Supabase.instance.client;
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: sb.from('jobs').stream(primaryKey: ['id']).eq('status', 'open').order('created_at'),
      builder: (context, snapshot) {
        final jobs = snapshot.data ?? [];
        if (jobs.isEmpty) {
          return const Center(child: Text('No open jobs yet.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: jobs.length,
          itemBuilder: (_, i) {
            final job = jobs[i];
            final phone = (job['contact_phone'] as String?) ?? '';
            final photo = job['space_photo_url'] as String?;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (photo != null && photo.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(photo, height: 150, width: double.infinity, fit: BoxFit.cover),
                      ),
                    const SizedBox(height: 8),
                    Text(job['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${job['work_category'] ?? 'Home Work'} • ${job['work_date'] ?? ''} • PKR ${job['daily_wage_pkr']}'),
                    Text(job['description'] ?? ''),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (phone.isNotEmpty)
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.phone),
                              label: const Text('Call User'),
                              onPressed: () => launchUrl(Uri.parse('tel:$phone')),
                            ),
                          ),
                        if (phone.isNotEmpty) const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            onPressed: () async {
                              await sb.rpc('accept_job', params: {'p_job_id': job['id']});
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Job accepted!')),
                                );
                              }
                            },
                            child: const Text('Accept Job'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class MyJobsTab extends StatelessWidget {
  final String role;
  const MyJobsTab({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final sb = Supabase.instance.client;
    final uid = sb.auth.currentUser?.id;
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: sb.from('jobs').stream(primaryKey: ['id']).order('created_at'),
      builder: (context, snapshot) {
        final jobs = (snapshot.data ?? [])
            .where((j) => role == 'household' ? j['household_id'] == uid : j['worker_id'] == uid)
            .toList();
        if (jobs.isEmpty) return const Center(child: Text('No jobs found.'));
        return ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: jobs.length,
          itemBuilder: (_, i) {
            final job = jobs[i];
            return Card(
              child: ListTile(
                title: Text(job['title'] ?? ''),
                subtitle: Text('${job['status']} • ${job['work_date']}'),
                trailing: Text('PKR ${job['daily_wage_pkr']}'),
              ),
            );
          },
        );
      },
    );
  }
}

class ProfileTab extends StatelessWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onRefreshProfile;
  const ProfileTab({super.key, required this.profile, required this.onRefreshProfile});

  @override
  Widget build(BuildContext context) {
    final role = (profile['role'] as String?) ?? 'worker';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CircleAvatar(radius: 34, child: Text((profile['initials'] as String?) ?? 'RC')),
        const SizedBox(height: 10),
        Text(
          (profile['full_name'] as String?) ?? 'Rozgar User',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          role == 'household' ? 'User / Home & Farm Account' : 'Worker Account (${profile['profession'] ?? ''})',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF047857)),
        ),
      ],
    );
  }
}
