import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:travel_sync/core/theme/app_theme.dart';
import 'package:travel_sync/core/widgets/ts_avatar.dart';

class FollowersListPage extends StatefulWidget {
  const FollowersListPage({super.key});

  @override
  State<FollowersListPage> createState() => _FollowersListPageState();
}

class _FollowersListPageState extends State<FollowersListPage> {
  // Static sample data — Firestore integration can be added later
  final List<Map<String, String>> _followers = const [
    {
      'username': 'the.ravikiran',
      'displayName': 'Ravi Kiran',
      'avatarUrl': '',
    },
    {
      'username': 'adi011',
      'displayName': 'Aditya',
      'avatarUrl': '',
    },
    {
      'username': 'ajinkya007',
      'displayName': 'Ajinkya',
      'avatarUrl': '',
    },
    {
      'username': 'Patil4459',
      'displayName': 'Rahul Patil',
      'avatarUrl': '',
    },
    {
      'username': 'priya_travels',
      'displayName': 'Priya Sharma',
      'avatarUrl': '',
    },
    {
      'username': 'nomad.nikhil',
      'displayName': 'Nikhil Rao',
      'avatarUrl': '',
    },
  ];

  // Track follow-back status per username
  final Map<String, bool> _followedBack = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.background;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;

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
          'Followers',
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
      body: _followers.isEmpty
          ? _buildEmptyState(isDark)
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              itemCount: _followers.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: AppSpacing.lg + 48 + AppSpacing.md,
                color: isDark
                    ? Colors.white.withOpacity(0.06)
                    : AppColors.divider,
              ),
              itemBuilder: (context, index) {
                final follower = _followers[index];
                final username = follower['username'] ?? '';
                final displayName = follower['displayName'] ?? username;
                final avatarUrl = follower['avatarUrl'] ?? '';
                final isFollowingBack = _followedBack[username] ?? false;

                return _buildFollowerTile(
                  username: username,
                  displayName: displayName,
                  avatarUrl: avatarUrl,
                  isFollowingBack: isFollowingBack,
                  isDark: isDark,
                  onFollowBack: () {
                    setState(() {
                      _followedBack[username] = !isFollowingBack;
                    });
                  },
                );
              },
            ),
    );
  }

  Widget _buildFollowerTile({
    required String username,
    required String displayName,
    required String avatarUrl,
    required bool isFollowingBack,
    required bool isDark,
    required VoidCallback onFollowBack,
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
            name: username,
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
          // Follow Back button
          GestureDetector(
            onTap: onFollowBack,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.xs + 2),
              decoration: BoxDecoration(
                color: isFollowingBack
                    ? Colors.transparent
                    : AppColors.primary,
                border: Border.all(
                  color: isFollowingBack
                      ? AppColors.border
                      : AppColors.primary,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                isFollowingBack ? 'Following' : 'Follow Back',
                style: GoogleFonts.inter(
                  color: isFollowingBack
                      ? (isDark ? Colors.white60 : AppColors.textSecondary)
                      : Colors.white,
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

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline_rounded,
            size: 72,
            color: isDark ? Colors.white24 : AppColors.textTertiary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No followers yet',
            style: GoogleFonts.quicksand(
              color: isDark ? Colors.white54 : AppColors.textSecondary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Share your trips to attract travel buddies!',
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
