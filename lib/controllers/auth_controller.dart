import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:logger/web.dart';
import 'package:skill_finder/screens/auth_screen.dart';
import 'package:skill_finder/utils/custom_dialogs.dart';

class AuthController {
  Future<User?> createUserAccount({
    required String email,
    required String password,
    required String role,
    required BuildContext context,
  }) async {
    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      return credential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password' && context.mounted) {
        CustomDialogs.showErrorSnackBar(
          context,
          'The password provided is too weak.',
        );
      } else if (e.code == 'email-already-in-use' && context.mounted) {
        CustomDialogs.showErrorSnackBar(
          context,
          'The account already exists for that email.',
        );
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  Future<User?> signInUser({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;

      if (user != null) {
        final snapshot = await FirebaseFirestore.instance
            .collection('Users')
            .doc(user.uid)
            .get();

        if (snapshot.exists) {
          final data = snapshot.data();
          final role = data?['role'] ?? 'User';
          Logger().d("User Role found: $role");
        } else {
          Logger().w("User document not found in Firestore for UID: ${user.uid}");
          // Optionally create the document here if it's missing, 
          // or just handle it in the provider.
        }
      }

      return user;
    } on FirebaseAuthException catch (e) {
      Logger().e("Firebase Auth Error: ${e.code} - ${e.message}");
      if (e.code == 'invalid-credential' || e.code == 'user-not-found' || e.code == 'wrong-password') {
        CustomDialogs.showErrorSnackBar(
          context,
          'Invalid email or password. Please try again.',
        );
      } else {
        CustomDialogs.showErrorSnackBar(context, e.message ?? 'Authentication failed');
      }
      return null;
    } catch (e) {
      Logger().e("General Sign In Error: $e");
      CustomDialogs.showErrorSnackBar(context, 'An unexpected error occurred during sign in.');
      return null;
    }
  }

  Future<void> signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => AuthScreen()),
    );
  }
}
