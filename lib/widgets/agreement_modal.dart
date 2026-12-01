import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AgreementModal extends StatefulWidget {
  const AgreementModal({super.key});

  @override
  State<AgreementModal> createState() {
    return _AgreementModalState();
  }
}

class _AgreementModalState extends State<AgreementModal> {
  final ScrollController _scrollController = ScrollController();
  bool _hasReachedBottom = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 20) {
        if (!_hasReachedBottom) {
          setState(() {
            _hasReachedBottom = true;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Colors.deepOrangeAccent;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'User Agreement & Privacy Policy',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection('1. Introduction', 
                    'Welcome to GoCrave. By using our app, you agree to these terms. Please read them carefully to understand your rights and obligations while using our food delivery platform.'),
                  _buildSection('2. Your Account', 
                    'You are responsible for maintaining the confidentiality of your account and password. You agree to accept responsibility for all activities that occur under your account. GoCrave reserves the right to refuse service or terminate accounts at its discretion.'),
                  _buildSection('3. Delivery Services', 
                    'We strive to provide estimated delivery times as accurately as possible. However, factors like traffic, weather, and restaurant preparation times may affect actual delivery. We are not liable for delays outside our reasonable control.'),
                  _buildSection('4. Payment & Refunds', 
                    'All transactions are processed securely. Refunds are handled on a case-by-case basis through our support team. Promotional codes must be used according to their specific terms and conditions.'),
                  _buildSection('5. Privacy Policy', 
                    'Your privacy is important to us. We collect data such as your location, order history, and contact information to provide and improve our services. We do not sell your personal data to third parties.'),
                  _buildSection('6. Liability', 
                    'GoCrave is a platform connecting users with restaurants and independent couriers. While we ensure high standards, the restaurants are responsible for food quality, and couriers are responsible for safe transit.'),
                  _buildSection('7. Governing Law', 
                    'These terms are governed by the laws of the Republic of the Philippines. Any disputes arising from these terms will be settled in the appropriate courts of competent jurisdiction.'),
                  const SizedBox(height: 20),
                  if (!_hasReachedBottom)
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.arrow_downward, size: 16, color: Colors.deepOrangeAccent),
                          const SizedBox(width: 8),
                          Text(
                            'Scroll to the bottom to agree',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.deepOrangeAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _hasReachedBottom
                    ? () {
                        Navigator.pop(context, true);
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  disabledBackgroundColor: Colors.grey[300],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Agree & Continue',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
