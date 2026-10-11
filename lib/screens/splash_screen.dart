import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_constants.dart';
import 'info_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _contentController;
  late AnimationController _backgroundController;

  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<double> _contentFade;
  late Animation<Offset> _contentSlide;
  late Animation<double> _backgroundScale;

  @override
  void initState() {
    super.initState();

    // ---------------------------------------------------------------
    // Logo animation
    // ---------------------------------------------------------------

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _logoScale = CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    );

    _logoRotation = Tween<double>(begin: -0.08, end: 0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );

    // ---------------------------------------------------------------
    // Content animation
    // ---------------------------------------------------------------

    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _contentFade = CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeIn,
    );

    _contentSlide =
        Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _contentController,
            curve: Curves.easeOutCubic,
          ),
        );

    // ---------------------------------------------------------------
    // Background animation
    // ---------------------------------------------------------------

    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _backgroundScale = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _backgroundController, curve: Curves.easeInOut),
    );

    // Start animations
    _logoController.forward();

    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) {
        _contentController.forward();
      }
    });

    _backgroundController.repeat(reverse: true);

    // Check the saved login session and refresh tokens before continuing.
    _openInfoScreen();
  }

  static const String _updateAccessTokenUrl =
      '${ApiConstants.baseUrl}/update-access-token.php';

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<void> _openInfoScreen() async {
    // Keep the splash visible for a minimum duration while session check runs.
    final startedAt = DateTime.now();

    await _refreshSavedSession();

    final elapsed = DateTime.now().difference(startedAt);
    const minimumSplashDuration = Duration(milliseconds: 2600);

    if (elapsed < minimumSplashDuration) {
      await Future.delayed(minimumSplashDuration - elapsed);
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          return const InfoScreen();
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  Future<void> _refreshSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('is_logged_in') ?? false;

      // Guest users do not need token refresh.
      if (!isLoggedIn) return;

      final userId = (prefs.getString('user_code') ?? '').trim();
      final refreshToken =
          (await _secureStorage.read(key: _refreshTokenKey) ?? '').trim();

      // An incomplete session cannot be refreshed.
      if (userId.isEmpty || refreshToken.isEmpty) {
        await _clearSavedSession(prefs);
        return;
      }

      final response = await http
          .post(
            Uri.parse(_updateAccessTokenUrl),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'user_id': userId,
              'refresh_token': refreshToken,
            }),
          )
          .timeout(const Duration(seconds: 15));

      Map<String, dynamic> responseData;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Unexpected response format.');
        }
        responseData = decoded;
      } on FormatException {
        // Keep saved credentials on server/network response format errors.
        debugPrint('Token refresh returned invalid JSON.');
        return;
      }
