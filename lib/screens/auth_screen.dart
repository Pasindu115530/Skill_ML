import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skill_finder/components/custom_button.dart';
import 'package:skill_finder/components/custom_text_field.dart';
import 'package:skill_finder/providers/auth_state_provider.dart';
import 'package:skill_finder/utils/custom_colors.dart';

class AuthScreen extends StatefulWidget {
  final String authScreenType;

  const AuthScreen({super.key, this.authScreenType = 'signup'});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late String authScreenType;
  String? selectedRole;

  @override
  void initState() {
    super.initState();
    authScreenType = widget.authScreenType;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          authScreenType == 'signup' ? 'Sign Up' : 'Sign In',
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
        ),
      ),
      body: Consumer<AuthStateProvider>(
        builder: (context, authProvider, child) {
          return SingleChildScrollView( // Added to prevent keyboard overflow
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (authScreenType == 'signup')
                  CustomTextField(
                    label: 'Full Name',
                    controller: authProvider.nameController,
                  ),
                CustomTextField(
                  label: 'Email',
                  controller: authProvider.emailController,
                ),
                CustomTextField(
                  label: 'Password',
                  isPassword: true,
                  controller: authProvider.passwordController,
                ),
                if (authScreenType == 'signup')
                  CustomTextField(
                    label: 'Confirm Password',
                    isPassword: true,
                    controller: authProvider.confirmPasswordController,
                  ),

                const SizedBox(height: 16),
                CustomButton(
                  buttonColor: CustomColors.primaryColor,
                  text: authScreenType == 'signup'
                      ? 'Sign up'
                      : authScreenType == 'signin'
                          ? 'Sign in'
                          : 'Reset Password',
                  onTap: () {
                    // --- FIXED LOGIC BLOCK ---
                    if (authScreenType == 'signup') {
                      context.read<AuthStateProvider>().signupUser(
                            context,
                            'User', // Default role to User
                          );
                    } else if (authScreenType == 'signin') {
                      context.read<AuthStateProvider>().signInUser(context);
                    }
                    // -------------------------
                  },
                ),

                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        authScreenType = authScreenType == 'signin' ? 'signup' : 'signin';
                      });
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF618A8A),
                    ),
                    child: Text(
                      authScreenType == 'signin'
                          ? "Don't have an account? Sign up"
                          : "Already have an account? Sign in",
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}