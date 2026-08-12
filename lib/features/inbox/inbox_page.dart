import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:travel_sync/core/theme/app_theme.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Inbox',
          style: GoogleFonts.quicksand(
            color: AppColors.primary,
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: const Center(
        child: Text('Inbox coming soon...'),
      ),
    );
  }
}
