import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthMode {
  login,
  register,
}

enum UserRole {
  worker,
  household,
}

/// Notification for an accepted job.
class AcceptedJobNotification {
  final String jobTitle;
  final String workerName;
  final String location;
  final String price;
  final bool isContacted;

  const AcceptedJobNotification({
    required this.jobTitle,
    required this.workerName,
    this.location = '',
    this.price = '',
    this.isContacted = false,
  });

  AcceptedJobNotification copyWith({
    String? jobTitle,
    String? workerName,
    String? location,
    String? price,
    bool? isContacted,
  }) {
    return AcceptedJobNotification(
      jobTitle: jobTitle ?? this.jobTitle,
      workerName: workerName ?? this.workerName,
      location: location ?? this.location,
      price: price ?? this.price,
      isContacted: isContacted ?? this.isContacted,
    );
  }
}

class AppState extends ChangeNotifier {
  AppState() {
    _loadPreferences();
    _loadCurrentUser();
  }

  final SupabaseClient _supabase = Supabase.instance.client;

  // Authentication controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Authentication state
  AuthMode authMode = AuthMode.login;

  UserRole selectedRole = UserRole.worker;
  UserRole _sessionRole = UserRole.worker;

  // True only when a valid saved account role has been found.
  bool _hasValidSessionRole = false;

  UserRole get sessionRole => _sessionRole;

  bool get hasValidSessionRole => _hasValidSessionRole;

  bool isLoading = false;
  bool showPassword = false;

  bool get isHousehold => _sessionRole == UserRole.household;

  User? get currentUser => _supabase.auth.currentUser;

  // Language state
  String lang = 'en';

  TextDirection get textDirection {
    return lang == 'ur' || lang == 'ps'
        ? TextDirection.rtl
        : TextDirection.ltr;
  }

  // Profession state
  int professionIndex = -1;

  // Forgot password state
  bool forgotSent = false;
  String resetEmail = '';

  // Profile state
  String profileAbout = '';
  String? profileImagePath;

  // Household contact details
  String householdPhone = '';
  String householdAddress = '';
  String householdNotes = '';

  // Accepted job notifications
  final List<AcceptedJobNotification> acceptedJobs = [];

  // SharedPreferences keys
  static const String _languageKey = 'app_language';
  static const String _profileImageKey = 'profile_image_path';

  // --------------------------------------------------
  // ROLE HELPERS
  // --------------------------------------------------

  UserRole? _roleFromString(String? value) {
    final role = value?.trim().toLowerCase();

    if (role == 'household') {
      return UserRole.household;
    }

    if (role == 'worker') {
      return UserRole.worker;
    }

    return null;
  }

  UserRole? _readUserRole(User user) {
    final metadata = user.userMetadata ?? {};
    final appMetadata = user.appMetadata;

    // First check user metadata.
    final userRole = _roleFromString(
      metadata['role']?.toString(),
    );

    if (userRole != null) {
      return userRole;
    }

    // Then check app metadata.
    final appRole = _roleFromString(
      appMetadata['role']?.toString(),
    );

    if (appRole != null) {
      return appRole;
    }

    // Never assume an account without a role is a worker.
    return null;
  }

  void _clearSessionRole() {
    _sessionRole = UserRole.worker;
    selectedRole = UserRole.worker;
    _hasValidSessionRole = false;
  }

  // --------------------------------------------------
  // LOAD SAVED DATA
  // --------------------------------------------------

  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      lang = prefs.getString(_languageKey) ?? 'en';
      profileImagePath = prefs.getString(_profileImageKey);

