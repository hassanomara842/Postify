import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      pinned: true,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.workspace_premium, size: 16, color: Colors.amber.shade800),
                const SizedBox(width: 6),
                const Text(
                  'Agency Plan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF57F17),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          const CircleAvatar(
            backgroundColor: Color(0xFFE5E7EB),
            child: Icon(Icons.person_outline, color: Color(0xFF4B5563)),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }
}
