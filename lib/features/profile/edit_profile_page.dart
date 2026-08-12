import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:travel_sync/core/theme/app_theme.dart';
import 'package:travel_sync/core/utils/profile_image.dart';
import 'package:travel_sync/core/widgets/ts_button.dart';
import 'package:travel_sync/core/widgets/ts_text_field.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _picker = ImagePicker();

  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();

  String? _imagePath; // local device path
  bool _isSaving = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  // ── load existing data ────────────────────────────────────────────────────
  Future<void> _loadData() async {
    // Load image path from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    String? savedPathVar = prefs.getString('profileImagePath');

    // Load user data from Firestore
    final uid = _auth.currentUser?.uid;
    String username = '';
    String bio = '';

    if (uid != null) {
      try {
        final doc =
            await _firestore.collection('users').doc(uid).get();
        final data = doc.data();
        username = (data?['username'] as String?) ??
            _auth.currentUser?.displayName ??
            '';
        bio = (data?['bio'] as String?) ?? '';
        final profileImageUrl = data?['profileImageUrl'] as String?;
        if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
          savedPathVar = profileImageUrl;
        }
      } catch (_) {
        username = _auth.currentUser?.displayName ?? '';
      }
    }

    if (!mounted) return;
    setState(() {
      _imagePath = savedPathVar;
      _usernameController.text = username;
      _bioController.text = bio;
      _isLoading = false;
    });
  }

  // ── pick image ────────────────────────────────────────────────────────────
  Future<void> _pickImage() async {
    final XFile? picked =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    setState(() => _imagePath = picked.path);
  }

  // ── save ──────────────────────────────────────────────────────────────────
  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        throw StateError('You must be signed in to update your profile.');
      }

      String? imageUrl;
      if (_imagePath != null) {
        if (!_imagePath!.startsWith('http')) {
          final ref = FirebaseStorage.instance
              .ref()
              .child('profile_images')
              .child('$uid.jpg');
          await ref.putFile(File(_imagePath!));
          imageUrl = await ref.getDownloadURL();
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('profileImagePath', _imagePath!);
        } else {
          imageUrl = _imagePath;
        }
      }

      // 2. Update Firestore
      await _firestore.collection('users').doc(uid).set(
        {
          'username': _usernameController.text.trim(),
          'bio': _bioController.text.trim(),
          if (imageUrl != null) 'profileImageUrl': imageUrl,
        },
        SetOptions(merge: true),
      );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ── build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.background;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          color: isDark ? Colors.white : AppColors.textPrimary,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Profile',
          style: GoogleFonts.quicksand(
            color: AppColors.primary,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: AppSpacing.xl),

                  // ── Avatar picker ────────────────────────────────────
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: AppColors.primary, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary
                                      .withOpacity(0.25),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 64,
                              backgroundColor: AppColors.primarySurface,
                              backgroundImage: profileImageProvider(_imagePath),
                              child: _imagePath == null
                                  ? const Icon(
                                      Icons.person_rounded,
                                      size: 64,
                                      color: AppColors.primary,
                                    )
                                  : null,
                            ),
                          ),
                          Positioned(
                            bottom: 4,
                            right: 4,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt_rounded,
                                  size: 18, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Tap to change photo',
                    style: GoogleFonts.inter(
                      color: AppColors.textTertiary,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ── Form card ────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      boxShadow: AppShadows.card,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Username
                        Text(
                          'Username',
                          style: GoogleFonts.inter(
                            color: isDark
                                ? Colors.white70
                                : AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        TSTextField(
                          controller: _usernameController,
                          label: 'Username',
                          hint: 'Enter your username',
                          prefixIcon: const Icon(Icons.alternate_email_rounded),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Bio
                        Text(
                          'Bio',
                          style: GoogleFonts.inter(
                            color: isDark
                                ? Colors.white70
                                : AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        TSTextField(
                          controller: _bioController,
                          label: 'Bio',
                          hint: 'Tell the world about yourself...',
                          prefixIcon: const Icon(Icons.edit_note_rounded),
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ── Save button ──────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: TSButton(
                      label: _isSaving ? 'Saving…' : 'Save Changes',
                      onPressed: _isSaving ? null : _save,
                      isLoading: _isSaving,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
    );
  }
}
