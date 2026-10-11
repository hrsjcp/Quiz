import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/api_constants.dart';

class PremiumSubscriptionPage extends StatefulWidget {
  const PremiumSubscriptionPage({super.key});

  @override
  State<PremiumSubscriptionPage> createState() =>
      _PremiumSubscriptionPageState();
}

class _PremiumSubscriptionPageState extends State<PremiumSubscriptionPage> {
  static const secureStorage = FlutterSecureStorage();
  // ============================================================
  // COLORS
  // ============================================================

  static const Color amberColor = Color(0xFFFFB300);
  static const Color orangeColor = Color(0xFFFF8F00);
  static const Color deepOrangeColor = Color(0xFFFF5722);
  static const Color redColor = Color(0xFFE53935);

  static const Color lightYellow = Color(0xFFFFF3B0);
  static const Color veryLightYellow = Color(0xFFFFF8E1);

  // ============================================================
  // STATE
  // ============================================================

  bool _isPremium = false;

  bool _isLoading = true;

  bool _isUpdating = false;

  String? _userId;

  // ============================================================
  // LIFECYCLE
  // ============================================================

  @override
  void initState() {
    super.initState();

    _loadSubscriptionStatus();
  }

  // ============================================================
  // LOAD SUBSCRIPTION STATUS
  // ============================================================

  Future<void> _loadSubscriptionStatus() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      /*
      |--------------------------------------------------------------------------
      | Get User ID
      |--------------------------------------------------------------------------
      |
      | Your login flow stores both user_id and user_code.
      |
      | user_code is preferred because your actual database user_id
      | is something like:
      |
      |     USR0000001
      |
      |--------------------------------------------------------------------------
      */

      final String? userCode = prefs.getString('user_code');

      final String? userId = prefs.getString('user_id');

      final String? actualUserId =
          userCode != null && userCode.trim().isNotEmpty
          ? userCode.trim()
          : userId?.trim();

      final bool isPremium = prefs.getBool('is_premium') ?? false;

      debugPrint('Premium Subscription - user_code: $userCode');

      debugPrint('Premium Subscription - user_id: $userId');

      debugPrint('Premium Subscription - using user ID: $actualUserId');

      if (!mounted) return;

