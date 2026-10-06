import 'dart:async';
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

  final TextEditingController _otpController = TextEditingController();

  // ================================================================
  // STATE
  // ================================================================

  bool _isLoading = false;

  bool _isSendingOtp = false;

  bool _isVerifyingOtp = false;

  bool _isSendingWelcomeEmail = false;

  bool _emailVerified = false;

  bool _otpSent = false;

  bool _obscurePassword = true;

  bool _obscureConfirmPassword = true;

  int _resendSeconds = 0;

  Timer? _resendTimer;

  // ================================================================
  // INIT
  // ================================================================

  @override
  void initState() {
    super.initState();

    _emailController.addListener(_onEmailChanged);
  }

  // ================================================================
  // EMAIL CHANGE
  // ================================================================

  void _onEmailChanged() {
    if (_emailVerified || _otpSent) {
      if (!mounted) return;

      setState(() {
        _emailVerified = false;
        _otpSent = false;
        _otpController.clear();
        _resendSeconds = 0;
      });

      _resendTimer?.cancel();
    }
  }

  // ================================================================
  // DISPOSE
  // ================================================================

  @override
  void dispose() {
    _resendTimer?.cancel();

    _emailController.removeListener(_onEmailChanged);

    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();

    super.dispose();
  }

  // ================================================================
  // SEND OTP
  // ================================================================

  Future<void> _sendOtp() async {
    FocusScope.of(context).unfocus();

    final String email = _emailController.text.trim().toLowerCase();

    // --------------------------------------------------------------
    // Validate email manually before sending OTP
    // --------------------------------------------------------------

    if (email.isEmpty) {
      _showErrorMessage('Please enter your email address.');
      return;
    }

    final RegExp emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(email)) {
      _showErrorMessage('Please enter a valid email address.');
      return;
    }

    if (_isSendingOtp || _isVerifyingOtp) {
      return;
    }

    if (_resendSeconds > 0) {
      _showErrorMessage(
        'Please wait $_resendSeconds seconds before requesting another OTP.',
      );
      return;
    }

    setState(() {
      _isSendingOtp = true;
    });

    try {
      final Uri url = Uri.parse('$baseUrl/email/send-email-otp.php');

      final Map<String, dynamic> requestBody = {'email': email};

      debugPrint('Send OTP API URL: $url');
      debugPrint('Send OTP Request: ${jsonEncode(requestBody)}');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Send OTP API Status: ${response.statusCode}');
      debugPrint('Send OTP API Response: ${response.body}');

      Map<String, dynamic> responseData;

      try {
        responseData = jsonDecode(response.body);
      } catch (_) {
        throw Exception('Invalid response received from server.');
      }

      if (response.statusCode != 200) {
        throw Exception(responseData['message'] ?? 'Unable to send OTP.');
      }

      if (responseData['success'] != true) {
        throw Exception(responseData['message'] ?? 'Unable to send OTP.');
      }

      if (!mounted) return;

      final int retryAfter =
          int.tryParse('${responseData['retry_after'] ?? 60}') ?? 60;

      setState(() {
        _otpSent = true;
        _emailVerified = false;
        _resendSeconds = retryAfter;
        _otpController.clear();
      });

      _startResendTimer();

      _showSuccessMessage(responseData['message'] ?? 'OTP sent successfully.');
    } on TimeoutException {
      if (!mounted) return;

      _showErrorMessage(
        'Request timed out. Please check your internet connection and try again.',
      );
    } catch (e) {
      debugPrint('Send OTP Error: $e');

      if (!mounted) return;

      _showErrorMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _isSendingOtp = false;
        });
      }
    }
  }

  // ================================================================
  // RESEND TIMER
  // ================================================================

  void _startResendTimer() {
    _resendTimer?.cancel();

    if (_resendSeconds <= 0) {
      return;
    }

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_resendSeconds <= 1) {
        timer.cancel();

        setState(() {
          _resendSeconds = 0;
        });
      } else {
        setState(() {
          _resendSeconds--;
        });
      }
    });
  }

  // ================================================================
  // VERIFY OTP
  // ================================================================

  Future<void> _verifyOtp() async {
    FocusScope.of(context).unfocus();

    final String email = _emailController.text.trim().toLowerCase();

    final String otp = _otpController.text.trim();

    if (email.isEmpty) {
      _showErrorMessage('Please enter your email address.');
      return;
    }

    if (otp.isEmpty) {
      _showErrorMessage('Please enter the OTP.');
      return;
    }

    if (!RegExp(r'^[0-9]{6}$').hasMatch(otp)) {
      _showErrorMessage('Please enter a valid 6-digit OTP.');
      return;
    }

    if (_isVerifyingOtp) {
      return;
    }

    setState(() {
      _isVerifyingOtp = true;
    });

    try {
      final Uri url = Uri.parse('$baseUrl/email/verify-email-otp.php');

      final Map<String, dynamic> requestBody = {'email': email, 'otp': otp};

      debugPrint('Verify OTP API URL: $url');

      debugPrint(
        'Verify OTP Request: '
        '${jsonEncode({'email': email, 'otp': '******'})}',
      );

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Verify OTP API Status: ${response.statusCode}');
      debugPrint('Verify OTP API Response: ${response.body}');

      Map<String, dynamic> responseData;

      try {
        responseData = jsonDecode(response.body);
      } catch (_) {
        throw Exception('Invalid response received from server.');
      }

      if (response.statusCode != 200) {
        throw Exception(responseData['message'] ?? 'OTP verification failed.');
      }

      if (responseData['success'] != true) {
        throw Exception(responseData['message'] ?? 'OTP verification failed.');
      }

      if (!mounted) return;

      setState(() {
        _emailVerified = true;
        _otpSent = true;
        _resendSeconds = 0;
      });

      _resendTimer?.cancel();

      _showSuccessMessage(
        responseData['message'] ?? 'Email verified successfully.',
      );
    } on TimeoutException {
      if (!mounted) return;

      _showErrorMessage(
        'Request timed out. Please check your internet connection and try again.',
      );
    } catch (e) {
      debugPrint('Verify OTP Error: $e');

      if (!mounted) return;

      _showErrorMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _isVerifyingOtp = false;
        });
      }
    }
  }

  // ================================================================
  // REGISTER
  // ================================================================

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    // --------------------------------------------------------------
    // Email must be verified
    // --------------------------------------------------------------

    if (!_emailVerified) {
      _showErrorMessage(
        'Please verify your email address before creating your account.',
      );
      return;
    }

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
      // REGISTER USER
      // ------------------------------------------------------------

      final Uri url = Uri.parse('$baseUrl/register-user.php');

      final Map<String, dynamic> requestBody = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim().toLowerCase(),
        'mobile': _mobileController.text.trim(),
        'password': _passwordController.text,
      };

      debugPrint('Register API URL: $url');

      debugPrint(
        'Register Request: '
        '${jsonEncode({'name': _nameController.text.trim(), 'email': _emailController.text.trim(), 'mobile': _mobileController.text.trim()})}',
      );

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 30));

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

      // ------------------------------------------------------------
      // GET REGISTERED USER DATA
      // ------------------------------------------------------------

      final Map<String, dynamic> userData = responseData['data'] is Map
          ? Map<String, dynamic>.from(responseData['data'])
          : {};

      final String userId = (userData['user_id'] ?? '').toString().trim();

      final String registeredName =
          (userData['name'] ?? _nameController.text.trim()).toString().trim();

      final String registeredEmail =
          (userData['email'] ?? _emailController.text.trim())
              .toString()
              .trim()
              .toLowerCase();

      debugPrint('Registered User ID: $userId');
      debugPrint('Registered Name: $registeredName');
      debugPrint('Registered Email: $registeredEmail');

      // ------------------------------------------------------------
      // SEND WELCOME EMAIL
      // ------------------------------------------------------------

      bool welcomeEmailSent = false;

      if (userId.isNotEmpty && registeredEmail.isNotEmpty) {
        welcomeEmailSent = await _sendWelcomeEmail(
          userId: userId,
          name: registeredName,
          email: registeredEmail,
        );
      } else {
        debugPrint(
          'Welcome email skipped because user_id or email is missing.',
        );
      }

      // ------------------------------------------------------------
      // SHOW FINAL SUCCESS MESSAGE
      // ------------------------------------------------------------

      if (!mounted) return;

      if (welcomeEmailSent) {
        _showSuccessMessage(
          'Account created successfully. Please check a welcome email!',
        );
      } else {
        // IMPORTANT:
        // Registration is still successful even if welcome email fails.
        _showSuccessMessage('Account created successfully.');
      }

      // ------------------------------------------------------------
      // NAVIGATE TO LOGIN
      // ------------------------------------------------------------

      await Future.delayed(const Duration(milliseconds: 1200));

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    } on TimeoutException {
      if (!mounted) return;

      _showErrorMessage(
        'Request timed out. Please check your internet connection and try again.',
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
  // SEND WELCOME EMAIL
  // ================================================================

  Future<bool> _sendWelcomeEmail({
    required String userId,
    required String name,
    required String email,
  }) async {
    if (_isSendingWelcomeEmail) {
      return false;
    }

    setState(() {
      _isSendingWelcomeEmail = true;
    });

    try {
      final Uri welcomeUrl = Uri.parse('$baseUrl/email/welcome-email.php');

      final Map<String, dynamic> requestBody = {
        'user_id': userId,
        'name': name,
        'email': email,
      };

      debugPrint('Welcome Email API URL: $welcomeUrl');

      debugPrint(
        'Welcome Email Request: '
        '${jsonEncode(requestBody)}',
      );

      final response = await http
          .post(
            welcomeUrl,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Welcome Email API Status: ${response.statusCode}');

      debugPrint('Welcome Email API Response: ${response.body}');

      Map<String, dynamic> responseData;

      try {
        responseData = jsonDecode(response.body);
      } catch (_) {
        debugPrint('Welcome Email API returned invalid JSON.');
        return false;
      }

      if (response.statusCode != 200) {
        debugPrint(
          'Welcome Email API failed: '
          '${responseData['message'] ?? 'Unknown error'}',
        );
        return false;
      }

      if (responseData['success'] != true) {
        debugPrint(
          'Welcome Email API failed: '
          '${responseData['message'] ?? 'Unknown error'}',
        );
        return false;
      }

      debugPrint('Welcome email sent successfully.');

      return true;
    } on TimeoutException {
      debugPrint('Welcome Email API timed out.');

      return false;
    } catch (e) {
      debugPrint('Welcome Email Error: $e');

      return false;
    } finally {
      if (mounted) {
        setState(() {
          _isSendingWelcomeEmail = false;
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
                      _buildTopBar(),

                      const SizedBox(height: 18),

                      _buildHeader(),

                      const SizedBox(height: 24),

                      _buildRegisterForm(),

                      const SizedBox(height: 20),

                      _buildLoginLink(),

                      const SizedBox(height: 10),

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
              'Quizzy',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF17213C),
              ),
            ),
          ],
        ),

        const Spacer(),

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

          _buildEmailField(),

          // ----------------------------------------------------------
          // OTP SECTION
          // ----------------------------------------------------------
          if (_otpSent && !_emailVerified) ...[
            const SizedBox(height: 10),
            _buildOtpSection(),
          ],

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
  // EMAIL FIELD
  // ================================================================

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      enabled: !_isSendingOtp && !_isVerifyingOtp && !_emailVerified,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Color(0xFF18223B),
      ),
      decoration: InputDecoration(
        hintText: 'Enter your email address',
        hintStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: Color(0xFF7A879D),
        ),
        prefixIcon: const Icon(
          Icons.email_outlined,
          size: 21,
          color: Color(0xFF65738B),
        ),
        suffixIcon: _buildEmailSuffix(),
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
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDDE5F3)),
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
      validator: (value) {
        final String email = value?.trim() ?? '';

        if (email.isEmpty) {
          return 'Please enter your email';
        }

        final RegExp emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

        if (!emailRegex.hasMatch(email)) {
          return 'Please enter a valid email address';
        }

        if (!_emailVerified) {
          return 'Please verify your email address';
        }

        return null;
      },
    );
  }

  // ================================================================
  // EMAIL SUFFIX
  // ================================================================

  Widget _buildEmailSuffix() {
    // --------------------------------------------------------------
    // VERIFIED
    // --------------------------------------------------------------

    if (_emailVerified) {
      return const Padding(
        padding: EdgeInsets.only(right: 12),
        child: Icon(
          Icons.check_circle_rounded,
          color: Color(0xFF159447),
          size: 24,
        ),
      );
    }

    // --------------------------------------------------------------
    // SENDING OTP
    // --------------------------------------------------------------

    if (_isSendingOtp) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFF2775E8),
          ),
        ),
      );
    }

    // --------------------------------------------------------------
    // RESEND TIMER
    // --------------------------------------------------------------

    if (_resendSeconds > 0) {
      return Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Center(
          widthFactor: 1,
          child: Text(
            '${_resendSeconds}s',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF7A879D),
            ),
          ),
        ),
      );
    }

    // --------------------------------------------------------------
    // SEND / RESEND OTP
    // --------------------------------------------------------------

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: TextButton(
        onPressed: _isVerifyingOtp ? null : _sendOtp,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          _otpSent ? 'Resend' : 'Verify',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2775E8),
          ),
        ),
      ),
    );
  }

  // ================================================================
  // OTP SECTION
  // ================================================================

  Widget _buildOtpSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F6FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD9E8FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ----------------------------------------------------------
          // OTP TITLE
          // ----------------------------------------------------------

          Row(
            children: [
              const Icon(
                Icons.mark_email_read_outlined,
                size: 18,
                color: Color(0xFF2775E8),
              ),

              const SizedBox(width: 7),

              const Expanded(
                child: Text(
                  'Enter Verification Code',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E2B47),
                  ),
                ),
              ),

              if (_resendSeconds > 0)
                Text(
                  'Resend in ${_resendSeconds}s',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF65738B),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 5),

          const Text(
            'A 6-digit OTP has been sent to your email.',
            style: TextStyle(fontSize: 11, color: Color(0xFF66738C)),
          ),

          const SizedBox(height: 10),

          // ----------------------------------------------------------
          // OTP INPUT + VERIFY
          // ----------------------------------------------------------
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textInputAction: TextInputAction.done,
                  enabled: !_isVerifyingOtp,
                  onFieldSubmitted: (_) {
                    _verifyOtp();
                  },
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3,
                    color: Color(0xFF18223B),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter OTP',
                    hintStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                      color: Color(0xFF7A879D),
                    ),
                    counterText: '',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 13,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(color: Color(0xFFDDE5F3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(color: Color(0xFFDDE5F3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(
                        color: Color(0xFF2775E8),
                        width: 1.3,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _isVerifyingOtp ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2775E8),
                    disabledBackgroundColor: const Color(0xFF9CB9E8),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: _isVerifyingOtp
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Verify',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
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
