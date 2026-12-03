import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../services/storage_helper.dart';
import 'home_screen.dart';

// ============================================================================
// SIGNUP SCREEN - JUSTDOIT (Week 7: Form & Validation)
//
// STUDENT GUIDE:
// This is the Sign Up / Registration Screen.
// Here you will learn 3 core Flutter Form concepts:
// 1. GlobalKey<FormState>: Master key to validate all input fields simultaneously.
// 2. TextEditingController: Bridge to capture and read user text input.
// 3. validator: Rule checker (e.g., non-empty, minimum 6 characters for password).
// ============================================================================

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // --------------------------------------------------------------------------
  // 1. FORM KEY & CONTROLLERS
  // --------------------------------------------------------------------------
  // _formKey acts as the validator lock before data is submitted
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Controllers to read text typed into each TextFormField
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _classController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // State to toggle password visibility (hide/show characters)
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Create JustDoIt Account',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            // ------------------------------------------------------------------
            // 2. FORM WIDGET
            // Form wraps all TextFormFields so they can be validated together
            // ------------------------------------------------------------------
            child: Form(
              key: _formKey, // Attach form key here
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header & Greeting
                  const Text(
                    'Join JustDoIt',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Make an account to start finding competitions.',
                    style: TextStyle(fontSize: 14, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 28),

                  // ============================================================
                  // INPUT 1: FULL NAME
                  // ============================================================
                  const Text(
                    'Full Name',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Alex Johnson',
                      prefixIcon: Icon(Icons.person_outline, color: AppColors.navy),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                    ),
                    // VALIDATOR: Cannot be empty, min 3 characters
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Full name is required';
                      }
                      if (value.trim().length < 3) {
                        return 'Name must be at least 3 characters';
                      }
                      return null; // null means VALID
                    },
                  ),
                  const SizedBox(height: 18),

                  // ============================================================
                  // INPUT 2: CLASS & STUDENT ID
                  // ============================================================
                  const Text(
                    'School / Class',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _classController,
                    decoration: const InputDecoration(
                      hintText: 'e.g. AGS, Grade 10-B',
                      prefixIcon: Icon(Icons.school_outlined, color: AppColors.navy),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                    ),
                    // VALIDATOR: Cannot be empty
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'School / Class is required';
                      }
                      return null; // Valid
                    },
                  ),
                  const SizedBox(height: 18),

                  // ============================================================
                  // INPUT 3: PASSWORD
                  // ============================================================
                  const Text(
                    'Password',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword, // Hides typed characters
                    decoration: InputDecoration(
                      hintText: 'Minimum 6 characters',
                      prefixIcon: const Icon(Icons.lock_outline, color: AppColors.navy),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off : Icons.visibility,
                          color: AppColors.textGrey,
                        ),
                        onPressed: () {
                          // Toggle visibility on eye icon tap
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                    ),
                    // VALIDATOR: Minimum 6 characters
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null; // Valid
                    },
                  ),
                  const SizedBox(height: 18),

                  // ============================================================
                  // INPUT 4: CONFIRM PASSWORD
                  // ============================================================
                  const Text(
                    'Confirm Password',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscurePassword,
                    decoration: const InputDecoration(
                      hintText: 'Re-enter your password',
                      prefixIcon: Icon(Icons.lock_reset_outlined, color: AppColors.navy),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                    ),
                    // VALIDATOR: Must match initial password
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }
                      if (value != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null; // Valid
                    },
                  ),
                  const SizedBox(height: 32),

                  // ============================================================
                  // 3. SUBMIT BUTTON (SIGN UP NOW)
                  // ============================================================
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      onPressed: () async {
                        // Validate all fields simultaneously
                        if (_formKey.currentState!.validate()) {
                          final userName = _nameController.text.trim();

                          // Week 14: remember the name for next time
                          await StorageHelper.saveUserName(userName);
                          if (!mounted) return;

                          // 1. Show success SnackBar
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Welcome, $userName! Account created successfully.'),
                              backgroundColor: AppColors.navy,
                              duration: const Duration(seconds: 2),
                            ),
                          );

                          // 2. Go to HomeScreen carrying the registered name
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HomeScreen(userName: userName),
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'Sign Up Now',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Back to Login Button
                  Center(
                    child: TextButton(
                      onPressed: () {
                        // Pop back to LoginScreen
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'Already have an account? Log in here',
                        style: TextStyle(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

  // --------------------------------------------------------------------------
  // DISPOSE CONTROLLERS (Prevents device memory leaks)
  // --------------------------------------------------------------------------
  @override
  void dispose() {
    _nameController.dispose();
    _classController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