      notifyListeners();
    } catch (e) {
      debugPrint('Preference loading error: $e');
    }
  }

  void _loadCurrentUser() {
    final user = currentUser;

    if (user == null) {
      _clearSessionRole();
      return;
    }

    _updateUserData(user);
  }

  void _updateUserData(User user) {
    final metadata = user.userMetadata ?? {};

    final name = metadata['full_name'] ??
        metadata['name'] ??
        '';

    if (name.toString().trim().isNotEmpty) {
      nameController.text = name.toString();
    }

    emailController.text = user.email ?? '';

    profileAbout = metadata['about']?.toString() ?? '';

    final role = _readUserRole(user);

    if (role == null) {
      _hasValidSessionRole = false;
    } else {
      _sessionRole = role;
      selectedRole = role;
      _hasValidSessionRole = true;
    }

    notifyListeners();
  }

  // --------------------------------------------------
  // AUTHENTICATION MODE
  // --------------------------------------------------

  void setAuthMode(AuthMode mode) {
    authMode = mode;
    notifyListeners();
  }

  void setSelectedRole(UserRole role) {
    selectedRole = role;
    notifyListeners();
  }

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void togglePassword() {
    showPassword = !showPassword;
    notifyListeners();
  }

  // --------------------------------------------------
  // SUPABASE LOGIN
  // --------------------------------------------------

  Future<AuthResponse> signIn({
    required String email,
    required String password,
    UserRole? fallbackRole,
  }) async {
    setLoading(true);

    try {
      // Clear any previous account role before login.
      _clearSessionRole();

      final response = await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final user = response.user;

      if (user == null) {
        throw Exception('Login failed. Please try again.');
      }

      _updateUserData(user);

      // Do not silently redirect accounts with missing roles.
      if (!_hasValidSessionRole) {
        await _supabase.auth.signOut();
        _clearSessionRole();

        throw Exception(
          'Your account role is missing. Please contact support to update your account role.',
        );
      }

      return response;
    } finally {
      setLoading(false);
    }
  }

  // --------------------------------------------------
  // SUPABASE REGISTRATION
  // --------------------------------------------------

  Future<AuthResponse> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    setLoading(true);

    try {
      // Save the selected role in Supabase user metadata.
      final response = await _supabase.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': name.trim(),
          'name': name.trim(),
          'role': role.name,
        },
      );

      selectedRole = role;

      if (response.user != null) {
        nameController.text = name.trim();
        emailController.text = email.trim();

        if (response.session != null) {
          _updateUserData(response.user!);
        } else {
          // Email confirmation is required before login.
          _sessionRole = role;
          _hasValidSessionRole = false;
        }

        notifyListeners();
      }

      return response;
    } finally {
      setLoading(false);
    }
  }

  // --------------------------------------------------
  // SIGN OUT
  // --------------------------------------------------

  Future<void> signOut() async {
    await _supabase.auth.signOut();

    _clearSessionRole();

    nameController.clear();
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();

    profileAbout = '';
    profileImagePath = null;

    acceptedJobs.clear();

    notifyListeners();
  }

  // --------------------------------------------------
  // UPDATE PROFILE
  // --------------------------------------------------

  Future<void> updateProfile({
    required String name,
    required String about,
    String? imagePath,
  }) async {
    final user = currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    await _supabase.auth.updateUser(
      UserAttributes(
        data: {
          'full_name': name.trim(),
          'name': name.trim(),
          'about': about.trim(),
        },
      ),
    );

    nameController.text = name.trim();
    profileAbout = about.trim();

    if (imagePath != null) {
      profileImagePath = imagePath;

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        _profileImageKey,
        imagePath,
      );
    }

    notifyListeners();
  }

  // --------------------------------------------------
  // FORGOT PASSWORD
  // --------------------------------------------------

  void setForgotSent(bool value) {
    forgotSent = value;
    notifyListeners();
  }

  void setResetEmail(String value) {
    resetEmail = value;
    notifyListeners();
  }

  Future<void> sendPasswordResetEmail() async {
    if (resetEmail.trim().isEmpty) {
      throw Exception('Please enter your email address.');
    }

    await _supabase.auth.resetPasswordForEmail(
      resetEmail.trim(),
    );

    setForgotSent(true);
  }

  // --------------------------------------------------
  // LANGUAGE
  // --------------------------------------------------

  Future<void> setLang(String code) async {
    if (!['en', 'ur', 'ps'].contains(code)) {
      throw ArgumentError('Unsupported language: $code');
    }

    lang = code;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_languageKey, code);

    notifyListeners();
  }

  // --------------------------------------------------
  // PROFESSION
  // --------------------------------------------------

  void setProfession(int index) {
    professionIndex = index;
    notifyListeners();
  }

  // --------------------------------------------------
  // HOUSEHOLD CONTACT DETAILS
  // --------------------------------------------------

  void saveHouseholdContactDetails({
    required String phone,
    required String address,
    required String notes,
  }) {
    householdPhone = phone.trim();
    householdAddress = address.trim();
    householdNotes = notes.trim();

    notifyListeners();
  }

  // --------------------------------------------------
  // ACCEPTED JOB NOTIFICATIONS
  // --------------------------------------------------

  void addAcceptedJob({
    required String jobTitle,
    required String workerName,
    String location = '',
    String price = '',
  }) {
    final existingIndex = acceptedJobs.indexWhere(
      (job) => job.jobTitle == jobTitle,
    );

    final notification = AcceptedJobNotification(
      jobTitle: jobTitle,
      workerName: workerName,
      location: location,
      price: price,
    );

    if (existingIndex >= 0) {
      acceptedJobs[existingIndex] = notification;
    } else {
      acceptedJobs.add(notification);
    }

    notifyListeners();
  }

  void markJobContacted(String jobTitle) {
    final index = acceptedJobs.indexWhere(
      (job) => job.jobTitle == jobTitle,
    );

    if (index == -1) return;

    acceptedJobs[index] = acceptedJobs[index].copyWith(
      isContacted: true,
    );

    notifyListeners();
  }

  void clearAcceptedJob(String jobTitle) {
    acceptedJobs.removeWhere(
      (job) => job.jobTitle == jobTitle,
    );

    notifyListeners();
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }
}

/// Provides AppState to the widget tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(
          notifier: state,
        );

  static AppState of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppScope>();

    assert(
      scope != null,
      'AppScope not found. Make sure AppScope is above this widget.',
    );

    return scope!.notifier!;
  }
}