import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../pages/home_page.dart';

class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key});

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  // ================================================================
  // Navigate to Home Page
  // ================================================================

  void _goToHome() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          return const HomePage();
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,

      body: Stack(
        children: [
          // ==========================================================
          // BACKGROUND
          // ==========================================================
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, Color(0xFFF8FCFF)],
                ),
              ),
            ),
          ),

          // ==========================================================
          // BOTTOM WAVES
          // ==========================================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,

            child: SizedBox(
              height: 145,
              child: CustomPaint(painter: BottomWavePainter()),
            ),
          ),

          // ==========================================================
          // MAIN CONTENT
          // ==========================================================
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 30),
                // ====================================================
                // ILLUSTRATION
                // ====================================================
                SizedBox(
                  height: size.height * 0.405,

                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15),

                    child: QuizIllustration(),
                  ),
                ),

                // ====================================================
                // TITLE
                // ====================================================
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15),

                  child: GradientTitle(),
                ),

                const SizedBox(height: 6),

                // ====================================================
                // SUBTITLE
                // ====================================================
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),

                  child: Text(
                    'Smart Quizzes for a Brighter Future',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      // Reduced from 18.5
                      fontSize: 14.5,

                      height: 1.3,

                      color: Color(0xFF40516F),

                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ====================================================
                // FEATURES
                // ====================================================
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),

                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                    children: [
                      FeatureItem(
                        icon: Icons.article_rounded,
                        label: 'Practice\nTests',
                        iconColor: Color(0xFF147AFF),
                        backgroundColor: Color(0xFFEAF5FF),
                      ),

                      FeatureItem(
                        icon: Icons.bar_chart_rounded,
                        label: 'Track\nProgress',
                        iconColor: Color(0xFFE91E63),
                        backgroundColor: Color(0xFFFFEAF2),
                      ),

                      FeatureItem(
                        icon: Icons.emoji_events_rounded,
                        label: 'Compete\n& Improve',
                        iconColor: Color(0xFF159447),
                        backgroundColor: Color(0xFFE9FBEF),
                      ),

                      FeatureItem(
                        icon: Icons.school_rounded,
                        label: 'Learn\nAnywhere',
                        iconColor: Color(0xFF6C2BD9),
                        backgroundColor: Color(0xFFF1EAFF),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // ====================================================
                // GET STARTED BUTTON
                // ====================================================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 26),

                  child: SizedBox(
                    width: double.infinity,

                    // Slightly reduced from 60
                    height: 54,

                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,

                          colors: [Color(0xFF3265F5), Color(0xFF087EF5)],
                        ),

                        borderRadius: BorderRadius.circular(17),

                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x332967FF),
                            blurRadius: 18,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),

                      child: ElevatedButton(
                        onPressed: _goToHome,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,

                          foregroundColor: Colors.white,

                          shadowColor: Colors.transparent,

                          elevation: 0,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),

                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,

                          children: [
                            Text(
                              'Get Started',

                              style: TextStyle(
                                // Reduced from 20
                                fontSize: 15,

                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            SizedBox(width: 10),

                            Icon(
                              Icons.arrow_forward_rounded,

                              // Reduced from 27
                              size: 21,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // ====================================================
                // CONTINUE TEXT
                // ====================================================
                const Text(
                  'Continue to explore',

                  style: TextStyle(
                    // Reduced from 15
                    fontSize: 11.5,

                    color: Color(0xFF586B94),

                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 11),

                // ====================================================
                // PAGE INDICATORS
                // ====================================================
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    PageDot(active: true),

                    SizedBox(width: 8),

                    PageDot(),

                    SizedBox(width: 8),

                    PageDot(),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================================
// GRADIENT TITLE
// ==================================================================

class GradientTitle extends StatelessWidget {
  const GradientTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) {
        return const LinearGradient(
          colors: [Color(0xFF0757D8), Color(0xFF5532E8), Color(0xFFE71973)],
        ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height));
      },

      child: const Text(
        'Learn • Practice • Grow',

        textAlign: TextAlign.center,

        style: TextStyle(
          // Reduced from 33
          fontSize: 25,

          height: 1.1,

          fontWeight: FontWeight.w800,

          color: Colors.white,

          letterSpacing: -0.4,
        ),
      ),
    );
  }
}

// ==================================================================
// FEATURE ITEM
// ==================================================================

class FeatureItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color backgroundColor;

  const FeatureItem({
    super.key,
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,

      child: Column(
        children: [
          Container(
            width: 61,
            height: 61,

            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),

            child: Icon(
              icon,
              color: iconColor,

              // Reduced from 32
              size: 28,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            label,

            textAlign: TextAlign.center,

            style: const TextStyle(
              // Reduced from 12.8
              fontSize: 11,

              height: 1.2,

              fontWeight: FontWeight.w600,

              color: Color(0xFF1C3157),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================================
// PAGE DOT
// ==================================================================

class PageDot extends StatelessWidget {
  final bool active;

  const PageDot({super.key, this.active = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),

      width: active ? 20 : 9,

      height: 8,

      decoration: BoxDecoration(
        color: active ? const Color(0xFF2367F5) : const Color(0xFFD4DDE9),

        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}

// ==================================================================
// CODE-BASED QUIZ ILLUSTRATION
// ==================================================================

class QuizIllustration extends StatelessWidget {
  const QuizIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const QuizIllustrationPainter(),
      child: const SizedBox.expand(),
    );
  }
}

// ==================================================================
// QUIZ ILLUSTRATION PAINTER
// ==================================================================

class QuizIllustrationPainter extends CustomPainter {
  const QuizIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // ==============================================================
    // BACKGROUND CIRCLE
    // ==============================================================

    final Paint backgroundPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFE4F4FF), Color(0xFFF5FAFF)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawCircle(
      Offset(w * 0.50, h * 0.48),
      math.min(w, h) * 0.405,
      backgroundPaint,
    );

    // ==============================================================
    // CLOUDS
    // ==============================================================

    _drawCloud(canvas, Offset(w * 0.88, h * 0.28), 0.70);

    _drawCloud(canvas, Offset(w * 0.08, h * 0.58), 0.50);

    // ==============================================================
    // DECORATIVE DOTS
    // ==============================================================

    _drawCircle(canvas, Offset(w * 0.42, h * 0.16), 6, const Color(0xFF73B8FF));

    _drawCircle(canvas, Offset(w * 0.67, h * 0.15), 6, const Color(0xFF8BC8FF));

    _drawCircle(canvas, Offset(w * 0.94, h * 0.50), 5, const Color(0xFF4C9EFF));

    // ==============================================================
    // LIGHT BULB
    // ==============================================================

    _drawLightBulb(canvas, Offset(w * 0.26, h * 0.17), math.min(w, h) * 0.064);

    // ==============================================================
    // CHECK CARD
    // ==============================================================

    _drawRoundedCard(
      canvas,

      Rect.fromCenter(
        center: Offset(w * 0.76, h * 0.26),
        width: w * 0.14,
        height: h * 0.14,
      ),

      const Color(0xFF35C978),

      18,

      rotation: -0.04,
    );

    _drawCheckMark(canvas, Offset(w * 0.76, h * 0.26), w * 0.044);

    // ==============================================================
    // A+ CARD
    // ==============================================================

    _drawRoundedCard(
      canvas,

      Rect.fromCenter(
        center: Offset(w * 0.83, h * 0.48),
        width: w * 0.15,
        height: h * 0.14,
      ),

      const Color(0xFFF24470),

      17,

      rotation: 0.18,
    );

    _drawText(
      canvas,
      'A+',
      Offset(w * 0.83, h * 0.48),
      26,
      Colors.white,
      FontWeight.w800,
    );

    // ==============================================================
    // QUESTION CARD
    // ==============================================================

    _drawRoundedCard(
      canvas,

      Rect.fromCenter(
        center: Offset(w * 0.17, h * 0.50),
        width: w * 0.14,
        height: h * 0.14,
      ),

      const Color(0xFFFFB525),

      17,

      rotation: -0.16,
    );

    _drawText(
      canvas,
      '?',
      Offset(w * 0.17, h * 0.50),
      36,
      Colors.white,
      FontWeight.w800,
    );

    // ==============================================================
    // OPEN BOOK
    // ==============================================================

    _drawOpenBook(canvas, Offset(w * 0.50, h * 0.70), w * 0.68, h * 0.28);

    // ==============================================================
    // GRADUATION CAP
    // ==============================================================

    _drawGraduationCap(canvas, Offset(w * 0.50, h * 0.37), w * 0.55, h * 0.22);

    // ==============================================================
    // STARS
    // ==============================================================

    _drawStar(canvas, Offset(w * 0.38, h * 0.40), 10, const Color(0xFF2388FF));

    _drawStar(canvas, Offset(w * 0.70, h * 0.42), 8, const Color(0xFF4C9EFF));

    _drawStar(canvas, Offset(w * 0.78, h * 0.59), 6, const Color(0xFFFFC329));
  }

  // =================================================================
  // CLOUD
  // =================================================================

  void _drawCloud(Canvas canvas, Offset center, double scale) {
    final Paint paint = Paint()..color = const Color(0xFFEAF6FF);

    final Path path = Path();

    path.moveTo(center.dx - 42 * scale, center.dy + 12 * scale);

    path.cubicTo(
      center.dx - 48 * scale,
      center.dy - 5 * scale,
      center.dx - 32 * scale,
      center.dy - 20 * scale,
      center.dx - 15 * scale,
      center.dy - 17 * scale,
    );

    path.cubicTo(
      center.dx - 5 * scale,
      center.dy - 36 * scale,
      center.dx + 24 * scale,
      center.dy - 37 * scale,
      center.dx + 31 * scale,
      center.dy - 12 * scale,
    );

    path.cubicTo(
      center.dx + 50 * scale,
      center.dy - 16 * scale,
      center.dx + 58 * scale,
      center.dy + 5 * scale,
      center.dx + 45 * scale,
      center.dy + 15 * scale,
    );

    path.lineTo(center.dx - 42 * scale, center.dy + 15 * scale);

    path.close();

    canvas.drawPath(path, paint);
  }

  // =================================================================
  // LIGHT BULB
  // =================================================================

  void _drawLightBulb(Canvas canvas, Offset center, double radius) {
    final Paint bulbPaint = Paint()..color = const Color(0xFFFFBD25);

    canvas.drawCircle(center, radius, bulbPaint);

    final Paint basePaint = Paint()..color = const Color(0xFF193D7A);

    final Rect baseRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + radius * 0.80),
      width: radius * 0.90,
      height: radius * 0.42,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(baseRect, const Radius.circular(5)),
      basePaint,
    );

    final Paint filamentPaint = Paint()
      ..color = const Color(0xFF2053A0)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final Path filament = Path();

    filament.moveTo(center.dx - radius * 0.25, center.dy - radius * 0.10);

    filament.quadraticBezierTo(
      center.dx,
      center.dy + radius * 0.20,
      center.dx + radius * 0.25,
      center.dy - radius * 0.10,
    );

    canvas.drawPath(filament, filamentPaint);

    // Rays

    final Paint rayPaint = Paint()
      ..color = const Color(0xFFFFB51B)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 6; i++) {
      final double angle = (math.pi * 2 / 6) * i;

      final Offset start = Offset(
        center.dx + math.cos(angle) * radius * 1.45,
        center.dy + math.sin(angle) * radius * 1.45,
      );

      final Offset end = Offset(
        center.dx + math.cos(angle) * radius * 1.75,
        center.dy + math.sin(angle) * radius * 1.75,
      );

      canvas.drawLine(start, end, rayPaint);
    }
  }

  // =================================================================
  // GRADUATION CAP
  // =================================================================

  void _drawGraduationCap(
    Canvas canvas,
    Offset center,
    double width,
    double height,
  ) {
    final Paint capPaint = Paint()..color = const Color(0xFF173B78);

    final Path top = Path();

    top.moveTo(center.dx - width * 0.50, center.dy);

    top.lineTo(center.dx, center.dy - height * 0.45);

    top.lineTo(center.dx + width * 0.50, center.dy);

    top.lineTo(center.dx, center.dy + height * 0.45);

    top.close();

    canvas.drawPath(top, capPaint);

    // Front

    final Path front = Path();

    front.moveTo(center.dx - width * 0.28, center.dy + height * 0.10);

    front.lineTo(center.dx + width * 0.28, center.dy + height * 0.10);

    front.lineTo(center.dx + width * 0.24, center.dy + height * 0.55);

    front.cubicTo(
      center.dx + width * 0.15,
      center.dy + height * 0.75,
      center.dx - width * 0.15,
      center.dy + height * 0.75,
      center.dx - width * 0.24,
      center.dy + height * 0.55,
    );

    front.close();

    canvas.drawPath(front, Paint()..color = const Color(0xFF0F2F68));

    // Tassel

    final Paint tasselPaint = Paint()
      ..color = const Color(0xFFFFB41E)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    final Offset tasselStart = Offset(
      center.dx + width * 0.36,
      center.dy - height * 0.08,
    );

    final Offset tasselEnd = Offset(
      center.dx + width * 0.39,
      center.dy + height * 0.68,
    );

    canvas.drawLine(tasselStart, tasselEnd, tasselPaint);

    canvas.drawCircle(tasselEnd, 8, Paint()..color = const Color(0xFFFFB41E));

    canvas.drawLine(
      tasselEnd,
      Offset(tasselEnd.dx - 7, tasselEnd.dy + 28),
      tasselPaint,
    );

    canvas.drawLine(
      tasselEnd,
      Offset(tasselEnd.dx, tasselEnd.dy + 30),
      tasselPaint,
    );

    canvas.drawLine(
      tasselEnd,
      Offset(tasselEnd.dx + 7, tasselEnd.dy + 28),
      tasselPaint,
    );
  }

  // =================================================================
  // OPEN BOOK
  // =================================================================

  void _drawOpenBook(
    Canvas canvas,
    Offset center,
    double width,
    double height,
  ) {
    final Paint bluePaint = Paint()..color = const Color(0xFF0C57C9);

    final Paint pagePaint = Paint()
      ..shader =
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFE9F2FF)],
          ).createShader(
            Rect.fromCenter(center: center, width: width, height: height),
          );

    // Outer book

    final Path outerBook = Path();

    outerBook.moveTo(center.dx - width * 0.50, center.dy - height * 0.30);

    outerBook.lineTo(center.dx - width * 0.10, center.dy + height * 0.48);

    outerBook.lineTo(center.dx, center.dy + height * 0.58);

    outerBook.lineTo(center.dx + width * 0.10, center.dy + height * 0.48);

    outerBook.lineTo(center.dx + width * 0.50, center.dy - height * 0.30);

    outerBook.lineTo(center.dx + width * 0.40, center.dy + height * 0.40);

    outerBook.lineTo(center.dx, center.dy + height * 0.50);

    outerBook.lineTo(center.dx - width * 0.40, center.dy + height * 0.40);

    outerBook.close();

    canvas.drawPath(outerBook, bluePaint);

    // Left page

    final Path leftPage = Path();

    leftPage.moveTo(center.dx - width * 0.46, center.dy - height * 0.26);

    leftPage.quadraticBezierTo(
      center.dx - width * 0.20,
      center.dy - height * 0.33,
      center.dx,
      center.dy - height * 0.02,
    );

    leftPage.lineTo(center.dx, center.dy + height * 0.46);

    leftPage.quadraticBezierTo(
      center.dx - width * 0.18,
      center.dy + height * 0.25,
      center.dx - width * 0.38,
      center.dy + height * 0.30,
    );

    leftPage.close();

    canvas.drawPath(leftPage, pagePaint);

    // Right page

    final Path rightPage = Path();

    rightPage.moveTo(center.dx + width * 0.46, center.dy - height * 0.26);

    rightPage.quadraticBezierTo(
      center.dx + width * 0.20,
      center.dy - height * 0.33,
      center.dx,
      center.dy - height * 0.02,
    );

    rightPage.lineTo(center.dx, center.dy + height * 0.46);

    rightPage.quadraticBezierTo(
      center.dx + width * 0.18,
      center.dy + height * 0.25,
      center.dx + width * 0.38,
      center.dy + height * 0.30,
    );

    rightPage.close();

    canvas.drawPath(rightPage, pagePaint);

    // Text lines

    final Paint linePaint = Paint()
      ..color = const Color(0xFFB9D0F5)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 4; i++) {
      final double y = center.dy - height * 0.10 + i * height * 0.105;

      canvas.drawLine(
        Offset(center.dx - width * 0.34, y),
        Offset(center.dx - width * 0.08, y + 8),
        linePaint,
      );

      canvas.drawLine(
        Offset(center.dx + width * 0.08, y + 8),
        Offset(center.dx + width * 0.34, y),
        linePaint,
      );
    }

    // Spine

    canvas.drawLine(
      Offset(center.dx, center.dy - height * 0.02),
      Offset(center.dx, center.dy + height * 0.46),
      Paint()
        ..color = const Color(0xFF2D70D7)
        ..strokeWidth = 4,
    );
  }

  // =================================================================
  // ROUNDED CARD
  // =================================================================

  void _drawRoundedCard(
    Canvas canvas,
    Rect rect,
    Color color,
    double radius, {
    double rotation = 0,
  }) {
    canvas.save();

    canvas.translate(rect.center.dx, rect.center.dy);

    canvas.rotate(rotation);

    final Paint paint = Paint()..color = color;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: rect.width,
          height: rect.height,
        ),
        Radius.circular(radius),
      ),
      paint,
    );

    canvas.restore();
  }

  // =================================================================
  // CHECK MARK
  // =================================================================

  void _drawCheckMark(Canvas canvas, Offset center, double size) {
    final Paint paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final Path path = Path();

    path.moveTo(center.dx - size, center.dy);

    path.lineTo(center.dx - size * 0.25, center.dy + size * 0.75);

    path.lineTo(center.dx + size * 1.10, center.dy - size * 0.80);

    canvas.drawPath(path, paint);
  }

  // =================================================================
  // STAR
  // =================================================================

  void _drawStar(Canvas canvas, Offset center, double size, Color color) {
    final Paint paint = Paint()..color = color;

    final Path path = Path();

    path.moveTo(center.dx, center.dy - size);

    path.lineTo(center.dx + size * 0.25, center.dy - size * 0.25);

    path.lineTo(center.dx + size, center.dy);

    path.lineTo(center.dx + size * 0.25, center.dy + size * 0.25);

    path.lineTo(center.dx, center.dy + size);

    path.lineTo(center.dx - size * 0.25, center.dy + size * 0.25);

    path.lineTo(center.dx - size, center.dy);

    path.lineTo(center.dx - size * 0.25, center.dy - size * 0.25);

    path.close();

    canvas.drawPath(path, paint);
  }

  // =================================================================
  // CIRCLE
  // =================================================================

  void _drawCircle(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  // =================================================================
  // TEXT
  // =================================================================

  void _drawText(
    Canvas canvas,
    String text,
    Offset center,
    double fontSize,
    Color color,
    FontWeight fontWeight,
  ) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,

        style: TextStyle(
          fontSize: fontSize,
          color: color,
          fontWeight: fontWeight,
        ),
      ),

      textDirection: TextDirection.ltr,
    );

    painter.layout();

    painter.paint(
      canvas,

      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// ==================================================================
// BOTTOM WAVE
// ==================================================================

class BottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // ==============================================================
    // FIRST WAVE
    // ==============================================================

    final Path firstWave = Path();

    firstWave.moveTo(0, size.height * 0.35);

    firstWave.cubicTo(
      size.width * 0.20,
      size.height * 0.02,
      size.width * 0.37,
      size.height * 0.25,
      size.width * 0.53,
      size.height * 0.42,
    );

    firstWave.cubicTo(
      size.width * 0.69,
      size.height * 0.58,
      size.width * 0.83,
      size.height * 0.16,
      size.width,
      size.height * 0.30,
    );

    firstWave.lineTo(size.width, size.height);

    firstWave.lineTo(0, size.height);

    firstWave.close();

    canvas.drawPath(firstWave, Paint()..color = const Color(0xFFE7F5FF));

    // ==============================================================
    // SECOND WAVE
    // ==============================================================

    final Path secondWave = Path();

    secondWave.moveTo(0, size.height * 0.62);

    secondWave.cubicTo(
      size.width * 0.24,
      size.height * 0.42,
      size.width * 0.43,
      size.height * 0.82,
      size.width * 0.65,
      size.height * 0.62,
    );

    secondWave.cubicTo(
      size.width * 0.80,
      size.height * 0.48,
      size.width * 0.90,
      size.height * 0.65,
      size.width,
      size.height * 0.55,
    );

    secondWave.lineTo(size.width, size.height);

    secondWave.lineTo(0, size.height);

    secondWave.close();

    canvas.drawPath(secondWave, Paint()..color = const Color(0xFFD7EDFF));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
