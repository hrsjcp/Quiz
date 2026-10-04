import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../utils/api_constants.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // ================================================================
  // API
  // ================================================================

  static const String baseUrl = ApiConstants.baseUrl;

  // ================================================================
  // FORM
  // ================================================================

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _mobileController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // ================================================================
  // STATE
  // ================================================================

  bool _isLoading = false;

  bool _obscurePassword = true;

  bool _obscureConfirmPassword = true;

  // ================================================================
  // DISPOSE
  // ================================================================

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  // ================================================================
  // REGISTER
  // ================================================================

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final url = Uri.parse('$baseUrl/register-user.php');

      final Map<String, dynamic> requestBody = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'mobile': _mobileController.text.trim(),
        'password': _passwordController.text,
      };

      debugPrint('Register API URL: $url');

      debugPrint(
        'Register Request: ${jsonEncode({'name': _nameController.text.trim(), 'email': _emailController.text.trim(), 'mobile': _mobileController.text.trim()})}',
      );

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('Register API Status: ${response.statusCode}');

      debugPrint('Register API Response: ${response.body}');

      Map<String, dynamic> responseData;

      try {
        responseData = jsonDecode(response.body);
      } catch (_) {
        throw Exception('Invalid response received from server.');
      }

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(responseData['message'] ?? 'Unable to create account.');
      }

      if (responseData['success'] != true) {
        throw Exception(responseData['message'] ?? 'Registration failed.');
      }

      if (!mounted) return;

      _showSuccessMessage(
        responseData['message'] ?? 'Account created successfully.',
      );

      // ------------------------------------------------------------
      // Navigate to Login after successful registration
      // ------------------------------------------------------------

      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    } catch (e) {
      debugPrint('Register API Error: $e');

      if (!mounted) return;

      _showErrorMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ================================================================
  // SUCCESS MESSAGE
  // ================================================================

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 21,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF159447),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  // ================================================================
  // ERROR MESSAGE
  // ================================================================

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.white,
                size: 21,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFFD9363E),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  // ================================================================
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),

      body: SafeArea(
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },

          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),

                padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),

                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 37,
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      // ==================================================
                      // TOP BAR
                      // ==================================================
                      _buildTopBar(),

                      const SizedBox(height: 18),

                      // ==================================================
                      // HEADER
                      // ==================================================
                      _buildHeader(),

                      const SizedBox(height: 24),

                      // ==================================================
                      // REGISTER FORM
                      // ==================================================
                      _buildRegisterForm(),

                      const SizedBox(height: 20),

                      // ==================================================
                      // LOGIN LINK
                      // ==================================================
                      _buildLoginLink(),

                      const SizedBox(height: 10),

                      // ==================================================
                      // FOOTER
                      // ==================================================
                      _buildFooter(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // ================================================================
  // TOP BAR
  // ================================================================

  Widget _buildTopBar() {
    return Row(
      children: [
        // ------------------------------------------------------------
        // BACK BUTTON
        // ------------------------------------------------------------
        SizedBox(
          width: 40,
          height: 40,

          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),

            child: InkWell(
              onTap: () {
                Navigator.pop(context);
              },

              borderRadius: BorderRadius.circular(12),

              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 19,
                color: Color(0xFF17213C),
              ),
            ),
          ),
        ),

        const Spacer(),

        // ------------------------------------------------------------
        // APP BRAND
        // ------------------------------------------------------------
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 30,

              decoration: BoxDecoration(
                color: const Color(0xFFE6F0FF),
                borderRadius: BorderRadius.circular(9),
              ),

              child: const Icon(
                Icons.school_rounded,
                size: 19,
                color: Color(0xFF2775E8),
              ),
            ),

            const SizedBox(width: 7),

            const Text(
              'Quiz App',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF17213C),
              ),
            ),
          ],
        ),

        const Spacer(),

        // Keeps the brand centered
        const SizedBox(width: 40),
      ],
    );
  }

  // ================================================================
  // HEADER
  // ================================================================

  Widget _buildHeader() {
    return Column(
      children: [
        // ------------------------------------------------------------
        // REGISTER ICON
        // ------------------------------------------------------------
        Container(
          width: 72,
          height: 72,

          decoration: BoxDecoration(
            color: const Color(0xFFE6F0FF),
            borderRadius: BorderRadius.circular(22),

            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2775E8).withValues(alpha: 0.10),

                blurRadius: 16,

                offset: const Offset(0, 5),
              ),
            ],
          ),

          child: const Icon(
            Icons.person_add_alt_1_rounded,
            size: 37,
            color: Color(0xFF2775E8),
          ),
        ),

        const SizedBox(height: 15),

        // ------------------------------------------------------------
        // TITLE
        // ------------------------------------------------------------
        const Text(
          'Create Account',
          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Color(0xFF101A35),
            height: 1.1,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Create your account and start learning',
          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF596985),
          ),
        ),
      ],
    );
  }

  // ================================================================
  // REGISTER FORM
  // ================================================================

  Widget _buildRegisterForm() {
    return Form(
      key: _formKey,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          // ----------------------------------------------------------
          // NAME
          // ----------------------------------------------------------
          _buildFieldLabel('Full Name'),

          const SizedBox(height: 7),

          _buildTextField(
            controller: _nameController,
            hintText: 'Enter your full name',
            prefixIcon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.name,
            validator: (value) {
              final String name = value?.trim() ?? '';

              if (name.isEmpty) {
                return 'Please enter your name';
              }

              if (name.length < 2) {
                return 'Name must contain at least 2 characters';
              }

              return null;
            },
          ),

          const SizedBox(height: 16),

          // ----------------------------------------------------------
          // EMAIL
          // ----------------------------------------------------------
          _buildFieldLabel('Email Address'),

          const SizedBox(height: 7),

          _buildTextField(
            controller: _emailController,
            hintText: 'Enter your email address',
            prefixIcon: Icons.email_outlined,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              final String email = value?.trim() ?? '';

              if (email.isEmpty) {
                return 'Please enter your email';
              }

              final RegExp emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

              if (!emailRegex.hasMatch(email)) {
                return 'Please enter a valid email address';
              }

              return null;
            },
          ),

          const SizedBox(height: 16),

          // ----------------------------------------------------------
          // MOBILE
          // ----------------------------------------------------------
          _buildFieldLabel('Mobile Number'),

          const SizedBox(height: 7),

          _buildTextField(
            controller: _mobileController,
            hintText: 'Enter your mobile number',
            prefixIcon: Icons.phone_outlined,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            validator: (value) {
              final String mobile = value?.trim() ?? '';

              if (mobile.isEmpty) {
                return 'Please enter your mobile number';
              }

              if (!RegExp(r'^[0-9]{10}$').hasMatch(mobile)) {
                return 'Enter a valid 10-digit mobile number';
              }

              return null;
            },
          ),

          const SizedBox(height: 16),

          // ----------------------------------------------------------
          // PASSWORD
          // ----------------------------------------------------------
          _buildFieldLabel('Password'),

          const SizedBox(height: 7),

          _buildTextField(
            controller: _passwordController,
            hintText: 'Create a password',
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },

              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,

                size: 21,

                color: const Color(0xFF6B7890),
              ),
            ),
            validator: (value) {
              final String password = value ?? '';

              if (password.isEmpty) {
                return 'Please create a password';
              }

              if (password.length < 8) {
                return 'Password must contain at least 8 characters';
              }

              return null;
            },
          ),

          const SizedBox(height: 16),

          // ----------------------------------------------------------
          // CONFIRM PASSWORD
          // ----------------------------------------------------------
          _buildFieldLabel('Confirm Password'),

          const SizedBox(height: 7),

          _buildTextField(
            controller: _confirmPasswordController,
            hintText: 'Re-enter your password',
            prefixIcon: Icons.lock_reset_outlined,
            obscureText: _obscureConfirmPassword,
            textInputAction: TextInputAction.done,

            onSubmitted: (_) {
              _register();
            },

            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              },

              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,

                size: 21,

                color: const Color(0xFF6B7890),
              ),
            ),

            validator: (value) {
              final String confirmPassword = value ?? '';

              if (confirmPassword.isEmpty) {
                return 'Please confirm your password';
              }

              if (confirmPassword != _passwordController.text) {
                return 'Passwords do not match';
              }

              return null;
            },
          ),

          const SizedBox(height: 22),

          // ----------------------------------------------------------
          // REGISTER BUTTON
          // ----------------------------------------------------------
          SizedBox(
            height: 50,

            child: ElevatedButton(
              onPressed: _isLoading ? null : _register,

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2775E8),

                disabledBackgroundColor: const Color(0xFF9CB9E8),

                foregroundColor: Colors.white,

                elevation: 0,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),

                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),

              child: _isLoading
                  ? const SizedBox(
                      width: 21,
                      height: 21,

                      child: CircularProgressIndicator(
                        strokeWidth: 2.3,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        Icon(Icons.person_add_alt_1_rounded, size: 20),

                        SizedBox(width: 8),

                        Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // FIELD LABEL
  // ================================================================

  Widget _buildFieldLabel(String label) {
    return Text(
      label,

      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: Color(0xFF263451),
      ),
    );
  }

  // ================================================================
  // TEXT FIELD
  // ================================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    required TextInputAction textInputAction,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    int? maxLength,
    void Function(String)? onSubmitted,
  }) {
    return TextFormField(
      controller: controller,

      obscureText: obscureText,

      keyboardType: keyboardType,

      textInputAction: textInputAction,

      onFieldSubmitted: onSubmitted,

      maxLength: maxLength,

      validator: validator,

      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Color(0xFF18223B),
      ),

      decoration: InputDecoration(
        hintText: hintText,

        hintStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: Color(0xFF7A879D),
        ),

        prefixIcon: Icon(prefixIcon, size: 21, color: const Color(0xFF65738B)),

        suffixIcon: suffixIcon,

        filled: true,

        fillColor: Colors.white,

        counterText: '',

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: const BorderSide(color: Color(0xFFDDE5F3)),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: const BorderSide(color: Color(0xFFDDE5F3)),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: const BorderSide(color: Color(0xFF2775E8), width: 1.4),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: const BorderSide(color: Color(0xFFD9363E)),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: const BorderSide(color: Color(0xFFD9363E), width: 1.4),
        ),

        errorStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: Color(0xFFD9363E),
        ),
      ),
    );
  }

  // ================================================================
  // LOGIN LINK
  // ================================================================

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Already have an account?',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF66738C),
          ),
        ),

        const SizedBox(width: 5),

        GestureDetector(
          onTap: _isLoading
              ? null
              : () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginPage()),
                  );
                },

          child: const Text(
            'Login',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2775E8),
            ),
          ),
        ),
      ],
    );
  }

  // ================================================================
  // FOOTER
  // ================================================================

  Widget _buildFooter() {
    return const Text(
      'By creating an account, you agree to our Terms & Privacy Policy.',
      textAlign: TextAlign.center,

      style: TextStyle(fontSize: 10.5, height: 1.4, color: Color(0xFF8993A7)),
    );
  }
}
