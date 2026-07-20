import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/app_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = doc.data();
    _nameController.text = data?['fullName'] ?? FirebaseAuth.instance.currentUser?.displayName ?? '';
    _phoneController.text = data?['phone'] ?? '';
    _emailController.text = data?['email'] ?? FirebaseAuth.instance.currentUser?.email ?? '';
    isLoading.value = false;
  }

  Future<void> _saveChanges() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    if (_nameController.text.trim().isEmpty) {
      Get.snackbar('Missing name', 'Full name cannot be empty.');
      return;
    }
    isSaving.value = true;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'fullName': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
      });
      await FirebaseAuth.instance.currentUser?.updateDisplayName(_nameController.text.trim());
      Get.back();
      Get.snackbar('Saved', 'Your profile has been updated.');
    } catch (e) {
      Get.snackbar('Failed', 'Could not save changes: $e');
    } finally {
      isSaving.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Edit Profile', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: Obx(() {
          if (isLoading.value) return const Center(child: CircularProgressIndicator());
          return SingleChildScrollView(
            padding: EdgeInsets.all(Responsive.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: Responsive.w(44),
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        child: Icon(Icons.person, color: AppColors.primary, size: Responsive.w(44)),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: Responsive.w(14),
                          backgroundColor: AppColors.primary,
                          child: Icon(Icons.camera_alt_rounded, color: Colors.white, size: Responsive.w(14)),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: Responsive.h(28)),

                Text('Full Name', style: TextStyle(fontSize: Responsive.sp(13), color: AppColors.textGrey)),
                SizedBox(height: Responsive.h(6)),
                AppTextField(controller: _nameController, label: 'Full Name'),
                SizedBox(height: Responsive.h(16)),

                Text('Phone Number', style: TextStyle(fontSize: Responsive.sp(13), color: AppColors.textGrey)),
                SizedBox(height: Responsive.h(6)),
                AppTextField(controller: _phoneController, label: 'Phone Number', keyboardType: TextInputType.phone),
                SizedBox(height: Responsive.h(16)),

                Text('Email', style: TextStyle(fontSize: Responsive.sp(13), color: AppColors.textGrey)),
                SizedBox(height: Responsive.h(6)),
                // Email changes require re-authentication with Firebase Auth,
                // so it's shown read-only here to keep this screen simple.
                AbsorbPointer(
                  child: Opacity(
                    opacity: 0.6,
                    child: AppTextField(controller: _emailController, label: 'Email'),
                  ),
                ),
                SizedBox(height: Responsive.h(32)),

                SizedBox(
                  width: double.infinity,
                  height: Responsive.h(50),
                  child: Obx(
                    () => ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Responsive.w(12))),
                      ),
                      onPressed: isSaving.value ? null : _saveChanges,
                      child: isSaving.value
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text('Save Changes', style: TextStyle(color: Colors.white, fontSize: Responsive.sp(16), fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
