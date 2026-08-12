import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:travel_sync/core/theme/app_theme.dart';

class TSTripCard extends StatelessWidget {
  final Map<String, dynamic> trip;
  final VoidCallback? onTap;
  final VoidCallback? onJoinTap;
  final bool isAlreadyMember;

  const TSTripCard({
    super.key,
    required this.trip,
    this.onTap,
    this.onJoinTap,
    this.isAlreadyMember = false,
  });

  @override
  Widget build(BuildContext context) {
    final String destination = trip['destination'] ?? 'Unknown';
    final String imageUrl = trip['imageUrl'] ?? '';
    final String imageAsset = trip['imageAsset'] ?? '';
    final String creatorName = trip['creatorName'] ?? 'Unknown';
    final String category = trip['category'] ?? '';
    final String caption = trip['caption'] ?? '';
    final String date =
        trip['date'] ?? trip['departureDate'] ?? '';
    final int buddiesRequired = (trip['buddiesRequired'] as int?) ?? 0;
    final int buddiesJoined = (trip['buddiesJoined'] as int?) ?? 0;
    final String memberCount = trip['memberCount'] as String? ?? '';
    final String tripId = trip['id'] ?? '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.cardHover,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image section
              Stack(
                children: [
                  Hero(
                    tag: 'trip_image_$tripId',
                    child: SizedBox(
                      height: 200,
                      width: double.infinity,
                      child: _buildImage(imageUrl, imageAsset),
                    ),
                  ),
                  // Gradient overlay
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 80,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.5),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Date badge top-left
                  if (date.isNotEmpty)
                    Positioned(
                      top: AppSpacing.sm,
                      left: AppSpacing.sm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          date,
                          style: GoogleFonts.quicksand(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  // Member count badge top-right
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.people_alt_rounded,
                              size: 12, color: Colors.white),
                          const SizedBox(width: 3),
                          Text(
                            memberCount.isNotEmpty
                                ? memberCount
                                : buddiesJoined > 0
                                    ? '$buddiesJoined/$buddiesRequired'
                                    : '$buddiesRequired',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Category chip bottom-right on image
                  if (category.isNotEmpty)
                    Positioned(
                      bottom: AppSpacing.sm,
                      right: AppSpacing.sm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.textPrimary.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          category,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              // Content section
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            destination,
                            style: GoogleFonts.quicksand(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(Icons.person_outline_rounded,
                            size: 13, color: AppColors.textTertiary),
                        const SizedBox(width: 3),
                        Text(
                          creatorName,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    if (caption.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        caption,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    // Join / View button
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: isAlreadyMember
                          ? OutlinedButton.icon(
                              onPressed: onJoinTap,
                              icon: const Icon(Icons.luggage_rounded,
                                  size: 16),
                              label: Text(
                                'View Trip',
                                style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(
                                    color: AppColors.primary, width: 1.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.full),
                                ),
                              ),
                            )
                          : DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: AppColors.primaryGradient,
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.full),
                                boxShadow: AppShadows.button,
                              ),
                              child: ElevatedButton.icon(
                                onPressed: onJoinTap,
                                icon: const Icon(Icons.add_rounded,
                                    size: 16, color: Colors.white),
                                label: Text(
                                  'Join Trip',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppRadius.full),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(String url, String assetPath) {
    if (url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallbackImage(assetPath),
      );
    }
    if (assetPath.isNotEmpty) {
      return Image.asset(assetPath, fit: BoxFit.cover);
    }
    return Container(
      color: AppColors.primarySurface,
      child: const Center(
        child: Icon(Icons.flight_takeoff_rounded,
            size: 48, color: AppColors.primaryLight),
      ),
    );
  }

  Widget _fallbackImage(String assetPath) {
    if (assetPath.isNotEmpty) {
      return Image.asset(assetPath, fit: BoxFit.cover);
    }
    return Container(
      color: AppColors.primarySurface,
      child: const Center(
        child: Icon(Icons.flight_takeoff_rounded,
            size: 48, color: AppColors.primaryLight),
      ),
    );
  }
}
