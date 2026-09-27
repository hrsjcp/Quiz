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
        height: 170, // <-- Add fixed height

        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(20),

          border: Border.all(
            color: Colors.grey.withValues(alpha: 0.10),
            width: 1,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 3,
              spreadRadius: 0,
              offset: const Offset(0, 1),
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
                    color: const Color(0xFFE8E5FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    content['icon'],
                    color: const Color(0xFF5B4BDB),
                    size: 27,
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8E5FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'NEW',
                    style: TextStyle(
                      color: Color(0xFF5B4BDB),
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
                color: Color(0xFF222222),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 3),

            // ---------------------------------------------------------
            // SUBTITLE
            // ---------------------------------------------------------
            Text(
              content['subtitle'],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),

            const SizedBox(height: 10),

            // ---------------------------------------------------------
            // BOTTOM INFORMATION
            // ---------------------------------------------------------
            Row(
              children: [
                const Icon(
                  Icons.help_outline_rounded,
                  color: Colors.grey,
                  size: 16,
                ),

                const SizedBox(width: 5),

                Text(
                    content['questions'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF555555),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                const SizedBox(width: 12),

                const Icon(Icons.timer_outlined, color: Colors.grey, size: 16),

                const SizedBox(width: 5),

                Text(
                    content['duration'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF555555),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                const Spacer(),

                SizedBox(
                  width: 32,
                  height: 32,
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF5B4BDB),
                    size: 18,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