      setState(() {
        _userId = actualUserId;
        _isPremium = isPremium;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading subscription status: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  // ============================================================
  // UPDATE SUBSCRIPTION
  // ============================================================

  Future<void> _updateSubscription(bool activate) async {
    if (_userId == null || _userId!.isEmpty) {
      _showMessage(
        'User session not found. Please login again.',
        isError: true,
      );

      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      final Uri url = Uri.parse(
        '${ApiConstants.baseUrl}/update-premium-status.php',
      );

      debugPrint('Premium User ID: $_userId');

      debugPrint('Premium API URL: $url');

      debugPrint('Premium Status: ${activate ? 1 : 0}');

      final token = await secureStorage.read(key: 'access_token');

      if (token == null || token.isEmpty) {
        throw Exception('Please login to continue.');
      }

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'user_id': _userId, 'is_premium': activate ? 1 : 0}),
      );

      debugPrint(
        'Premium API Response: '
        '${response.statusCode} ${response.body}',
      );

      if (response.statusCode != 200) {
        throw Exception('Server returned ${response.statusCode}');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      final bool success = decoded['success'] == true;

      if (!success) {
        throw Exception(
          decoded['message']?.toString() ?? 'Failed to update subscription.',
        );
      }

      // ========================================================
      // SAVE PREMIUM STATUS LOCALLY
      // ========================================================

      final SharedPreferences prefs = await SharedPreferences.getInstance();

      await prefs.setBool('is_premium', activate);

      if (!mounted) return;

      setState(() {
        _isPremium = activate;
        _isUpdating = false;
      });

      _showMessage(
        activate
            ? 'Premium subscription activated successfully.'
            : 'Premium subscription cancelled successfully.',
      );
    } catch (e) {
      debugPrint('Error updating subscription: $e');

      if (!mounted) return;

      setState(() {
        _isUpdating = false;
      });

      _showMessage(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  // ============================================================
  // GO PREMIUM
  // ============================================================

  Future<void> _goPremium() async {
    await _updateSubscription(true);
  }

  // ============================================================
  // CANCEL SUBSCRIPTION
  // ============================================================

  Future<void> _cancelSubscription() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancel Subscription?'),

          content: const Text(
            'Are you sure you want to cancel your premium subscription?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text(
                'Keep Premium',
                style: TextStyle(color: orangeColor),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                'Cancel Subscription',
                style: TextStyle(color: redColor),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    await _updateSubscription(false);
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? redColor : orangeColor,
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF5),

      appBar: AppBar(
        backgroundColor: Colors.white,

        elevation: 0,

        surfaceTintColor: Colors.transparent,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF333333)),
        ),

        title: const Text(
          'Premium Subscription',
          style: TextStyle(
            color: Color(0xFF333333),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: orangeColor))
          : _buildContent(),
    );
  }

  // ============================================================
  // CONTENT
  // ============================================================

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
      child: Column(
        children: [
          // ======================================================
          // PREMIUM HERO
          // ======================================================
          _buildPremiumHero(),

          const SizedBox(height: 20),

          // ======================================================
          // STATUS
          // ======================================================
          _buildStatusCard(),

          const SizedBox(height: 18),

          // ======================================================
          // BENEFITS
          // ======================================================
          _buildBenefitsCard(),

          const SizedBox(height: 22),

          // ======================================================
          // ACTION
          // ======================================================
          if (_isPremium) _buildCancelButton() else _buildGoPremiumButton(),

          const SizedBox(height: 18),

          Text(
            'Payment functionality will be added later.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PREMIUM HERO
  // ============================================================

  Widget _buildPremiumHero() {
    return Container(
      height: 205,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),

        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [amberColor, orangeColor, deepOrangeColor, redColor],
        ),

        boxShadow: const [
          BoxShadow(
            color: Color(0x40FF6D00),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),

      child: Stack(
        children: [
          // ======================================================
          // BACKGROUND CIRCLES
          // ======================================================
          Positioned(
            right: -60,
            bottom: -80,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Positioned(
            right: 60,
            bottom: -55,
            child: Container(
              width: 135,
              height: 135,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.09),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Positioned(
            left: -60,
            top: -75,
            child: Container(
              width: 145,
              height: 145,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // ======================================================
          // STARS
          // ======================================================
          const Positioned(
            right: 150,
            top: 24,
            child: Icon(Icons.auto_awesome, color: Color(0xFFFFF3B0), size: 20),
          ),

          const Positioned(
            right: 100,
            top: 58,
            child: Icon(Icons.star_rounded, color: Color(0xFFFFF8D6), size: 13),
          ),

          const Positioned(
            right: 30,
            top: 68,
            child: Icon(Icons.auto_awesome, color: Color(0xFFFFE082), size: 15),
          ),

          const Positioned(
            right: 120,
            bottom: 42,
            child: Icon(Icons.star_rounded, color: Color(0xFFFFF3B0), size: 11),
          ),

          // ======================================================
          // PREMIUM TAG
          // ======================================================
          Positioned(
            top: 14,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: lightYellow,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.workspace_premium_rounded,
                    color: redColor,
                    size: 14,
                  ),

                  SizedBox(width: 4),

                  Text(
                    'PREMIUM',
                    style: TextStyle(
                      color: redColor,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.7,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ======================================================
          // PREMIUM CROWN
          // ======================================================
          Positioned(
            right: 13,
            bottom: 22,
            child: Transform.rotate(
              angle: -0.12,
              child: Container(
                width: 105,
                height: 105,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.10),
                    width: 1,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.workspace_premium_rounded,
                    size: 66,
                    color: lightYellow,
                  ),
                ),
              ),
            ),
          ),

          // ======================================================
          // TEXT
          // ======================================================
          Positioned(
            left: 20,
            top: 27,
            right: 130,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isPremium ? 'Premium Active' : 'Go Premium',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 4),

                const Text(
                  'Unlock More',
                  maxLines: 1,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Unlimited quizzes, premium tests\n'
                  'and an ad-free experience',
                  maxLines: 2,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 12),

                if (!_isPremium)
                  Material(
                    color: veryLightYellow,
                    borderRadius: BorderRadius.circular(11),
                    child: InkWell(
                      onTap: _isUpdating ? null : _goPremium,
                      borderRadius: BorderRadius.circular(11),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _isUpdating ? 'Activating...' : 'Subscribe Now',
                              style: const TextStyle(
                                color: redColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),

                            const SizedBox(width: 5),

                            if (!_isUpdating)
                              const Icon(
                                Icons.arrow_forward_rounded,
                                color: redColor,
                                size: 16,
                              )
                            else
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: redColor,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: lightYellow,
                          size: 15,
                        ),

                        SizedBox(width: 5),

                        Text(
                          'Subscription Active',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STATUS CARD
  // ============================================================

  Widget _buildStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _isPremium ? const Color(0xFFFFD180) : const Color(0xFFE8E8EE),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isPremium
                    ? const [Color(0xFFFFF3B0), Color(0xFFFFCC80)]
                    : const [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isPremium
                  ? Icons.check_circle_rounded
                  : Icons.workspace_premium_rounded,
              color: _isPremium ? const Color(0xFFE65100) : orangeColor,
              size: 27,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isPremium ? 'Premium Active' : 'Free Plan',
                  style: TextStyle(
                    color: _isPremium
                        ? const Color(0xFFE65100)
                        : const Color(0xFF333333),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  _isPremium
                      ? 'Your premium features are enabled.'
                      : 'You are currently using the free plan.',
                  style: const TextStyle(
                    color: Color(0xFF888888),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BENEFITS
  // ============================================================

  Widget _buildBenefitsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8E8EE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Premium Benefits',
            style: TextStyle(
              color: Color(0xFF222222),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 16),

          _buildBenefit(Icons.quiz_rounded, 'Access premium quizzes'),

          _buildBenefit(Icons.lock_open_rounded, 'Unlock premium content'),

          _buildBenefit(Icons.analytics_rounded, 'Detailed test analysis'),

          _buildBenefit(
            Icons.auto_awesome_rounded,
            'Medium & hard level quizzes',
          ),

          _buildBenefit(
            Icons.wysiwyg_outlined,
            'Unlock daily challenges',
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BENEFIT ITEM
  // ============================================================

  Widget _buildBenefit(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: orangeColor, size: 18),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF555555),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const Icon(Icons.check_rounded, color: Color(0xFFE65100), size: 18),
        ],
      ),
    );
  }

  // ============================================================
  // GO PREMIUM BUTTON
  // ============================================================

  Widget _buildGoPremiumButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: _isUpdating ? null : _goPremium,

        icon: _isUpdating
            ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.workspace_premium_rounded, size: 21),

        label: Text(_isUpdating ? 'Activating...' : 'Go Premium'),

        style: ElevatedButton.styleFrom(
          backgroundColor: orangeColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: orangeColor,
          disabledForegroundColor: Colors.white,
          elevation: 2,
          shadowColor: const Color(0x40FF6D00),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }

  // ============================================================
  // CANCEL BUTTON
  // ============================================================

  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        onPressed: _isUpdating ? null : _cancelSubscription,

        icon: _isUpdating
            ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: redColor,
                ),
              )
            : const Icon(Icons.cancel_outlined, size: 20),

        label: Text(_isUpdating ? 'Cancelling...' : 'Cancel Subscription'),

        style: OutlinedButton.styleFrom(
          foregroundColor: redColor,
          side: const BorderSide(color: redColor, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
