import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/api_constants.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  static const String userInfoApiUrl = '${ApiConstants.baseUrl}/user-info.php';
  static const String editUserProfileApiUrl =
      '${ApiConstants.baseUrl}/update-user-profile.php';

  // Email OTP APIs.
  static const String sendEmailOtpApiUrl =
      '${ApiConstants.baseUrl}/email/send-email-otp.php';

  static const String verifyEmailApiUrl =
      '${ApiConstants.baseUrl}/email/verify-email.php';

  final _userIdController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _otpController = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _mobileFocus = FocusNode();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isSendingOtp = false;
  bool _isVerifyingOtp = false;
  bool _emailVerified = false;
  bool _otpSent = false;
  String _originalEmail = '';
  String? _errorMessage;
  String? _infoMessage;
  int? _selectedStandardId = 1;

  final List<Map<String, dynamic>> _standards = List.generate(
    10,
    (index) => {'id': index + 1, 'name': 'Standard ${index + 1}'},
  );

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _otpController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _mobileFocus.dispose();
    super.dispose();
  }

  Future<String> _getLoggedInUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString('user_code') ?? prefs.getString('user_id') ?? '')
        .trim();
  }

  Future<Map<String, dynamic>> _postAction(Map<String, dynamic> body) async {
    final response = await http
        .post(
          Uri.parse(editUserProfileApiUrl),
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception('Invalid response received from server.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid response received from server.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw Exception(
        decoded['message']?.toString() ?? 'Request failed. Please try again.',
      );
    }
    return decoded;
  }

  Future<void> _loadUserProfile() async {
    try {
      final userId = await _getLoggedInUserId();
      if (userId.isEmpty) {
        throw Exception('User session not found. Please login again.');
      }
      _userIdController.text = userId;

      final url = Uri.parse(
        userInfoApiUrl,
      ).replace(queryParameters: {'user_id': userId});
      final response = await http
          .get(url, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Unable to load profile information.');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid response received from server.');
      }
      final Map<String, dynamic> data = decoded['user'] is Map<String, dynamic>
          ? decoded['user'] as Map<String, dynamic>
          : decoded;

      final email = data['email']?.toString() ?? '';
      final standard = int.tryParse(data['standard_id']?.toString() ?? '1');
      if (!mounted) return;
      setState(() {
        _nameController.text = data['name']?.toString() ?? '';
        _emailController.text = email;
        _originalEmail = email.trim().toLowerCase();
        _mobileController.text = data['mobile']?.toString() ?? '';
        _selectedStandardId = standard ?? 1;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  bool get _emailChanged =>
      _emailController.text.trim().toLowerCase() != _originalEmail;

  bool _isValidEmail(String email) =>
      RegExp(r'^[\w.\-+]+@[\w\-]+(\.[\w\-]+)+$').hasMatch(email);

  bool _isValidMobile(String mobile) => RegExp(r'^[0-9]{10}$').hasMatch(mobile);

  void _clearMessages() {
    _errorMessage = null;
    _infoMessage = null;
  }

  void _onEmailChanged(String value) {
    final changed = value.trim().toLowerCase() != _originalEmail;
    setState(() {
      _clearMessages();
      if (!changed) {
        _emailVerified = false;
        _otpSent = false;
        _otpController.clear();
      } else {
        _emailVerified = false;
        _otpSent = false;
        _otpController.clear();
      }
    });
  }

  Future<void> _sendEmailOtp() async {
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();
    if (!_isValidEmail(email)) {
      _showError('Please enter a valid email address first.');
      _emailFocus.requestFocus();
      return;
    }
    if (email.toLowerCase() == _originalEmail) {
      _showError('This is already your registered email address.');
      return;
    }

    setState(() {
      _isSendingOtp = true;
      _clearMessages();
    });
    try {
      final response = await http
          .post(
            Uri.parse(sendEmailOtpApiUrl),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            // send-email-otp.php expects only the email field.
            body: jsonEncode({'email': email}),
          )
          .timeout(const Duration(seconds: 20));

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        throw Exception(
          'Invalid response received from OTP sending server '
          '(HTTP ${response.statusCode}).',
        );
      }

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid response received from OTP sending server.');
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['success'] != true) {
        final retryAfter = decoded['retry_after'];
        final message =
            decoded['message']?.toString() ??
            'Unable to send verification code. Please try again.';
        if (retryAfter != null) {
          throw Exception('$message Try again in $retryAfter seconds.');
        }
        throw Exception(message);
      }

      final Map<String, dynamic> result = decoded;
      if (!mounted) return;
      setState(() {
        _otpSent = true;
        _emailVerified = false;
        _infoMessage =
            result['message']?.toString() ??
            'Verification code sent to your new email address.';
      });
      if (mounted) _showOtpDialog();
    } catch (e) {
      _showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSendingOtp = false);
    }
  }

  Future<void> _showOtpDialog() async {
    _otpController.clear();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Verify New Email', style: TextStyle(fontSize: 17)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the verification code sent to ${_emailController.text.trim()}.',
              style: const TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: '6-digit code',
                counterText: '',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _isVerifyingOtp
                ? null
                : () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _isVerifyingOtp
                ? null
                : () async {
                    final otp = _otpController.text.trim();
                    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
                      _showError('Enter the 6-digit verification code.');
                      return;
                    }
                    setState(() => _isVerifyingOtp = true);
                    try {
                      // verify-email.php expects email and otp, and returns
                      // success/message at the top level.
                      final response = await http
                          .post(
                            Uri.parse(verifyEmailApiUrl),
                            headers: const {
                              'Content-Type': 'application/json',
                              'Accept': 'application/json',
                            },
                            body: jsonEncode({
                              'email': _emailController.text.trim(),
                              'otp': otp,
                            }),
                          )
                          .timeout(const Duration(seconds: 20));

                      dynamic decoded;
                      try {
                        decoded = jsonDecode(response.body);
                      } catch (_) {
                        throw Exception(
                          'Invalid response received from email verification server '
                          '(HTTP ${response.statusCode}).',
                        );
                      }

                      if (decoded is! Map<String, dynamic>) {
                        throw Exception(
                          'Invalid response received from email verification server.',
                        );
                      }

                      if (response.statusCode < 200 ||
                          response.statusCode >= 300 ||
                          decoded['success'] != true) {
                        throw Exception(
                          decoded['message']?.toString() ??
                              'Unable to verify email. Please try again.',
                        );
                      }

                      final Map<String, dynamic> result = decoded;
                      if (!mounted) return;
                      setState(() {
                        _emailVerified = true;
                        _otpSent = false;
                        _errorMessage = null;
                        _infoMessage =
                            result['message']?.toString() ??
                            'Email verified successfully.';
                      });
                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                    } catch (e) {
                      if (mounted) {
                        _showError(
                          e.toString().replaceFirst('Exception: ', ''),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _isVerifyingOtp = false);
                    }
                  },
            child: _isVerifyingOtp
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Verify'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    setState(_clearMessages);

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final mobile = _mobileController.text.trim();
    final userId = _userIdController.text.trim();

    if (name.length < 2) {
      _showError('Name must contain at least 2 characters.');
      _nameFocus.requestFocus();
      return;
    }
    if (!_isValidEmail(email)) {
      _showError('Please enter a valid email address.');
      _emailFocus.requestFocus();
      return;
    }
    if (mobile.isNotEmpty && !_isValidMobile(mobile)) {
      _showError('Please enter a valid 10-digit mobile number.');
      _mobileFocus.requestFocus();
      return;
    }
    if (userId.isEmpty) {
      _showError('User ID not found. Please login again.');
      return;
    }
    if (_selectedStandardId == null) {
      _showError('Please select a standard.');
      return;
    }
    if (_emailChanged && !_emailVerified) {
      _showError('Please verify your new email address before saving.');
      _emailFocus.requestFocus();
      return;
    }

    setState(() => _isSaving = true);
    try {
      final result = await _postAction({
        'action': 'update_profile',
        'user_id': userId,
        'name': name,
        'email': email,
        'mobile': mobile.isEmpty ? null : mobile,
        'standard_id': _selectedStandardId ?? 1,
      });
      if (!mounted) return;
      await _showSuccessDialog(
        result['message']?.toString() ?? 'Profile updated successfully.',
      );
    } catch (e) {
      _showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() {
      _errorMessage = message;
      _infoMessage = null;
    });
  }

  Future<void> _showSuccessDialog(String message) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              color: Colors.green,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'Profile Updated',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  if (mounted) Navigator.pop(context, true);
                },
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text('Edit Profile', style: TextStyle(fontSize: 17)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(15, 16, 15, 30),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: _cardDecoration(),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 31,
                            backgroundColor: primary.withValues(alpha: .10),
                            child: Icon(
                              Icons.person_outline,
                              size: 32,
                              color: primary,
                            ),
                          ),
                          const SizedBox(height: 9),
                          const Text(
                            'Edit Your Profile',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Update your personal information below.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_errorMessage != null)
                      _messageCard(_errorMessage!, true),
                    if (_infoMessage != null)
                      _messageCard(_infoMessage!, false),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: _cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Personal Information',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _textField(
                            _userIdController,
                            'User ID',
                            'User ID',
                            Icons.badge_outlined,
                            enabled: false,
                          ),
                          const SizedBox(height: 12),
                          _textField(
                            _nameController,
                            'Name',
                            'Enter your name',
                            Icons.person_outline,
                            focusNode: _nameFocus,
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 12),
                          _textField(
                            _emailController,
                            'Email',
                            'Enter your email address',
                            Icons.email_outlined,
                            focusNode: _emailFocus,
                            keyboardType: TextInputType.emailAddress,
                            onChanged: _onEmailChanged,
                          ),
                          if (_emailChanged) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  _emailVerified
                                      ? Icons.verified
                                      : Icons.info_outline,
                                  color: _emailVerified
                                      ? Colors.green
                                      : Colors.orange,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _emailVerified
                                        ? 'New email verified'
                                        : 'Verify this new email before saving',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: _emailVerified
                                          ? Colors.green
                                          : Colors.orange.shade800,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: (_isSendingOtp || _emailVerified)
                                      ? null
                                      : _sendEmailOtp,
                                  child: _isSendingOtp
                                      ? const SizedBox(
                                          width: 15,
                                          height: 15,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(
                                          _otpSent
                                              ? 'Resend code'
                                              : 'Verify email',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          _textField(
                            _mobileController,
                            'Mobile Number',
                            'Enter your mobile number',
                            Icons.phone_outlined,
                            focusNode: _mobileFocus,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Standard',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          DropdownButtonFormField<int>(
                            initialValue: _selectedStandardId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              prefixIcon: Icon(
                                Icons.school_outlined,
                                color: primary,
                                size: 20,
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF8F9FA),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 11,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            items: _standards
                                .map(
                                  (s) => DropdownMenuItem<int>(
                                    value: s['id'] as int,
                                    child: Text(
                                      s['name'].toString(),
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _selectedStandardId = value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _saveProfile,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 17,
                                height: 17,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined, size: 18),
                        label: Text(
                          _isSaving ? 'Saving...' : 'Save Changes',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: .025),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );

  Widget _textField(
    TextEditingController controller,
    String label,
    String hint,
    IconData icon, {
    FocusNode? focusNode,
    bool enabled = true,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    int? maxLength,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLength: maxLength,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 12.5, color: Color(0xFF202124)),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
        hintStyle: TextStyle(fontSize: 11.5, color: Colors.grey.shade400),
        prefixIcon: Icon(icon, size: 19, color: Theme.of(context).primaryColor),
        filled: true,
        fillColor: enabled ? const Color(0xFFF8F9FA) : Colors.grey.shade100,
        counterText: '',
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(
            color: Theme.of(context).primaryColor,
            width: 1.3,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
      ),
    );
  }

  Widget _messageCard(String message, bool isError) {
    final color = isError ? Colors.red : Colors.green;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: color.withValues(alpha: .18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 11.5, color: color, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
