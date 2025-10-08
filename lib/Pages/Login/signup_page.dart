import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:task_manager_app/Pages/Login/login_page.dart';
// import 'package:task_manager_app/provider/auth_provider.dart';
import 'package:task_manager_app/provider/auth_provider.dart' as my_auth;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:task_manager_app/util/constants.dart';
import 'package:task_manager_app/util/string_constants.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _showPassword = false;
  bool _showConfirmPassword = false;

  final _formKey = GlobalKey<FormState>();


  @override
  Widget build(BuildContext context) {
    // final authProvider = Provider.of<AuthProvider>(context);
    final authProvider = Provider.of<my_auth.AuthProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final creenHeight = MediaQuery.of(context).size.height;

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
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Lottie.network(
                    'https://assets4.lottiefiles.com/packages/lf20_jcikwtux.json',
                    height: AppDimens.imageHeight1,
                  ),
                   Text(
                    // AppStrings.signUp,
                   'sign_up'.tr,
                    style: TextStyle(fontSize: AppDimens.fontTitle, fontWeight: AppDimens.boldWeight, color: AppColors.white),
                  ),
                  const SizedBox(height: AppDimens.sectionSpacing),

                  // Username
                  TextFormField(
                    controller: usernameController,
                    validator: (value) =>
                    value == null || value.isEmpty ?
                    // AppStrings.usernameRequired
                    'username_required'.tr
                        : null,
                    decoration: _buildInputDecoration(
                        // AppStrings.username,
                        'username'.tr,
                        Icons.person),
                  ),
                  const SizedBox(height: AppDimens.fieldSpacing),

                  // Email
                  TextFormField(
                    controller: emailController,
                    validator: (value) {
                      if (value == null || value.isEmpty) return
                        // AppStrings.emailRequired;
                        'email_required'.tr;
                      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                      if (!emailRegex.hasMatch(value)) return
                        // AppStrings.emailInvalid;
                        'email_invalid'.tr;
                      return null;
                    },
                    decoration: _buildInputDecoration(
                        // AppStrings.email,
                        'email'.tr,
                        Icons.email),
                  ),
                  const SizedBox(height: AppDimens.fieldSpacing),

                  // Password
                  TextFormField(
                    controller: passwordController,
                    obscureText: !_showPassword,
                    validator: (value) {
                      if (value == null || value.isEmpty) return
                        // AppStrings.passwordRequired;
                        'password_required'.tr;
                      if (value.length < 6) return
                        // AppStrings.passwordLength;
                        'password_length'.tr;
                      return null;
                    },
                    decoration: _buildInputDecoration(
                      // AppStrings.password,
                      'password'.tr,
                      Icons.lock,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _showPassword ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () => setState(() => _showPassword = !_showPassword),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.fieldSpacing),

                  // Confirm Password
                  TextFormField(
                    controller: confirmPasswordController,
                    obscureText: !_showConfirmPassword,
                    validator: (value) {
                      if (value == null || value.isEmpty) return
                        // AppStrings.confirmPasswordRequired;
                        'confirm_password_required'.tr;
                      if (value != passwordController.text) return
                        // AppStrings.passwordsDoNotMatch;
                        'passwords_do_not_match'.tr;
                      return null;
                    },
                    decoration: _buildInputDecoration(
                      // AppStrings.confirmPassword,
                      'confirm_password'.tr,
                      Icons.lock_outline,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _showConfirmPassword ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () =>
                            setState(() => _showConfirmPassword = !_showConfirmPassword),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.pagePadding),

                  ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        try {
                          // final success = await authProvider.signUpWithEmail(
                          //   emailController.text,
                          //   passwordController.text,
                          //   context,
                          // );
                          final success = await authProvider.signUpWithEmail(
                            emailController.text,
                            passwordController.text,
                            usernameController.text,
                            context,
                          );


                          if (success && mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginPage()),
                            );
                          }
                        } on FirebaseAuthException catch (e) {
                          if (e.code == 'email-already-in-use') {
                            ScaffoldMessenger.of(context).showSnackBar(
                               SnackBar(content: Text(
                                  // AppStrings.emailAlreadyInUse
                                  'email_already_in_use'.tr
                              )),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.message ??
                                  // AppStrings.signupFailed
                                  'signup_failed'.tr
                              )),
                            );
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: AppDimens.buttonPaddingVertical, horizontal: AppDimens.buttonPaddingHorizontal),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.blueAccent,
                      elevation: 4,
                    ),
                    child:  Text(
                        // AppStrings.signUp,
                        'sign_up'.tr,
                        style: TextStyle(fontSize: AppDimens.fontBody1)),
                  ),
                  const SizedBox(height: AppDimens.pagePadding1),

                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                      );
                    },
                    child: Text(
                      // AppStrings.alreadyHaveAccount,
                      'already_have_account'.tr,
                      style: TextStyle(color: AppColors.black, fontWeight: AppDimens.mediumWeight),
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

  InputDecoration _buildInputDecoration(String hint, IconData icon, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.white,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      errorStyle: const TextStyle(color: AppColors.red, fontWeight: AppDimens.boldWeight),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}
