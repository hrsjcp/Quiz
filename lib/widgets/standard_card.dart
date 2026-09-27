import 'package:flutter/material.dart';

class StandardCard extends StatelessWidget {
  final Map<String, dynamic> standard;
  final VoidCallback onTap;

  const StandardCard({super.key, required this.standard, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),

      child: Container(
        width: 100,

        decoration: BoxDecoration(
          color: standard['color'],

          borderRadius: BorderRadius.circular(18),

          border: Border.all(color: Colors.white, width: 2),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Container(
              width: 52,
              height: 52,

              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),

              alignment: Alignment.center,

              child: Icon(
                standard['icon'],
                size: 24,
                color: const Color(0xFF4B3DB8),
              ),
            ),

            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),

              child: Text(
                '${standard['name']}',

                maxLines: 2,
                overflow: TextOverflow.ellipsis,

                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
