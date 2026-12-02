import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RestaurantNotificationsScreen extends StatelessWidget {
  final Color brandColor;

  const RestaurantNotificationsScreen({
    super.key,
    this.brandColor = const Color(0xFFFF5622),
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> notifications = [];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF0F172A),
            size: 18,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Restaurant Notifications',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0F172A),
          ),
        ),
        centerTitle: false,
      ),
      body: notifications.isEmpty
          ? Center(
              child: Text(
                'No restaurant notifications found',
                style: GoogleFonts.poppins(
                  color: const Color(0xFF64748B),
                ),
              ),
            )
          : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                return Container();
              },
            ),
    );
  }
}
