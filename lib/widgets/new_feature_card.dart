import 'package:flutter/material.dart';

class NewFeatureCard extends StatelessWidget {
  final Map<String, dynamic> content;
  final VoidCallback onTap;

  const NewFeatureCard({super.key, required this.content, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),

      child: Container(
        width: 330,
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,

            colors: [Color(0xFF5B4BDB), Color(0xFF7B6CE0)],
          ),

          borderRadius: BorderRadius.circular(20),

          boxShadow: [
            BoxShadow(
              color: const Color(0xFF5B4BDB).withValues(alpha: 0.22),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // ---------------------------------------------------------
            // TOP ROW
            // ---------------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Container(
                  width: 48,
                  height: 48,

                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),

                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: Icon(content['icon'], color: Colors.white, size: 27),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),

                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),

                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: const Text(
                    'NEW',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const Spacer(),

            // ---------------------------------------------------------
            // TITLE
            // ---------------------------------------------------------
            Text(
              content['title'],

              maxLines: 1,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            // ---------------------------------------------------------
            // SUBTITLE
            // ---------------------------------------------------------
            Text(
              content['subtitle'],

              maxLines: 1,
              overflow: TextOverflow.ellipsis,

              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 12),

            // ---------------------------------------------------------
            // BOTTOM INFORMATION
            // ---------------------------------------------------------
            Row(
              children: [
                const Icon(
                  Icons.help_outline_rounded,
                  color: Colors.white70,
                  size: 16,
                ),

                const SizedBox(width: 5),

                Text(
                  content['questions'],
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),

                const SizedBox(width: 15),

                const Icon(
                  Icons.timer_outlined,
                  color: Colors.white70,
                  size: 16,
                ),

                const SizedBox(width: 5),

                Text(
                  content['duration'],
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),

                const Spacer(),

                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
