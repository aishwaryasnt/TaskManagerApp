import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:task_manager_app/Pages/Login/login_page.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // success
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An unexpected error occurred';
    }
  }

  Future<void> signUp(String email, String password, BuildContext context) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  // Future<bool> signUpWithEmail(String email, String password, BuildContext context) async {
  //   try {
  //     await _auth.createUserWithEmailAndPassword(email: email, password: password);
  //     return true;
  //   } on FirebaseAuthException catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text(e.message ?? "Signup failed")),
  //     );
  //     return false;
  //   }
  // }

  Future<bool> signUpWithEmail(
      String email, String password, String username, BuildContext context) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await userCredential.user!.updateDisplayName(username);
      await userCredential.user!.reload();

      return true;
    } on FirebaseAuthException catch (e) {
      showSnackBar(context, e.message ?? 'Signup failed');
      return false;
    } catch (e) {
      showSnackBar(context, 'Error: $e');
      return false;
    }
  }



  Future<void> resetPassword(String email, BuildContext context) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      showSnackBar(context, "Password reset link sent on Mail!");
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  Future<void> signOut(BuildContext context) async {
    try {
      final googleSignIn = GoogleSignIn();
      final isSignedIn = await googleSignIn.isSignedIn();

      if (isSignedIn) {
        await googleSignIn.signOut();
      }

      await _auth.signOut();

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
            (Route<dynamic> route) => false,
      );
    } catch (e) {
      showSnackBar(context, 'Logout failed: $e');
    }
  }

  // Future<void> signOut() async {
  //   await _auth.signOut();
  // }

  void showSnackBar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
