
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  Future<void> _submit(BuildContext context, AppState s) async {
    if (s.isLoading) return;

    final name = s.nameController.text.trim();
    final email = s.emailController.text.trim();
    final password = s.passwordController.text;
    final confirmPassword = s.confirmPasswordController.text;

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showToast(context, 'Please enter a valid email address.');
      return;
    }

    if (password.length < 6) {
      showToast(context, 'Password must be at least 6 characters.');
      return;
    }

    if (s.authMode == AuthMode.register) {
      if (name.isEmpty) {
        showToast(context, 'Please enter your full name.');
        return;
      }

      if (password != confirmPassword) {
        showToast(context, 'Passwords do not match.');
        return;
      }
    }

    try {
      if (s.authMode == AuthMode.login) {
        // Existing account: use its saved role.
        final response = await s.signIn(
          email: email,
          password: password,
        );

        if (response.user == null) {
          throw Exception('Login failed. Please try again.');
        }

        if (!context.mounted) return;

        showToast(context, 'Welcome back! Signed in successfully.');

        if (s.sessionRole == UserRole.household) {
          Nav.reset(context, Routes.householdHome);
        } else {
          Nav.reset(context, Routes.workerHome);
        }
      } else {
        // New account: selected role is saved during registration.
        final response = await s.signUp(
          name: name,
          email: email,
          password: password,
          role: s.selectedRole,
        );

        if (!context.mounted) return;

        if (response.session == null) {
          showToast(
            context,
            'Account created! Please verify your email, then sign in.',
          );

          s.setAuthMode(AuthMode.login);
          return;
        }

        showToast(context, 'Account created successfully!');

        if (s.sessionRole == UserRole.household) {
          Nav.reset(context, Routes.householdHome);
        } else {
          Nav.reset(context, Routes.language);
        }
      }
    } catch (e) {
      if (!context.mounted) return;

      final message = e.toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('AuthException(message: ', '')
          .replaceFirst(RegExp(r',.*$'), '');

      showToast(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final isRegister = s.authMode == AuthMode.register;

    return Scaffold(
      backgroundColor: AppColors.slate50,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 28,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 15),

                  // RozgarConnect original logo
                  Center(
                    child: Container(
                      height: 82,
                      width: 82,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF10B981),
                            Color(0xFF047857),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF059669)
                                .withValues(alpha: 0.20),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(17),
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.handshake_rounded,
                              color: Colors.white,
                              size: 42,
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Text(
                    isRegister ? 'Create your account' : 'Welcome back',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),

                  const SizedBox(height: 9),

                  Text(
                    isRegister
                        ? 'Join RozgarConnect and get started.'
                        : 'Sign in to continue to RozgarConnect.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF64748B),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Role selection ONLY for new registrations.
                  if (isRegister) ...[
                    const Text(
                      'Create account as',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Color(0xFF334155),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _RoleButton(
                            title: 'Worker',
                            subtitle: 'Find work',
                            icon: FontAwesomeIcons.hammer,
                            selected: s.selectedRole == UserRole.worker,
                            onTap: () {
                              s.setSelectedRole(UserRole.worker);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _RoleButton(
                            title: 'Household',
                            subtitle: 'Hire workers',
                            icon: FontAwesomeIcons.house,
                            selected: s.selectedRole == UserRole.household,
                            onTap: () {
                              s.setSelectedRole(UserRole.household);
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),
                  ],

                  if (isRegister) ...[
                    const _FieldLabel(label: 'Full name'),
                    const SizedBox(height: 8),
                    _AuthTextField(
                      controller: s.nameController,
                      hint: 'Enter your full name',
                      icon: Icons.person_outline,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 18),
                  ],

                  const _FieldLabel(label: 'Email address'),
                  const SizedBox(height: 8),

                  _AuthTextField(
                    controller: s.emailController,
                    hint: 'example@email.com',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 18),

                  const _FieldLabel(label: 'Password'),
                  const SizedBox(height: 8),

                  _PasswordField(
                    controller: s.passwordController,
                    hint: 'Enter your password',
                    visible: s.showPassword,
                    onToggle: s.togglePassword,
                  ),

                  if (isRegister) ...[
                    const SizedBox(height: 18),
                    const _FieldLabel(label: 'Confirm password'),
                    const SizedBox(height: 8),
                    _AuthTextField(
                      controller: s.confirmPasswordController,
                      hint: 'Confirm your password',
                      icon: Icons.lock_outline,
                      obscureText: true,
                    ),
                  ],

                  if (!isRegister) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          showToast(
                            context,
                            'Password recovery will be available soon.',
                          );
                        },
                        child: const Text(
                          'Forgot password?',
                          style: TextStyle(
                            color: Color(0xFF059669),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 22),

                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: s.isLoading
                          ? null
                          : () => _submit(context, s),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade400,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: s.isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  isRegister
                                      ? 'Create Account & Continue'
                                      : 'Sign In with Email',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 19,
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isRegister
                            ? 'Already have an account? '
                            : "Don't have an account? ",
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          s.setAuthMode(
                            isRegister ? AuthMode.login : AuthMode.register,
                          );
                        },
                        child: Text(
                          isRegister ? 'Sign in' : 'Create account',
                          style: const TextStyle(
                            color: Color(0xFF059669),
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'By continuing, you agree to our Terms of Service and Privacy Policy.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  const _RoleButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final FaIconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 17,
          horizontal: 10,
        ),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFECFDF5)
              : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected
                ? const Color(0xFF059669)
                : const Color(0xFFE2E8F0),
            width: selected ? 1.7 : 1,
          ),
        ),
        child: Column(
          children: [
            FaIcon(
              icon,
              color: selected
                  ? const Color(0xFF059669)
                  : const Color(0xFF64748B),
              size: 23,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: selected
                    ? const Color(0xFF047857)
                    : const Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF334155),
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _AuthTextField extends StatelessWidget {
  const _AuthTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      textCapitalization: textCapitalization,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFF059669),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.hint,
    required this.visible,
    required this.onToggle,
  });

  final TextEditingController controller;
  final String hint;
  final bool visible;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: !visible,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.lock_outline, size: 20),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            visible ? Icons.visibility_off : Icons.visibility,
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFF059669),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
