import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/social_login_button.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthController controller = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: Responsive.pagePadding),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: Responsive.screenHeight - Responsive.h(80)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: Responsive.sp(26),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: Responsive.h(4)),
                Text(
                  'Login to continue',
                  style: TextStyle(fontSize: Responsive.sp(14), color: AppColors.textGrey),
                ),
                SizedBox(height: Responsive.h(32)),

                AppTextField(
                  controller: _emailController,
                  label: 'Email or Phone',
                  keyboardType: TextInputType.emailAddress,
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

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _showForgotPasswordSheet(context, controller),
                    child: Text(
                      'Forgot Password?',
                      style: TextStyle(color: AppColors.primary, fontSize: Responsive.sp(13)),
                    ),
                  ),
                ),
                SizedBox(height: Responsive.h(8)),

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
                          : () => controller.login(
                                _emailController.text,
                                _passwordController.text,
                              ),
                      child: controller.isLoading.value
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              'Login',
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
                SizedBox(height: Responsive.h(28)),

                Center(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: Responsive.sp(14), color: AppColors.textGrey),
                      children: [
                        const TextSpan(text: "Don't have an account? "),
                        TextSpan(
                          text: 'Sign Up',
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => Get.toNamed(AppRoutes.signup),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: Responsive.h(20)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showForgotPasswordSheet(BuildContext context, AuthController controller) {
    final resetEmailController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Responsive.w(20))),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: Responsive.pagePadding,
          right: Responsive.pagePadding,
          top: Responsive.h(24),
          bottom: MediaQuery.of(ctx).viewInsets.bottom + Responsive.h(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reset Password', style: TextStyle(fontSize: Responsive.sp(18), fontWeight: FontWeight.w700)),
            SizedBox(height: Responsive.h(12)),
            AppTextField(controller: resetEmailController, label: 'Email'),
            SizedBox(height: Responsive.h(16)),
            SizedBox(
              width: double.infinity,
              height: Responsive.h(48),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () {
                  Navigator.pop(ctx);
                  Get.snackbar('Check your email', 'A reset link has been sent if the account exists.');
                },
                child: const Text('Send Reset Link', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

