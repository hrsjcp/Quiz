import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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

  // Secure storage for JWT access token.
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _tokenTypeKey = 'token_type';
  static const String _tokenExpiresInKey = 'token_expires_in';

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

    // --------------------------------------------------------------
    // Validate form
    // --------------------------------------------------------------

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
      // ------------------------------------------------------------
      // API URL
      // ------------------------------------------------------------

      final Uri url = Uri.parse('$baseUrl/login-user.php');

      // ------------------------------------------------------------
      // Request body
      // ------------------------------------------------------------

      final Map<String, dynamic> requestBody = {
        'user_id': _userIdController.text.trim(),
        'password': _passwordController.text,
      };

      debugPrint('==========================================');
      debugPrint('LOGIN API');
      debugPrint('==========================================');
      debugPrint('URL: $url');
      debugPrint('User ID: ${_userIdController.text.trim()}');

      // ------------------------------------------------------------
      // API request
      // ------------------------------------------------------------

      final http.Response response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 20));

      debugPrint('Status Code: ${response.statusCode}');

      // Do not log the full response because it contains the JWT access token.

      // ------------------------------------------------------------
      // Parse JSON
      // ------------------------------------------------------------

      Map<String, dynamic> responseData;

      try {
        final dynamic decoded = jsonDecode(response.body);

        if (decoded is! Map<String, dynamic>) {
          throw Exception('Invalid response format from server.');
        }

        responseData = decoded;
      } catch (e) {
        debugPrint('JSON Parse Error: $e');

        throw Exception('Invalid response received from server.');
      }

      // ------------------------------------------------------------
      // HTTP status check
      // ------------------------------------------------------------

      if (response.statusCode != 200) {
        throw Exception(
          responseData['message']?.toString() ?? 'Unable to login.',
        );
      }

      // ------------------------------------------------------------
      // API success check
      // ------------------------------------------------------------

      if (responseData['success'] != true) {
        throw Exception(
          responseData['message']?.toString() ?? 'Invalid user ID or password.',
        );
      }

      // ------------------------------------------------------------
      // Save login session
      // ------------------------------------------------------------

      await _saveLoginSession(responseData);

      if (!mounted) {
        return;
      }

      // ------------------------------------------------------------
      // Success message
      // ------------------------------------------------------------

      _showSuccessMessage(
        responseData['message']?.toString() ?? 'Login successful.',
      );

      // ------------------------------------------------------------
      // Small delay so user can see success message
      // ------------------------------------------------------------

      await Future.delayed(const Duration(milliseconds: 700));

      if (!mounted) {
        return;
      }

      // ------------------------------------------------------------
      // Go back to Home Page
      // ------------------------------------------------------------

      Navigator.pop(context);
    } on Exception catch (e) {
      debugPrint('Login Error: $e');

      if (!mounted) {
        return;
      }

      _showErrorMessage(e.toString().replaceFirst('Exception: ', ''));
    } catch (e) {
      debugPrint('Unexpected Login Error: $e');

      if (!mounted) {
        return;
      }

      _showErrorMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ================================================================
  // SAVE LOGIN SESSION
  // ================================================================

  Future<void> _saveLoginSession(Map<String, dynamic> responseData) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // --------------------------------------------------------------
    // Get token object from login API response
    // --------------------------------------------------------------

    final dynamic tokenData = responseData['token'];

    if (tokenData is! Map<String, dynamic>) {
      throw Exception('Login response does not contain a valid token.');
    }

    // --------------------------------------------------------------
    // Save access token securely
    // --------------------------------------------------------------

    final String accessToken =
        tokenData['access_token']?.toString().trim() ?? '';

    if (accessToken.isEmpty) {
      throw Exception('Login response does not contain an access token.');
    }

    await _secureStorage.write(key: _accessTokenKey, value: accessToken);

    // --------------------------------------------------------------
    // Save refresh token securely
    // --------------------------------------------------------------

    final String refreshToken =
        tokenData['refresh_token']?.toString().trim() ?? '';

    if (refreshToken.isEmpty) {
      throw Exception('Login response does not contain a refresh token.');
    }

    await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);

    // --------------------------------------------------------------
    // Save token type
    // --------------------------------------------------------------

    final String tokenType = tokenData['token_type']?.toString() ?? 'Bearer';

    await _secureStorage.write(key: _tokenTypeKey, value: tokenType);

    // --------------------------------------------------------------
    // Save access-token expiry duration
    // --------------------------------------------------------------

    final dynamic expiresIn = tokenData['expires_in'];

    if (expiresIn != null) {
      await _secureStorage.write(
        key: _tokenExpiresInKey,
        value: expiresIn.toString(),
      );
    } else {
      await _secureStorage.delete(key: _tokenExpiresInKey);
    }

    // Optional: save refresh-token expiry duration.
    final dynamic refreshExpiresIn = tokenData['refresh_expires_in'];

    if (refreshExpiresIn != null) {
      await _secureStorage.write(
        key: 'refresh_token_expires_in',
        value: refreshExpiresIn.toString(),
      );
    } else {
      await _secureStorage.delete(key: 'refresh_token_expires_in');
    }

    debugPrint('Access token and refresh token saved securely.');

    // --------------------------------------------------------------
    // Get user object from API response
    // --------------------------------------------------------------

    final dynamic userData = responseData['user'];

    // --------------------------------------------------------------
    // Save login status
    // --------------------------------------------------------------

    await prefs.setBool('is_logged_in', true);

    // --------------------------------------------------------------
    // Save complete user object and commonly used fields
    // --------------------------------------------------------------

    if (userData is Map<String, dynamic>) {
      await prefs.setString('logged_in_user', jsonEncode(userData));

      if (userData['id'] != null) {
        await prefs.setString('user_id', userData['id'].toString());
      }

      if (userData['user_id'] != null) {
        await prefs.setString('user_code', userData['user_id'].toString());
      }

      if (userData['name'] != null) {
        await prefs.setString('user_name', userData['name'].toString());
      }

      if (userData['email'] != null) {
        await prefs.setString('user_email', userData['email'].toString());
      }

      if (userData['mobile'] != null) {
        await prefs.setString('user_mobile', userData['mobile'].toString());
      }

      if (userData['standard_id'] != null) {
        await prefs.setString(
          'standard_id',
          userData['standard_id'].toString(),
        );
      }

      if (userData['is_premium'] != null) {
        final dynamic premiumValue = userData['is_premium'];

        final bool isPremium =
            premiumValue == true || premiumValue == 1 || premiumValue == '1';

        await prefs.setBool('is_premium', isPremium);
      }

      if (userData['profile_image'] != null) {
        await prefs.setString(
          'profile_image',
          userData['profile_image'].toString(),
        );
      }
    }

    // --------------------------------------------------------------
    // Save complete API response
    // --------------------------------------------------------------

    await prefs.setString('login_response', jsonEncode(responseData));

    debugPrint('Login session saved successfully.');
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
