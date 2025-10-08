import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:task_manager_app/provider/auth_provider.dart';
import 'package:task_manager_app/util/constants.dart';
import 'package:task_manager_app/util/string_constants.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController emailController = TextEditingController();
  bool isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    emailController.addListener(_checkEmailField);
  }

  void _checkEmailField() {
    setState(() {
      isButtonEnabled = emailController.text.trim().isNotEmpty;
    });
  }

  @override
  void dispose() {
    emailController.removeListener(_checkEmailField);
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryGradientStart,
              AppColors.primaryGradientMiddle,
              AppColors.primaryGradientEnd
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppDimens.fieldSpacing),
                const Icon(Icons.lock_outline, size: 100, color: AppColors.white),
                const SizedBox(height: AppDimens.sectionSpacing),
                 Text(
                  // AppStrings.forgotPasswordTitle,
                  'forgot_password_title'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: AppDimens.fontSubtitle, fontWeight: AppDimens.boldWeight, color: AppColors.white),
                ),
                const SizedBox(height: AppDimens.pagePadding1),
                 Text(
                // AppStrings.forgotPasswordDesc,
                   'forgot_password_desc'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.white),
                ),
                const SizedBox(height: AppDimens.sectionSpacing),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    // labelText: AppStrings.email,
                    labelText: 'email'.tr,
                    prefixIcon: const Icon(Icons.email_outlined),
                    filled: true,
                    fillColor: AppColors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: AppDimens.pagePadding),
                ElevatedButton(
                  onPressed: isButtonEnabled
                      ? () => auth.resetPassword(emailController.text.trim(), context)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isButtonEnabled ? AppColors.blueAccent : AppColors.grey,
                    padding: const EdgeInsets.symmetric(vertical: AppDimens.buttonPaddingVertical),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                      // AppStrings.sendResetLink,
                      'send_reset_link'.tr,
                      style: TextStyle(fontSize: AppDimens.fontBody)),
                ),
                const SizedBox(height: AppDimens.fieldSpacing),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                      // AppStrings.backToLogin,
                      'back_to_login'.tr,
                      style: TextStyle(color: AppColors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
