import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RestaurantMessagesTab extends StatelessWidget {
  final Color brandColor;

  const RestaurantMessagesTab({
    super.key,
    required this.brandColor,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> chatThreads = [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer & Rider Chats',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 12),
        chatThreads.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    'No active messages found',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: chatThreads.length,
                itemBuilder: (context, index) {
                  return Container();
                },
              ),
      ],
    );
  }
}