debugPrint('Token refresh response: ${response.body}');
      if (response.statusCode == 200 && responseData['success'] == true) {
        final tokenData = responseData['token'];

        if (tokenData is! Map<String, dynamic>) {
          debugPrint('Token refresh response is missing token details.');
          return;
        }

        final accessToken = (tokenData['access_token'] ?? '').toString().trim();
        final newRefreshToken = (tokenData['refresh_token'] ?? '')
            .toString()
            .trim();

        // Do not overwrite valid stored tokens with empty values.
        if (accessToken.isEmpty || newRefreshToken.isEmpty) {
          debugPrint('Token refresh response contains an empty token.');
          return;
        }

        // Store both tokens securely. The refresh token rotates on success.
        await _secureStorage.write(key: _accessTokenKey, value: accessToken);
        await _secureStorage.write(
          key: _refreshTokenKey,
          value: newRefreshToken,
        );

        // Save useful expiry metadata, if returned by the API.
        final accessExpiresIn = tokenData['expires_in'];
        if (accessExpiresIn is num) {
          await prefs.setInt(
            'access_token_expires_in',
            accessExpiresIn.toInt(),
          );
        }

        final refreshExpiresIn = tokenData['refresh_expires_in'];
        if (refreshExpiresIn is num) {
          await prefs.setInt(
            'refresh_token_expires_in',
            refreshExpiresIn.toInt(),
          );
        }

        debugPrint('Saved login session tokens refreshed successfully.');
        return;
      }

      // Invalid/expired/revoked refresh token or inactive account:
      // clear session and let the app continue as logged out.
      if (response.statusCode == 401 || response.statusCode == 403) {
        await _clearSavedSession(prefs);
        debugPrint('Saved session expired or is no longer valid.');
        return;
      }

      // For server errors, keep the stored tokens so a temporary outage
      // does not unnecessarily log the user out.
      debugPrint(
        'Token refresh failed: HTTP ${response.statusCode}. '
        '${responseData['message'] ?? ''}',
      );
    } on Exception catch (e) {
      // Network errors/timeouts should not automatically log out the user.
      debugPrint('Could not refresh saved session: $e');
    }
  }

  Future<void> _clearSavedSession(SharedPreferences prefs) async {
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);

    await prefs.setBool('is_logged_in', false);
    await prefs.remove('logged_in_user');
    await prefs.remove('login_response');
    await prefs.remove('user_id');
    await prefs.remove('user_code');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('user_mobile');
    await prefs.remove('standard_id');
    await prefs.remove('is_premium');
    await prefs.remove('profile_image');
    await prefs.remove('access_token_expires_in');
    await prefs.remove('refresh_token_expires_in');
  }

  @override
  void dispose() {
    _logoController.dispose();
    _contentController.dispose();
    _backgroundController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF0D4ED8),

      body: Stack(
        children: [
          // ==========================================================
          // ANIMATED BACKGROUND
          // ==========================================================
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _backgroundScale,
              builder: (context, child) {
                return Transform.scale(
                  scale: _backgroundScale.value,

                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,

                        colors: [
                          Color(0xFF1769FF),
                          Color(0xFF2855D9),
                          Color(0xFF5630D8),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ==========================================================
          // DECORATIVE CIRCLES
          // ==========================================================
          Positioned(
            top: -90,
            right: -80,
            child: _GlowCircle(
              size: 240,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),

          Positioned(
            bottom: -100,
            left: -80,
            child: _GlowCircle(
              size: 260,
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),

          Positioned(
            top: size.height * 0.30,
            right: -50,
            child: _GlowCircle(
              size: 130,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),

          // ==========================================================
          // DECORATIVE DOTS
          // ==========================================================
          const Positioned(top: 120, left: 45, child: _DecorativeDot(size: 8)),

          const Positioned(top: 175, right: 60, child: _DecorativeDot(size: 6)),

          const Positioned(
            bottom: 190,
            right: 45,
            child: _DecorativeDot(size: 9),
          ),

          const Positioned(
            bottom: 130,
            left: 55,
            child: _DecorativeDot(size: 6),
          ),

          // ==========================================================
          // MAIN CONTENT
          // ==========================================================
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  // ==================================================
                  // LOGO
                  // ==================================================
                  AnimatedBuilder(
                    animation: _logoController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _logoRotation.value,

                        child: Transform.scale(
                          scale: _logoScale.value,
                          child: child,
                        ),
                      );
                    },

                    child: const SplashLogo(),
                  ),

                  const SizedBox(height: 25),

                  // ==================================================
                  // APP NAME + TAGLINE
                  // ==================================================
                  SlideTransition(
                    position: _contentSlide,

                    child: FadeTransition(
                      opacity: _contentFade,

                      child: Column(
                        children: [
                          const Text(
                            'Quiz App',

                            style: TextStyle(
                              color: Colors.white,

                              // Reduced from 38
                              fontSize: 28,

                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),

                          const SizedBox(height: 7),

                          Text(
                            'Learn • Practice • Grow',

                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),

                              // Reduced from 17
                              fontSize: 14,

                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.3,
                            ),
                          ),

                          const SizedBox(height: 42),

                          // ==========================================
                          // LOADING
                          // ==========================================
                          SizedBox(
                            width: 30,
                            height: 30,

                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,

                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white.withValues(alpha: 0.95),
                              ),
                            ),
                          ),

                          const SizedBox(height: 13),

                          Text(
                            'Preparing your learning experience...',

                            textAlign: TextAlign.center,

                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),

                              // Reduced from 13.5
                              fontSize: 11.5,

                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ==========================================================
          // VERSION
          // ==========================================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 28,

            child: Text(
              'Version 1.0.0',

              textAlign: TextAlign.center,

              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),

                // Reduced from 12
                fontSize: 10,

                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================================================================
// SPLASH LOGO
// ===================================================================

class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 125,
      height: 125,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(38),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 35,
            offset: const Offset(0, 16),
          ),
        ],
      ),

      child: Stack(
        alignment: Alignment.center,

        children: [
          // =========================================================
          // GRADIENT CIRCLE
          // =========================================================
          Container(
            width: 94,
            height: 94,

            decoration: const BoxDecoration(
              shape: BoxShape.circle,

              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,

                colors: [Color(0xFF2869FF), Color(0xFF6634E8)],
              ),
            ),
          ),

          // =========================================================
          // BOOK
          // =========================================================
          Positioned(
            bottom: 31,

            child: CustomPaint(
              size: const Size(70, 42),
              painter: _MiniBookPainter(),
            ),
          ),

          // =========================================================
          // GRADUATION CAP
          // =========================================================
          Positioned(
            top: 28,

            child: CustomPaint(
              size: const Size(70, 42),
              painter: _MiniCapPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================================================================
// MINI BOOK PAINTER
// ===================================================================

class _MiniBookPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint bluePaint = Paint()..color = const Color(0xFF1554C8);

    final Paint pagePaint = Paint()..color = Colors.white;

    final Path left = Path();

    left.moveTo(size.width * 0.05, size.height * 0.15);

    left.quadraticBezierTo(
      size.width * 0.27,
      size.height * 0.02,
      size.width * 0.50,
      size.height * 0.23,
    );

    left.lineTo(size.width * 0.50, size.height * 0.95);

    left.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.70,
      size.width * 0.05,
      size.height * 0.78,
    );

    left.close();

    canvas.drawPath(left, pagePaint);

    final Path right = Path();

    right.moveTo(size.width * 0.95, size.height * 0.15);

    right.quadraticBezierTo(
      size.width * 0.73,
      size.height * 0.02,
      size.width * 0.50,
      size.height * 0.23,
    );

    right.lineTo(size.width * 0.50, size.height * 0.95);

    right.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.70,
      size.width * 0.95,
      size.height * 0.78,
    );

    right.close();

    canvas.drawPath(right, pagePaint);

    final Paint linePaint = Paint()
      ..color = const Color(0xFF8FB4F1)
      ..strokeWidth = 2;

    for (int i = 0; i < 3; i++) {
      final double y = size.height * (0.37 + i * 0.15);

      canvas.drawLine(
        Offset(size.width * 0.15, y),
        Offset(size.width * 0.40, y + 2),
        linePaint,
      );

      canvas.drawLine(
        Offset(size.width * 0.60, y + 2),
        Offset(size.width * 0.85, y),
        linePaint,
      );
    }

    canvas.drawLine(
      Offset(size.width * 0.50, size.height * 0.22),
      Offset(size.width * 0.50, size.height * 0.95),
      Paint()
        ..color = bluePaint.color
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// ===================================================================
// MINI GRADUATION CAP
// ===================================================================

class _MiniCapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint capPaint = Paint()..color = const Color(0xFF163B7A);

    final Path cap = Path();

    cap.moveTo(size.width * 0.02, size.height * 0.40);

    cap.lineTo(size.width * 0.50, size.height * 0.02);

    cap.lineTo(size.width * 0.98, size.height * 0.40);

    cap.lineTo(size.width * 0.50, size.height * 0.76);

    cap.close();

    canvas.drawPath(cap, capPaint);

    final Path base = Path();

    base.moveTo(size.width * 0.25, size.height * 0.50);

    base.lineTo(size.width * 0.75, size.height * 0.50);

    base.lineTo(size.width * 0.70, size.height * 0.87);

    base.quadraticBezierTo(
      size.width * 0.50,
      size.height,
      size.width * 0.30,
      size.height * 0.87,
    );

    base.close();

    canvas.drawPath(base, Paint()..color = const Color(0xFF0E2D68));

    // Tassel

    final Paint tasselPaint = Paint()
      ..color = const Color(0xFFFFB51B)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.76, size.height * 0.42),
      Offset(size.width * 0.82, size.height * 0.92),
      tasselPaint,
    );

    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.92),
      4,
      Paint()..color = const Color(0xFFFFB51B),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// ===================================================================
// GLOW CIRCLE
// ===================================================================

class _GlowCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,

      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

// ===================================================================
// DECORATIVE DOT
// ===================================================================

class _DecorativeDot extends StatelessWidget {
  final double size;

  const _DecorativeDot({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,

      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.45),
      ),
    );
  }
}
