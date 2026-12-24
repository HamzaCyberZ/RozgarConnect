
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_text.dart';
import '../widgets/common.dart';

/// 07 - CNIC Verification (Step 3 of 4)
class CnicScreen extends StatefulWidget {
  const CnicScreen({super.key});

  @override
  State<CnicScreen> createState() => _CnicScreenState();
}

class _CnicScreenState extends State<CnicScreen> {
  final TextEditingController _cnicController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  File? _frontImage;
  File? _backImage;

  bool _isPicking = false;

  @override
  void dispose() {
    _cnicController.dispose();
    super.dispose();
  }

  Future<void> _selectImage(bool isFront) async {
    if (_isPicking) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Select CNIC Image',
                  style: appText(18, weight: FontWeight.w700),
                ),
                const SizedBox(height: 18),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.emerald700,
                  ),
                  title: const Text('Take Photo'),
                  subtitle: const Text('Capture using camera'),
                  onTap: () =>
                      Navigator.pop(context, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.emerald700,
                  ),
                  title: const Text('Choose from Gallery'),
                  subtitle: const Text('Select an existing image'),
                  onTap: () =>
                      Navigator.pop(context, ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null || !mounted) return;

    try {
      setState(() => _isPicking = true);

      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (picked == null || !mounted) return;

      setState(() {
        if (isFront) {
          _frontImage = File(picked.path);
        } else {
          _backImage = File(picked.path);
        }
      });

      showToast(
        context,
        isFront
            ? 'Front side selected successfully'
            : 'Back side selected successfully',
      );
    } catch (e) {
      if (mounted) {
        showToast(context, 'Unable to select image. Try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  void _removeImage(bool isFront) {
    setState(() {
      if (isFront) {
        _frontImage = null;
      } else {
        _backImage = null;
      }
    });
  }

  Widget _uploadCard({
    required String title,
    required String subtitle,
    required File? image,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    final uploaded = image != null;

    return Tappable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: uploaded ? AppColors.softMint : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: uploaded
                ? AppColors.emerald600
                : AppColors.slate200,
            width: uploaded ? 1.5 : 1,
          ),
          boxShadow: AppShadows.sm,
        ),
        child: Row(
          children: [
            Container(
              width: 76,
              height: 65,
              decoration: BoxDecoration(
                color: AppColors.slate100,
                borderRadius: BorderRadius.circular(10),
              ),
              clipBehavior: Clip.antiAlias,
              child: uploaded
                  ? Image.file(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.broken_image_outlined,
                      ),
                    )
                  : const Icon(
                      Icons.credit_card,
                      color: AppColors.emerald700,
                      size: 30,
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: appText(14, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    uploaded ? 'Image selected successfully' : subtitle,
                    style: appText(
                      11,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    uploaded ? 'Tap to change image' : 'Camera / Gallery',
                    style: appText(
                      10,
                      color: AppColors.emerald700,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (uploaded)
              IconButton(
                onPressed: onRemove,
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                tooltip: 'Remove image',
              )
            else
              const Icon(
                Icons.add_circle_outline,
                color: AppColors.emerald700,
              ),
          ],
        ),
      ),
    );
  }

  void _continue() {
    final cnic = _cnicController.text.replaceAll('-', '').trim();

    if (cnic.length != 13 || int.tryParse(cnic) == null) {
      showToast(context, 'Enter a valid 13-digit CNIC number');
      return;
    }

    if (_frontImage == null || _backImage == null) {
      showToast(context, 'Please select both CNIC sides');
      return;
    }

    // Continue to the next registration step.
    // Images are currently selected locally, not uploaded to a server.
    Nav.go(context, Routes.profession);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: SafeArea(
        child: BetweenScroll(
          padding: const EdgeInsets.all(24),
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenTopBar(
                onBack: () => Nav.back(context, Routes.voice),
                badge: 'Step 3 of 4',
              ),
              Text(
                'CNIC Verification',
                style: appText(24, weight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Enter your CNIC number and upload both sides of your identity card.',
                style: appText(
                  12,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 28),

              Text(
                'CNIC NUMBER',
                style: appText(
                  11,
                  weight: FontWeight.w700,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _cnicController,
                keyboardType: TextInputType.number,
                maxLength: 15,
                decoration: InputDecoration(
                  hintText: 'XXXXX-XXXXXXX-X',
                  counterText: '',
                  prefixIcon: const Icon(Icons.credit_card),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.slate200,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.slate200,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.emerald600,
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'UPLOAD CNIC DOCUMENTS',
                style: appText(
                  11,
                  weight: FontWeight.w700,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 12),

              _uploadCard(
                title: 'Front Side',
                subtitle: 'Upload front side of your CNIC',
                image: _frontImage,
                onTap: () => _selectImage(true),
                onRemove: () => _removeImage(true),
              ),

              const SizedBox(height: 14),

              _uploadCard(
                title: 'Back Side',
                subtitle: 'Upload back side of your CNIC',
                image: _backImage,
                onTap: () => _selectImage(false),
                onRemove: () => _removeImage(false),
              ),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FaIcon(
                      FontAwesomeIcons.shieldHalved,
                      color: AppColors.emerald700,
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your CNIC information is used for identity verification and worker safety.',
                        style: appText(
                          11,
                          color: AppColors.emerald800,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottom: Padding(
            padding: const EdgeInsets.only(top: 20),
            child: PrimaryButton(
              label: 'Verify & Continue',
              icon: FontAwesomeIcons.arrowRight,
              weight: FontWeight.w600,
              onTap: _continue,
            ),
          ),
        ),
      ),
    );
  }
}
