// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get_core/get_core.dart';
// import 'package:get/get_navigation/src/extension_navigation.dart';
// import 'package:get/get_utils/src/extensions/internacionalization.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:provider/provider.dart';
// import 'package:task_manager_app/Pages/Home/tab_bar.dart';
// import 'package:task_manager_app/Pages/Login/forgot_password.dart';
// import 'package:task_manager_app/Pages/Login/signup_page.dart';
// import 'package:task_manager_app/provider/auth_provider.dart' as my_auth;
// import 'package:task_manager_app/provider/auth_provider.dart';
// import 'package:lottie/lottie.dart';
// import 'package:task_manager_app/util/constants.dart';
// import 'package:task_manager_app/util/string_constants.dart';
//
//
// class LoginPage extends StatefulWidget {
//   const LoginPage({super.key});
//
//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }
//
// class _LoginPageState extends State<LoginPage> {
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();
//
//   final _formKey = GlobalKey<FormState>();
//   bool isLoading = false;
//   bool _showPassword = false;
//   User? user;
//
//
//   Future<void> signInWithGoogle(BuildContext context) async {
//     try {
//       _showLoadingDialog();
//
//       final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
//       if (googleUser == null) return;
//
//       final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
//
//       final credential = GoogleAuthProvider.credential(
//         accessToken: googleAuth.accessToken,
//         idToken: googleAuth.idToken,
//       );
//
//       UserCredential userCredential =
//       await FirebaseAuth.instance.signInWithCredential(credential);
//
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => TabBarPage(selectedIndex: 0,)),
//       );
//     } catch (e) {
//       debugPrint('Google sign-in failed: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Google Sign-In Failed: $e')),
//       );
//     }
//   }
//
//   // Future<void> signOut() async {
//   //   await GoogleSignIn().signOut();
//   //   await FirebaseAuth.instance.signOut();
//   //   setState(() => user = null);
//   // }
//
//   void _login() async {
//     final auth = Provider.of<my_auth.AuthProvider>(context, listen: false);
//     if (_formKey.currentState!.validate()) {
//       _showLoadingDialog();
//
//       setState(() => isLoading = true);
//
//       final result = await auth.signIn(
//         emailController.text.trim(),
//         passwordController.text.trim(),
//       );
//
//       setState(() => isLoading = false);
//
//       if (result != null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(result), backgroundColor: Colors.red),
//         );
//       } else {
//         // ✅ Login successful, now navigate to home
//         if (mounted) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => const TabBarPage(selectedIndex: 0)),
//           );
//         }
//       }
//     }
//   }
//
//   void _showLoadingDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) {
//         return Dialog(
//           backgroundColor: Colors.transparent,
//           child: Container(
//             padding: const EdgeInsets.all(20),
//             // decoration: BoxDecoration(
//             //   color: Colors.white,
//             //   borderRadius: BorderRadius.circular(16),
//             // ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Lottie.network(
//                   'https://assets10.lottiefiles.com/packages/lf20_usmfx6bp.json',
//                   height: AppDimens.imageHeight,
//                 ),
//                 const SizedBox(height: AppDimens.pagePadding2),
//                  Text(
//                   "signing_you".tr,
//                   // AppStrings.signingyou,
//                   style: TextStyle(fontSize: AppDimens.fontBody, fontWeight: AppDimens.semiBoldWeight,color: AppColors.white),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final creenHeight = MediaQuery.of(context).size.height;
//     return Scaffold(
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         actions: [
//           PopupMenuButton<String>(
//             icon: const Icon(Icons.more_vert, color: Colors.white),
//             onSelected: (String value) {
//               if (value == 'hi') {
//                 Get.updateLocale(const Locale('hi', 'IN'));
//               } else if (value == 'mr') {
//                 Get.updateLocale(const Locale('mr', 'IN'));
//               } else {
//                 Get.updateLocale(const Locale('en', 'US'));
//               }
//             },
//             itemBuilder: (BuildContext context) => [
//               const PopupMenuItem(value: 'en', child: Text('English')),
//               const PopupMenuItem(value: 'hi', child: Text('हिंदी')),
//               const PopupMenuItem(value: 'mr', child: Text('मराठी')),
//             ],
//           ),
//         ],
//       ),
//
//       body: Container(
//         padding: const EdgeInsets.all(AppDimens.pagePadding),
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             // colors: [Color(0xFF1FA2FF), Color(0xFF12D8FA), Color(0xFFA6FFCB)],
//             colors: [AppColors.primaryGradientStart, AppColors.primaryGradientMiddle, AppColors.primaryGradientEnd],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: Center(
//           child: SingleChildScrollView(
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 children: [
//                   // const Icon(Icons.login_rounded, size: 80, color: Colors.white),
//                   Lottie.network(
//                     'https://assets4.lottiefiles.com/packages/lf20_jcikwtux.json',
//                     height: AppDimens.imageHeight1,
//                   ),
//                   const SizedBox(height: AppDimens.fieldSpacing),
//                    Text(
//                     // AppStrings.login,
//                     'login'.tr,
//                     style: TextStyle(fontSize: AppDimens.fontTitle, fontWeight: AppDimens.boldWeight, color: AppColors.white),
//                   ),
//
//                   const SizedBox(height: AppDimens.sectionSpacing),
//                   TextFormField(
//                     controller: emailController,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) return
//                         // AppStrings.emailRequired;
//                         'email_required'.tr;
//                       final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
//                       if (!emailRegex.hasMatch(value)) return
//                         // AppStrings.emailInvalid;
//                         'email_invalid'.tr;
//                       return null;
//                     },
//                     decoration: _buildInputDecoration(
//                         // AppStrings.email,
//                         'email'.tr,
//                         Icons.email),
//                   ),
//                   const SizedBox(height: AppDimens.fieldSpacing),
//                   TextFormField(
//                     controller: passwordController,
//                     obscureText: !_showPassword,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) return
//                         // AppStrings.passwordRequired;
//                         'password_required'.tr;
//                       if (value.length < 6) return
//                         // AppStrings.passwordLength;
//                         'password_length'.tr;
//                       return null;
//                     },
//                     decoration: _buildInputDecoration(
//                       // AppStrings.password,
//                       'password'.tr,
//                       Icons.lock,
//                       suffixIcon: IconButton(
//                         icon: Icon(
//                           _showPassword ? Icons.visibility : Icons.visibility_off,
//                         ),
//                         onPressed: () => setState(() => _showPassword = !_showPassword),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: AppDimens.pagePadding),
//                   ElevatedButton(
//                     onPressed: isLoading ? null : _login,
//                     child: isLoading
//                         ? const CircularProgressIndicator()
//                         : Text(
//                         // AppStrings.login
//                         'login'.tr
//                     ),
//                   ),
//                   TextButton(
//                     onPressed: () => Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (_) => ForgotPasswordPage()),
//                     ),
//                     child:  Text(
//                         // AppStrings.forgotPassword
//                         'forgot_password'.tr
//                     ),
//                   ),
//                   TextButton(
//                     onPressed: () => Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (_) => const SignupPage()),
//                     ),
//                     child: Text(
//                         // AppStrings.dontHaveAccount
//                         'dont_have_account'.tr
//                     ),
//                   ),
//                   const SizedBox(height: AppDimens.pagePadding1),
//
//                   ElevatedButton(
//                     // onPressed: signInWithGoogle,
//                     onPressed: () => signInWithGoogle(context),
//                     style: ElevatedButton.styleFrom(
//                       foregroundColor: AppColors.black87,
//                       backgroundColor: AppColors.white,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(30),
//                       ),
//                       padding: EdgeInsets.symmetric(vertical: AppDimens.buttonPaddingVertical2, horizontal: AppDimens.buttonPaddingHorizontal1),
//                       elevation: 5,
//                       shadowColor: AppColors.black45,
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Image.network(
//                           'https://upload.wikimedia.org/wikipedia/commons/0/09/IOS_Google_icon.png',
//                           height: AppDimens.imageHeight2,
//                           width: AppDimens.imageWidth,
//                         ),
//                         SizedBox(width: AppDimens.pagePadding2),
//                         Text(
//                           // AppStrings.signInWithGoogle,
//                           'sign_in_with_google'.tr,
//                           style: TextStyle(
//                             color: AppColors.black87,
//                             fontWeight: AppDimens.semiBoldWeight,
//                             fontSize: AppDimens.fontBody1,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   InputDecoration _buildInputDecoration(String hint, IconData icon, {Widget? suffixIcon}) {
//     return InputDecoration(
//       hintText: hint,
//       filled: true,
//       fillColor: AppColors.white,
//       prefixIcon: Icon(icon),
//       suffixIcon: suffixIcon,
//       errorStyle: const TextStyle(color: AppColors.red, fontWeight: AppDimens.boldWeight),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide.none,
//       ),
//     );
//   }
// }

import 'package:animated_background/animated_background.dart';
import 'package:flutter/material.dart' as flutter;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/get_core.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:rive/rive.dart' as rive;
import 'package:rive/rive.dart';
import 'package:task_manager_app/Pages/Home/tab_bar.dart';
import 'package:task_manager_app/Pages/Login/forgot_password.dart';
import 'package:task_manager_app/Pages/Login/signup_page.dart';
import 'package:task_manager_app/provider/auth_provider.dart' as my_auth;
import 'package:task_manager_app/util/constants.dart';
import 'package:task_manager_app/util/string_constants.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>  with TickerProviderStateMixin{
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool _showPassword = false;
  User? user;

  late rive.StateMachineController _riveController;
  rive.SMIBool? isChecking;
  rive.SMINumber? numLook;
  rive.SMIBool? isHandsUp;
  rive.SMITrigger? trigSuccess;
  rive.SMITrigger? trigFail;

  void _onRiveInit(rive.Artboard artboard) {
    _riveController = rive.StateMachineController.fromArtboard(
      artboard,
      "Login Machine",
    )!;
    artboard.addController(_riveController);

    isChecking = _riveController.findInput<bool>('isChecking') as rive.SMIBool?;
    numLook = _riveController.findInput<double>('numLook') as rive.SMINumber?;
    isHandsUp = _riveController.findInput<bool>('isHandsUp') as rive.SMIBool?;
    // trigSuccess = _riveController.findInput('trigSuccess') as rive.SMITrigger?;
    // trigFail = _riveController.findInput('trigFail') as rive.SMITrigger?;
    trigSuccess = _riveController.findSMI<rive.SMITrigger>('trigSuccess');
    trigFail = _riveController.findSMI<rive.SMITrigger>('trigFail');



    debugPrint(
        "Inputs loaded: isChecking=$isChecking, "
        "numLook=$numLook, "
        "isHandsUp=$isHandsUp,"
            " trigSuccess=$trigSuccess, "
            "trigFail=$trigFail");
  }

  Future<void> signInWithGoogle(BuildContext context) async {
    try {
      _showLoadingDialog();

      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const TabBarPage(selectedIndex: 0)),
      );
    } catch (e) {
      debugPrint('Google sign-in failed: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google Sign-In Failed: $e')),
      );
    }
  }

  void _login() async {
    final auth = Provider.of<my_auth.AuthProvider>(context, listen: false);
    if (_formKey.currentState!.validate()) {
      _showLoadingDialog();

      setState(() => isLoading = true);

      final result = await auth.signIn(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      setState(() => isLoading = false);
      Navigator.pop(context);

      if (result != null) {
        trigFail?.fire();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result), backgroundColor: Colors.red),
        );
      } else {
        trigSuccess?.fire();
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const TabBarPage(selectedIndex: 0)),
          );
        }
      }
    }
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return const Dialog(
          backgroundColor: Colors.transparent,
          child: Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (String value) {
              if (value == 'hi') {
                Get.updateLocale(const Locale('hi', 'IN'));
              } else if (value == 'mr') {
                Get.updateLocale(const Locale('mr', 'IN'));
              } else {
                Get.updateLocale(const Locale('en', 'US'));
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(value: 'en', child: Text('English')),
              const PopupMenuItem(value: 'hi', child: Text('हिंदी')),
              const PopupMenuItem(value: 'mr', child: Text('मराठी')),
            ],
          ),
        ],
      ),
      body: flutter.Stack(
        children: [
          // AnimatedBackground(
          //   vsync: this,
          //   behaviour: RandomParticleBehaviour(
          //     options: const ParticleOptions(
          //       spawnMaxRadius: 50,   // radius of background object
          //       spawnMinSpeed: 15,    // min speed
          //       spawnMaxSpeed: 40,    // max speed
          //       spawnOpacity: 0.3,    // transparency
          //       particleCount: 70,    // no. of objects
          //       baseColor: Colors.blueAccent,
          //     ),
          //   ),
          //   child: const SizedBox.expand(), // fills the background
          // ),

           Container(
            padding: EdgeInsets.all(AppDimens.pagePadding),
            decoration: BoxDecoration(
              // color: Colors.blueAccent
              gradient: flutter.LinearGradient(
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
                      // 🔹 Rive animation
                      SizedBox(
                        height: 250,
                        child: RiveAnimation.asset(
                          'assets/animations/rive_animation/animated_login_character.riv',
                          fit: BoxFit.contain,
                          onInit: _onRiveInit,
                        ),
                      ),
                      const SizedBox(height: AppDimens.fieldSpacing),
                      Text(
                        'login'.tr,
                        style: TextStyle(
                            fontSize: AppDimens.fontTitle,
                            fontWeight: AppDimens.boldWeight,
                            color: AppColors.white),
                      ),

                      const SizedBox(height: AppDimens.sectionSpacing),
                      TextFormField(
                        controller: emailController,
                        onChanged: (value) {
                          if (isChecking != null) {
                            isChecking!.value = true;
                          }
                          if (numLook != null) {
                            numLook!.value = value.length.toDouble().clamp(0, 10); // move eyes
                          }
                        },
                        onFieldSubmitted: (value) {
                          isChecking?.value = false; // stop checking
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'email_required'.tr;
                          final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                          if (!emailRegex.hasMatch(value)) return 'email_invalid'.tr;
                          return null;
                        },
                        decoration: _buildInputDecoration('email'.tr, Icons.email),
                      ),
                      const SizedBox(height: AppDimens.fieldSpacing),
                      TextFormField(
                        controller: passwordController,
                        obscureText: !_showPassword,
                        onTap: () {
                          isHandsUp?.value = true;
                        },
                        onFieldSubmitted: (value) {
                          isHandsUp?.value = false;
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'password_required'.tr;
                          if (value.length < 6) return 'password_length'.tr;
                          return null;
                        },
                        decoration: _buildInputDecoration(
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
                      const SizedBox(height: AppDimens.pagePadding),
                      ElevatedButton(
                        onPressed: isLoading ? null : _login,
                        child: isLoading
                            ? const CircularProgressIndicator()
                            : Text('login'.tr),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ForgotPasswordPage()),
                        ),
                        child: Text('forgot_password'.tr),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SignupPage()),
                        ),
                        child: Text('dont_have_account'.tr),
                      ),
                      const SizedBox(height: AppDimens.pagePadding1),

                      ElevatedButton(
                        onPressed: () => signInWithGoogle(context),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: AppColors.black87,
                          backgroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: EdgeInsets.symmetric(
                              vertical: AppDimens.buttonPaddingVertical2,
                              horizontal: AppDimens.buttonPaddingHorizontal1),
                          elevation: 5,
                          shadowColor: AppColors.black45,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            flutter.Image.network(
                              'https://upload.wikimedia.org/wikipedia/commons/0/09/IOS_Google_icon.png',
                              height: AppDimens.imageHeight2,
                              width: AppDimens.imageWidth,
                            ),
                            SizedBox(width: AppDimens.pagePadding2),
                            Text(
                              'sign_in_with_google'.tr,
                              style: TextStyle(
                                color: AppColors.black87,
                                fontWeight: AppDimens.semiBoldWeight,
                                fontSize: AppDimens.fontBody1,
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),

        ],

      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, IconData icon,
      {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.white,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      errorStyle: const TextStyle(
          color: AppColors.red, fontWeight: AppDimens.boldWeight),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}
