import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/social_login_button.dart';

class SignUpScreen extends StatelessWidget {
  SignUpScreen({super.key});

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthController controller = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: Responsive.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Create Account',
                style: TextStyle(
                  fontSize: Responsive.sp(26),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              SizedBox(height: Responsive.h(4)),
              Text(
                'Sign up to get started',
                style: TextStyle(fontSize: Responsive.sp(14), color: AppColors.textGrey),
              ),
              SizedBox(height: Responsive.h(28)),

              AppTextField(controller: _nameController, label: 'Full Name'),
              SizedBox(height: Responsive.h(16)),
              AppTextField(
                controller: _emailController,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: Responsive.h(16)),
              AppTextField(
                controller: _phoneController,
                label: 'Phone Number',
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: Responsive.h(16)),
              Obx(
                () => AppTextField(
                  controller: _passwordController,
                  label: 'Password',
                  obscureText: controller.obscurePassword.value,
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.obscurePassword.value
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textGrey,
                    ),
                    onPressed: controller.togglePasswordVisibility,
                  ),
                ),
              ),
              SizedBox(height: Responsive.h(12)),

              Obx(
                () => Row(
                  children: [
                    Checkbox(
                      value: controller.agreedToTerms.value,
                      activeColor: AppColors.primary,
                      onChanged: controller.toggleTerms,
                    ),
                    Expanded(
                      child: Text(
                        'I agree to the Terms & Conditions',
                        style: TextStyle(fontSize: Responsive.sp(13), color: AppColors.textGrey),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: Responsive.h(12)),

              SizedBox(
                width: double.infinity,
                height: Responsive.h(52),
                child: Obx(
                  () => ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Responsive.w(12)),
                      ),
                    ),
                    onPressed: controller.isLoading.value
                        ? null
                        : () => controller.signUp(
                              fullName: _nameController.text,
                              email: _emailController.text,
                              phone: _phoneController.text,
                              password: _passwordController.text,
                            ),
                    child: controller.isLoading.value
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            'Sign Up',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: Responsive.sp(16),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
              SizedBox(height: Responsive.h(24)),

              // ---- Google / Apple sign-up (previously missing on this screen) ----
              // Reuses AuthController.loginWithGoogle() since
              // FirebaseAuthService.signInWithGoogle() already creates the
              // users/{uid} profile doc on first-ever sign-in - so the same
              // method works correctly for both "login" and "sign up" intent.
              Row(
                children: [
                  const Expanded(child: Divider(color: AppColors.border)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: Responsive.w(12)),
                    child: Text('or', style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13))),
                  ),
                  const Expanded(child: Divider(color: AppColors.border)),
                ],
              ),
              SizedBox(height: Responsive.h(20)),

              Row(
                children: [
                  Expanded(
                    child: SocialLoginButton(
                      label: 'Google',
                      icon: Icons.g_mobiledata_rounded,
                      onTap: controller.loginWithGoogle,
                    ),
                  ),
                  SizedBox(width: Responsive.w(16)),
                  Expanded(
                    child: SocialLoginButton(
                      label: 'Apple',
                      icon: Icons.apple_rounded,
                      onTap: () {
                        // TODO: Apple sign-in via sign_in_with_apple package
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: Responsive.h(24)),

              Center(
                child: GestureDetector(
                  onTap: () => Get.offNamed(AppRoutes.login),
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: Responsive.sp(14), color: AppColors.textGrey),
                      children: const [
                        TextSpan(text: 'Already have an account? '),
                        TextSpan(
                          text: 'Login',
                          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: Responsive.h(24)),
            ],
          ),
        ),
      ),
    );
  }
}
