import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:travel_sync/core/theme/app_theme.dart';
import 'package:travel_sync/core/widgets/ts_avatar.dart';

class FollowingListPage extends StatefulWidget {
  const FollowingListPage({super.key});

  @override
  State<FollowingListPage> createState() => _FollowingListPageState();
}

class _FollowingListPageState extends State<FollowingListPage> {
  // Static sample data — Firestore integration can be added later
  final List<Map<String, String>> _following = [
    {
      'username': 'adventure_arjun',
      'displayName': 'Arjun Mehta',
      'avatarUrl': '',
    },
    {
      'username': 'world.traveller99',
      'displayName': 'Sneha Joshi',
      'avatarUrl': '',
    },
    {
      'username': 'trekking.tales',
      'displayName': 'Vikram Singh',
      'avatarUrl': '',
    },
    {
      'username': 'beach_bum_sam',
      'displayName': 'Sameer Khan',
      'avatarUrl': '',
    },
    {
      'username': 'mountains_mia',
      'displayName': 'Mia Fernandez',
      'avatarUrl': '',
    },
  ];

  // Tracks whether user has unfollowed
  final Set<String> _unfollowed = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.background;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;

    // Only show users not unfollowed
    final visibleFollowing = _following
        .where((u) => !_unfollowed.contains(u['username']))
        .toList();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          color: isDark ? Colors.white : AppColors.textPrimary,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Following',
          style: GoogleFonts.quicksand(
            color: AppColors.primary,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: isDark
                ? Colors.white.withOpacity(0.08)
                : AppColors.divider,
          ),
        ),
      ),
      body: visibleFollowing.isEmpty
          ? _buildEmptyState(isDark)
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              itemCount: visibleFollowing.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: AppSpacing.lg + 48 + AppSpacing.md,
                color: isDark
                    ? Colors.white.withOpacity(0.06)
                    : AppColors.divider,
              ),
              itemBuilder: (context, index) {
                final user = visibleFollowing[index];
                final username = user['username'] ?? '';
                final displayName = user['displayName'] ?? username;
                final avatarUrl = user['avatarUrl'] ?? '';

                return _buildFollowingTile(
                  username: username,
                  displayName: displayName,
                  avatarUrl: avatarUrl,
                  isDark: isDark,
                  onUnfollow: () => _showUnfollowDialog(username, displayName),
                );
              },
            ),
    );
  }

  Widget _buildFollowingTile({
    required String username,
    required String displayName,
    required String avatarUrl,
    required bool isDark,
    required VoidCallback onUnfollow,
  }) {
    final textPrimary = isDark ? Colors.white : AppColors.textPrimary;
    final textSecondary =
        isDark ? Colors.white60 : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          // Avatar
          TSAvatar(
            imageUrl: avatarUrl.isNotEmpty ? avatarUrl : null,
            name: displayName.isNotEmpty ? displayName : 'User',
            radius: 24,
          ),
          const SizedBox(width: AppSpacing.md),
          // Name + username
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: GoogleFonts.inter(
                    color: textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '@$username',
                  style: GoogleFonts.inter(
                    color: textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          // Unfollow button
          GestureDetector(
            onTap: onUnfollow,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.xs + 2),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isDark
                      ? Colors.white24
                      : AppColors.border,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                'Unfollow',
                style: GoogleFonts.inter(
                  color: isDark ? Colors.white70 : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showUnfollowDialog(String username, String displayName) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(
          'Unfollow $displayName?',
          style: GoogleFonts.quicksand(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'You will stop seeing their trips in your feed.',
          style: GoogleFonts.inter(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _unfollowed.add(username));
            },
            child: Text(
              'Unfollow',
              style: GoogleFonts.inter(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_search_rounded,
            size: 72,
            color: isDark ? Colors.white24 : AppColors.textTertiary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            "You're not following anyone yet",
            style: GoogleFonts.quicksand(
              color: isDark ? Colors.white54 : AppColors.textSecondary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Discover travellers to follow!',
            style: GoogleFonts.inter(
              color: isDark ? Colors.white38 : AppColors.textTertiary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
