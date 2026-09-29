import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../utils/api_constants.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // ================================================================
  // API
  // ================================================================

  static const String baseUrl = ApiConstants.baseUrl;

  // ================================================================
  // FORM
  // ================================================================

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _userIdController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  // ================================================================
  // STATE
  // ================================================================

  bool _isLoading = false;

  bool _obscurePassword = true;

  // ================================================================
  // DISPOSE
  // ================================================================

  @override
  void dispose() {
    _userIdController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  // ================================================================
  // LOGIN
  // ================================================================

  Future<void> _login() async {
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
      final url = Uri.parse('$baseUrl/login-user.php');

      final Map<String, dynamic> requestBody = {
        'user_id': _userIdController.text.trim(),
        'password': _passwordController.text,
      };

      debugPrint('Login API URL: $url');

      debugPrint('Login User ID: ${_userIdController.text.trim()}');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('Login API Status: ${response.statusCode}');

      debugPrint('Login API Response: ${response.body}');

      Map<String, dynamic> responseData;

      try {
        responseData = jsonDecode(response.body);
      } catch (_) {
        throw Exception('Invalid response received from server.');
      }

      if (response.statusCode != 200) {
        throw Exception(responseData['message'] ?? 'Unable to login.');
      }

      if (responseData['success'] != true) {
        throw Exception(
          responseData['message'] ?? 'Invalid user ID or password.',
        );
      }

      if (!mounted) return;

      _showSuccessMessage(responseData['message'] ?? 'Login successful.');

      // ------------------------------------------------------------
      // TODO:
      // Save logged-in user data locally here.
      //
      // We can implement SharedPreferences/session
      // after the Login API is finalized.
      // ------------------------------------------------------------

      await Future.delayed(const Duration(milliseconds: 700));

      if (!mounted) return;

      // Go back to Home page.
      //
      // Since Login was opened from Home, popping removes
      // the Login page and returns to Home.
      Navigator.pop(context);
    } catch (e) {
      debugPrint('Login API Error: $e');

      if (!mounted) return;

      _showErrorMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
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

                      const SizedBox(height: 28),

                      // ==================================================
                      // HEADER
                      // ==================================================
                      _buildHeader(),

                      const SizedBox(height: 28),

                      // ==================================================
                      // LOGIN FORM
                      // ==================================================
                      _buildLoginForm(),

                      const SizedBox(height: 22),

                      // ==================================================
                      // REGISTER LINK
                      // ==================================================
                      _buildRegisterLink(),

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
        // LOGIN ICON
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
            Icons.login_rounded,
            size: 37,
            color: Color(0xFF2775E8),
          ),
        ),

        const SizedBox(height: 15),

        // ------------------------------------------------------------
        // TITLE
        // ------------------------------------------------------------
        const Text(
          'Welcome Back',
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
          'Login to continue your learning journey',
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
  // LOGIN FORM
  // ================================================================

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          // ----------------------------------------------------------
          // USER ID
          // ----------------------------------------------------------
          _buildFieldLabel('User ID'),

          const SizedBox(height: 7),

          _buildTextField(
            controller: _userIdController,
            hintText: 'Enter your user ID',
            prefixIcon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.text,
            validator: (value) {
              final String userId = value?.trim() ?? '';

              if (userId.isEmpty) {
                return 'Please enter your user ID';
              }

              return null;
            },
          ),

          const SizedBox(height: 17),

          // ----------------------------------------------------------
          // PASSWORD
          // ----------------------------------------------------------
          _buildFieldLabel('Password'),

          const SizedBox(height: 7),

          _buildTextField(
            controller: _passwordController,
            hintText: 'Enter your password',
            prefixIcon: Icons.lock_outline_rounded,
            textInputAction: TextInputAction.done,
            obscureText: _obscurePassword,

            onSubmitted: (_) {
              _login();
            },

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
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }

              return null;
            },
          ),

          const SizedBox(height: 23),

          // ----------------------------------------------------------
          // LOGIN BUTTON
          // ----------------------------------------------------------
          SizedBox(
            height: 50,

            child: ElevatedButton(
              onPressed: _isLoading ? null : _login,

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
                        Icon(Icons.login_rounded, size: 20),

                        SizedBox(width: 8),

                        Text(
                          'Login',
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
    void Function(String)? onSubmitted,
  }) {
    return TextFormField(
      controller: controller,

      obscureText: obscureText,

      keyboardType: keyboardType,

      textInputAction: textInputAction,

      onFieldSubmitted: onSubmitted,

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
  // REGISTER LINK
  // ================================================================

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,

      children: [
        const Text(
          "Don't have an account?",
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
                    MaterialPageRoute(
                      builder: (context) => const RegisterPage(),
                    ),
                  );
                },

          child: const Text(
            'Register',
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
      'Login securely to access your quiz history and progress.',
      textAlign: TextAlign.center,

      style: TextStyle(fontSize: 10.5, height: 1.4, color: Color(0xFF8993A7)),
    );
  }
}
