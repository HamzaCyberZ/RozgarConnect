
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _aboutController;

  final ImagePicker _picker = ImagePicker();

  String? _imagePath;
  bool _saving = false;
  bool _profileInitialized = false;

  @override
  void initState() {
    super.initState();

    // Controllers are created here without accessing inherited widgets.
    _nameController = TextEditingController();
    _aboutController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Initialize profile data only once.
    if (_profileInitialized) return;
    _profileInitialized = true;

    final s = AppScope.of(context);

    _nameController.text = s.nameController.text;
    _aboutController.text = s.profileAbout;
    _imagePath = s.profileImagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (picked == null) return;

      final directory = await getApplicationDocumentsDirectory();
      final extension = picked.path.split('.').last;
      final destination = '${directory.path}/profile_photo.$extension';

      final savedFile = await File(picked.path).copy(destination);

      if (!mounted) return;

      setState(() {
        _imagePath = savedFile.path;
      });
    } catch (e) {
      if (mounted) {
        showToast(context, 'Could not select profile picture');
      }
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final about = _aboutController.text.trim();

    if (name.isEmpty) {
      showToast(context, 'Please enter your name');
      return;
    }

    if (about.isEmpty) {
      showToast(context, 'Please enter your about information');
      return;
    }

    setState(() => _saving = true);

    try {
      await AppScope.of(context).updateProfile(
        name: name,
        about: about,
        imagePath: _imagePath,
      );

      if (!mounted) return;

      showToast(context, 'Profile updated successfully');
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        showToast(context, 'Could not save profile');
        setState(() => _saving = false);
      }
    }
  }

  Widget _avatar() {
    final hasImage =
        _imagePath != null && File(_imagePath!).existsSync();

    return CircleAvatar(
      radius: 54,
      backgroundColor: AppColors.emerald100,
      backgroundImage: hasImage ? FileImage(File(_imagePath!)) : null,
      child: hasImage
          ? null
          : const FaIcon(
              FontAwesomeIcons.user,
              color: AppColors.emerald700,
              size: 36,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        backgroundColor: AppColors.lightBg,
        elevation: 0,
        foregroundColor: AppColors.primaryText,
        title: Text(
          'Edit Profile',
          style: appText(18, weight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        _avatar(),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Material(
                            color: AppColors.emerald600,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: _pickImage,
                              child: const Padding(
                                padding: EdgeInsets.all(10),
                                child: FaIcon(
                                  FontAwesomeIcons.camera,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _pickImage,
                      icon: const FaIcon(
                        FontAwesomeIcons.image,
                        size: 14,
                      ),
                      label: const Text('Change Profile Picture'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'FULL NAME',
                style: appText(
                  11,
                  weight: FontWeight.w700,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: 'Enter your full name',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'ABOUT / BIO',
                style: appText(
                  11,
                  weight: FontWeight.w700,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _aboutController,
                maxLines: 5,
                maxLength: 250,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Tell people about yourself...',
                  filled: true,
                  fillColor: Colors.white,
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: _saving ? 'Saving...' : 'Save Profile',
                icon: FontAwesomeIcons.floppyDisk,
                weight: FontWeight.w600,
                onTap: _saving ? () {} : () => _saveProfile(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
