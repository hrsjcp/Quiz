import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/api_constants.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({
    super.key,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // ============================================================
  // API
  // ============================================================

  static const String userInfoApiUrl =
      '${ApiConstants.baseUrl}/user-info.php';

  static const String updateProfileApiUrl =
      '${ApiConstants.baseUrl}/update-profile.php';

  // ============================================================
  // Controllers
  // ============================================================

  final TextEditingController _userIdController =
      TextEditingController();

  final TextEditingController _nameController =
      TextEditingController();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _mobileController =
      TextEditingController();

  // ============================================================
  // State
  // ============================================================

  bool _isLoading = true;
  bool _isSaving = false;

  String? _errorMessage;

  int? _selectedStandardId;

  // Static standards for now.
  // Later this can be loaded from standards.php.
  final List<Map<String, dynamic>> _standards = [
    {
      'id': 1,
      'name': 'Standard 1',
    },
    {
      'id': 2,
      'name': 'Standard 2',
    },
    {
      'id': 3,
      'name': 'Standard 3',
    },
    {
      'id': 4,
      'name': 'Standard 4',
    },
    {
      'id': 5,
      'name': 'Standard 5',
    },
    {
      'id': 6,
      'name': 'Standard 6',
    },
    {
      'id': 7,
      'name': 'Standard 7',
    },
    {
      'id': 8,
      'name': 'Standard 8',
    },
    {
      'id': 9,
      'name': 'Standard 9',
    },
    {
      'id': 10,
      'name': 'Standard 10',
    },
  ];

  // ============================================================
  // Focus Nodes
  // ============================================================

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _mobileFocus = FocusNode();

  // ============================================================
  // Lifecycle
  // ============================================================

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

    _nameFocus.dispose();
    _emailFocus.dispose();
    _mobileFocus.dispose();

    super.dispose();
  }

  // ============================================================
  // Get Logged-In User ID
  // ============================================================

  Future<String> _getLoggedInUserId() async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    final String userId =
        prefs.getString('user_code') ??
        prefs.getString('user_id') ??
        '';

    return userId.trim();
  }

  // ============================================================
  // Load User Profile
  // ============================================================

  Future<void> _loadUserProfile() async {
    try {
      final String userId = await _getLoggedInUserId();

      if (userId.isEmpty) {
        throw Exception(
          'User session not found. Please login again.',
        );
      }

      _userIdController.text = userId;

      final Uri url = Uri.parse(
        userInfoApiUrl,
      ).replace(
        queryParameters: {
          'user_id': userId,
        },
      );

      final http.Response response = await http
          .get(
            url,
            headers: const {
              'Accept': 'application/json',
            },
          )
          .timeout(
            const Duration(seconds: 15),
          );

      if (response.statusCode != 200) {
        throw Exception(
          'Unable to load profile information.',
        );
      }

      final dynamic decoded =
          jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception(
          'Invalid response received from server.',
        );
      }

      // ----------------------------------------------------------
      // Handle common response structures
      //
      // Supports:
      // {
      //   "success": true,
      //   "user": {...}
      // }
      //
      // and:
      //
      // {
      //   "user_id": "...",
      //   "name": "...",
      //   ...
      // }
      // ----------------------------------------------------------

      Map<String, dynamic> data = decoded;

      if (decoded['user'] is Map<String, dynamic>) {
        data = decoded['user'];
      }

      final String name =
          data['name']?.toString() ?? '';

      final String email =
          data['email']?.toString() ?? '';

      final String mobile =
          data['mobile']?.toString() ?? '';

      final dynamic standardValue =
          data['standard_id'];

      int? standardId;

      if (standardValue != null) {
        standardId =
            int.tryParse(standardValue.toString());
      }

      if (!mounted) return;

      setState(() {
        _nameController.text = name;
        _emailController.text = email;
        _mobileController.text = mobile;
        _selectedStandardId = standardId;
        _isLoading = false;
      });
    } on FormatException {
      if (!mounted) return;

      setState(() {
        _errorMessage =
            'Invalid response received from server.';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage =
            e.toString().replaceFirst(
              'Exception: ',
              '',
            );
        _isLoading = false;
      });
    }
  }

  // ============================================================
  // Save Profile
  // ============================================================

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _errorMessage = null;
    });

    // ----------------------------------------------------------
    // Validate Name
    // ----------------------------------------------------------

    final String name =
        _nameController.text.trim();

    if (name.isEmpty) {
      _showError(
        'Please enter your name.',
      );
      _nameFocus.requestFocus();
      return;
    }

    if (name.length < 2) {
      _showError(
        'Name must contain at least 2 characters.',
      );
      _nameFocus.requestFocus();
      return;
    }

    // ----------------------------------------------------------
    // Validate Email
    // ----------------------------------------------------------

    final String email =
        _emailController.text.trim();

    if (email.isEmpty) {
      _showError(
        'Please enter your email address.',
      );
      _emailFocus.requestFocus();
      return;
    }

    if (!_isValidEmail(email)) {
      _showError(
        'Please enter a valid email address.',
      );
      _emailFocus.requestFocus();
      return;
    }

    // ----------------------------------------------------------
    // Validate Mobile
    // ----------------------------------------------------------

    final String mobile =
        _mobileController.text.trim();

    if (mobile.isNotEmpty &&
        !_isValidMobile(mobile)) {
      _showError(
        'Please enter a valid 10-digit mobile number.',
      );
      _mobileFocus.requestFocus();
      return;
    }

    // ----------------------------------------------------------
    // User ID
    // ----------------------------------------------------------

    final String userId =
        _userIdController.text.trim();

    if (userId.isEmpty) {
      _showError(
        'User ID not found. Please login again.',
      );
      return;
    }

    // ----------------------------------------------------------
    // API Request
    // ----------------------------------------------------------

    setState(() {
      _isSaving = true;
    });

    try {
      final Uri url =
          Uri.parse(updateProfileApiUrl);

      final Map<String, dynamic> requestBody = {
        'user_id': userId,
        'name': name,
        'email': email,
        'mobile': mobile.isEmpty ? null : mobile,
        'standard_id': _selectedStandardId,
      };

      debugPrint(
        'Update Profile Request: '
        '${jsonEncode(requestBody)}',
      );

      final http.Response response = await http
          .put(
            url,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(
            const Duration(seconds: 15),
          );

      debugPrint(
        'Update Profile Status: '
        '${response.statusCode}',
      );

      debugPrint(
        'Update Profile Response: '
        '${response.body}',
      );

      Map<String, dynamic> data = {};

      try {
        final dynamic decoded =
            jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          data = decoded;
        }
      } catch (_) {
        // Invalid JSON.
      }

      if (!mounted) return;

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data['success'] == true) {
        await _showSuccessDialog(
          data['message']?.toString() ??
              'Profile updated successfully.',
        );
      } else {
        setState(() {
          _errorMessage =
              data['message']?.toString() ??
              'Unable to update profile.';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage =
            'Unable to update profile. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ============================================================
  // Validation Helpers
  // ============================================================

  bool _isValidEmail(String email) {
    return RegExp(
      r'^[\w\.-]+@[\w\.-]+\.\w+$',
    ).hasMatch(email);
  }

  bool _isValidMobile(String mobile) {
    return RegExp(
      r'^[0-9]{10}$',
    ).hasMatch(mobile);
  }

  // ============================================================
  // Error
  // ============================================================

  void _showError(String message) {
    if (!mounted) return;

    setState(() {
      _errorMessage = message;
    });
  }

  // ============================================================
  // Success Dialog
  // ============================================================

  Future<void> _showSuccessDialog(
    String message,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding:
              const EdgeInsets.fromLTRB(
            22,
            24,
            22,
            18,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color:
                      Colors.green.withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline_rounded,
                  color: Colors.green,
                  size: 36,
                ),
              ),

              const SizedBox(height: 13),

              const Text(
                'Profile Updated',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 7),

              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);

                    if (mounted) {
                      Navigator.pop(
                        context,
                        true,
                      );
                    }
                  },
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        Theme.of(context)
                            .primaryColor,
                    foregroundColor:
                        Colors.white,
                    elevation: 0,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // Build
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final Color primaryColor =
        Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor:
          const Color(0xFFF7F8FA),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,

        title: const Text(
          'Edit Profile',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: _isLoading
          ? const Center(
              child: SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                ),
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.fromLTRB(
                  15,
                  16,
                  15,
                  30,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    _buildProfileHeader(
                      primaryColor,
                    ),

                    const SizedBox(height: 15),

                    if (_errorMessage != null)
                      _buildErrorCard(),

                    if (_errorMessage != null)
                      const SizedBox(height: 12),

                    _buildProfileForm(
                      primaryColor,
                    ),

                    const SizedBox(height: 15),

                    _buildSaveButton(
                      primaryColor,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // ============================================================
  // Profile Header
  // ============================================================

  Widget _buildProfileHeader(
    Color primaryColor,
  ) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset:
                const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color:
                  primaryColor.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_outline_rounded,
              size: 32,
              color: primaryColor,
            ),
          ),

          const SizedBox(height: 9),

          const Text(
            'Edit Your Profile',
            style: TextStyle(
              fontSize: 18,
              fontWeight:
                  FontWeight.w600,
              color:
                  Color(0xFF202124),
            ),
          ),

          const SizedBox(height: 4),

          Text(
            'Update your personal information below.',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              color:
                  Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Profile Form
  // ============================================================

  Widget _buildProfileForm(
    Color primaryColor,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset:
                const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            icon: Icons.person_outline,
            title: 'Personal Information',
            primaryColor: primaryColor,
          ),

          const SizedBox(height: 14),

          // ------------------------------------------------------
          // User ID
          // ------------------------------------------------------

          _buildTextField(
            controller:
                _userIdController,
            label: 'User ID',
            hint: 'User ID',
            icon:
                Icons.badge_outlined,
            enabled: false,
          ),

          const SizedBox(height: 12),

          // ------------------------------------------------------
          // Name
          // ------------------------------------------------------

          _buildTextField(
            controller:
                _nameController,
            focusNode:
                _nameFocus,
            label: 'Name',
            hint: 'Enter your name',
            icon:
                Icons.person_outline,
            textInputAction:
                TextInputAction.next,
          ),

          const SizedBox(height: 12),

          // ------------------------------------------------------
          // Email
          // ------------------------------------------------------

          _buildTextField(
            controller:
                _emailController,
            focusNode:
                _emailFocus,
            label: 'Email',
            hint: 'Enter your email address',
            icon:
                Icons.email_outlined,
            keyboardType:
                TextInputType.emailAddress,
            textInputAction:
                TextInputAction.next,
          ),

          const SizedBox(height: 12),

          // ------------------------------------------------------
          // Mobile
          // ------------------------------------------------------

          _buildTextField(
            controller:
                _mobileController,
            focusNode:
                _mobileFocus,
            label: 'Mobile Number',
            hint:
                'Enter your mobile number',
            icon:
                Icons.phone_outlined,
            keyboardType:
                TextInputType.phone,
            maxLength: 10,
            textInputAction:
                TextInputAction.done,
          ),

          const SizedBox(height: 12),

          // ------------------------------------------------------
          // Standard
          // ------------------------------------------------------

          _buildStandardDropdown(
            primaryColor,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Standard Dropdown
  // ============================================================

  Widget _buildStandardDropdown(
    Color primaryColor,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          'Standard',
          style: TextStyle(
            fontSize: 11,
            fontWeight:
                FontWeight.w500,
            color:
                Colors.grey.shade700,
          ),
        ),

        const SizedBox(height: 5),

        DropdownButtonFormField<int>(
          value:
              _selectedStandardId,
          isExpanded: true,

          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color:
                Colors.grey.shade600,
          ),

          decoration:
              InputDecoration(
            prefixIcon: Icon(
              Icons.school_outlined,
              size: 20,
              color: primaryColor,
            ),

            filled: true,
            fillColor:
                const Color(0xFFF8F9FA),

            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),

            border:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(11),
              borderSide:
                  BorderSide(
                color:
                    Colors.grey.shade300,
              ),
            ),

            enabledBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(11),
              borderSide:
                  BorderSide(
                color:
                    Colors.grey.shade300,
              ),
            ),

            focusedBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(11),
              borderSide:
                  BorderSide(
                color: primaryColor,
                width: 1.3,
              ),
            ),
          ),

          hint: const Text(
            'Select Standard',
            style: TextStyle(
              fontSize: 12,
            ),
          ),

          items: _standards
              .map(
                (standard) =>
                    DropdownMenuItem<int>(
                  value:
                      standard['id'] as int,
                  child: Text(
                    standard['name']
                        .toString(),
                    style:
                        const TextStyle(
                      fontSize: 12,
                    ),
                  ),
                ),
              )
              .toList(),

          onChanged: (value) {
            setState(() {
              _selectedStandardId =
                  value;
            });
          },
        ),
      ],
    );
  }

  // ============================================================
  // Text Field
  // ============================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    FocusNode? focusNode,
    bool enabled = true,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    int? maxLength,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLength: maxLength,

      style: const TextStyle(
        fontSize: 12.5,
        color: Color(0xFF202124),
      ),

      decoration: InputDecoration(
        labelText: label,
        hintText: hint,

        labelStyle: TextStyle(
          fontSize: 11,
          color:
              Colors.grey.shade700,
        ),

        hintStyle: TextStyle(
          fontSize: 11.5,
          color:
              Colors.grey.shade400,
        ),

        prefixIcon: Icon(
          icon,
          size: 19,
          color:
              Theme.of(context)
                  .primaryColor,
        ),

        filled: true,

        fillColor: enabled
            ? const Color(0xFFF8F9FA)
            : Colors.grey.shade100,

        counterText: '',

        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),

        border:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(11),
          borderSide:
              BorderSide(
            color:
                Colors.grey.shade300,
          ),
        ),

        enabledBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(11),
          borderSide:
              BorderSide(
            color:
                Colors.grey.shade300,
          ),
        ),

        focusedBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(11),
          borderSide:
              BorderSide(
            color:
                Theme.of(context)
                    .primaryColor,
            width: 1.3,
          ),
        ),

        disabledBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(11),
          borderSide:
              BorderSide(
            color:
                Colors.grey.shade200,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // Section Title
  // ============================================================

  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
    required Color primaryColor,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: primaryColor,
        ),

        const SizedBox(width: 7),

        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight:
                FontWeight.w600,
            color:
                Color(0xFF202124),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // Error Card
  // ============================================================

  Widget _buildErrorCard() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color:
            Colors.red.withOpacity(0.06),
        borderRadius:
            BorderRadius.circular(11),
        border: Border.all(
          color:
              Colors.red.withOpacity(0.15),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.red,
            size: 19,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              _errorMessage ?? '',
              style: const TextStyle(
                fontSize: 11.5,
                color: Colors.red,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Save Button
  // ============================================================

  Widget _buildSaveButton(
    Color primaryColor,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed:
            _isSaving
                ? null
                : _saveProfile,

        style:
            ElevatedButton.styleFrom(
          backgroundColor:
              primaryColor,
          foregroundColor:
              Colors.white,
          disabledBackgroundColor:
              Colors.grey.shade300,
          elevation: 0,
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(11),
          ),
        ),

        child: _isSaving
            ? const SizedBox(
                width: 21,
                height: 21,
                child:
                    CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color:
                      Colors.white,
                ),
              )
            : const Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.save_outlined,
                    size: 19,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Save Changes',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}