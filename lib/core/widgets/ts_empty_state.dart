import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:travel_sync/core/theme/app_theme.dart';

class TSEmptyState extends StatelessWidget {
  final String message;
  final String? subMessage;
  final IconData? icon;
  final String? assetPath;
  final Widget? action;

  const TSEmptyState({
    super.key,
    required this.message,
    this.subMessage,
    this.icon,
    this.assetPath,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (assetPath != null)
              Image.asset(
                assetPath!,
                width: 120,
                height: 120,
                errorBuilder: (_, __, ___) => _defaultIcon(),
              )
            else
              _defaultIcon(),
            const SizedBox(height: AppSpacing.lg),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            if (subMessage != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                subMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }

  Widget _defaultIcon() {
    return Container(
      width: 90,
      height: 90,
      decoration: const BoxDecoration(
        color: AppColors.primarySurface,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.inbox_rounded,
        size: 44,
        color: AppColors.primary,
      ),
    );
  }
}
