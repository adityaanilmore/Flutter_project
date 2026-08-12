import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:travel_sync/animations/openFromTopTransition.dart';
import 'package:travel_sync/animations/ZoomINZoomOutTransition.dart';
import 'package:travel_sync/core/theme/app_theme.dart';
import 'package:travel_sync/core/utils/profile_image.dart';
import 'package:travel_sync/features/auth/login_page.dart';
import 'package:travel_sync/features/inbox/inbox_page.dart';
import 'package:travel_sync/features/memory/memory_lane_page.dart';
import 'package:travel_sync/features/profile/edit_profile_page.dart';
import 'package:travel_sync/features/profile/followers_list_page.dart';
import 'package:travel_sync/features/profile/following_list_page.dart';
import 'package:travel_sync/features/settings/account_privacy_page.dart';
import 'package:travel_sync/features/settings/change_theme_page.dart';
import 'package:travel_sync/features/trip/trip_detail_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  // ── data ──────────────────────────────────────────────────────────────────
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  late TabController _tabController;

  String? _imagePath;
  String _username = '';
  String _bio = '';
  int _postsCount = 0;
  int _followerCount = 0;
  int _followingCount = 0;
  bool _isLoading = true;

  // ── pre-computed lists (NEVER incremented inside build) ───────────────────
  static const List<String> _cardImageList = [
    'assets/adventure heavens.jpeg',
    'assets/Beach Escapes.jpg',
    'assets/citybreaks.jpg',
    'assets/Cultural Journeys.jpg',
    'assets/desert landscapes.jpeg',
    'assets/food wine trails.jpg',
    'assets/historical landmarks.jpg',
    'assets/island.jpeg',
    'assets/lakeside retreats.jpeg',
    'assets/Mountain Retreats.jpg',
    'assets/nature reserves.jpeg',
    'assets/romantic gateaways.jpeg',
    'assets/snowy escapes.jpeg',
    'assets/spiritual journey.jpeg',
    'assets/tropical rainforests.jpeg',
  ];

  static const List<String> _categoryList = [
    'Adventure Heavens',
    'Beach Escapes',
    'City Breaks',
    'Cultural Journeys',
    'Desert Landscapes',
    'Food & Wine Trails',
    'Historical Landmarks',
    'Island Paradises',
    'Lakeside Retreats',
    'Mountain Retreats',
    'Nature Reserves',
    'Romantic Getaways',
    'Snowy Escapes',
    'Spiritual Journeys',
    'Tropical Rainforests',
  ];

  // Pre-built index lists: each grid cell gets a fixed asset index.
  // nextDest grid: 15 images, 2 cols — cycle with %.
  static final List<int> _nextDestIndices = List<int>.generate(
    16,
    (i) => i % _cardImageList.length,
  );
  static final List<int> _memoryIndices = List<int>.generate(
    16,
    (i) => (i + 7) % _cardImageList.length,
  );

  // Sample date labels for grid cells
  static const List<String> _nextDestDates = [
    '12 Nov, 24',
    '15 Dec, 24',
    '01 Jan, 25',
    '20 Mar, 25',
    '05 Apr, 25',
    '18 May, 25',
    '30 Jun, 25',
    '10 Aug, 25',
    '22 Sep, 25',
    '03 Oct, 25',
    '14 Nov, 25',
    '25 Dec, 25',
    '07 Feb, 26',
    '19 Mar, 26',
    '01 Apr, 26',
    '13 May, 26',
  ];

  static const List<String> _memoryDates = [
    '10 Jan, 23',
    '22 Feb, 23',
    '05 Apr, 23',
    '17 Jun, 23',
    '28 Jul, 23',
    '09 Sep, 23',
    '21 Oct, 23',
    '03 Dec, 23',
    '14 Jan, 24',
    '26 Feb, 24',
    '08 Apr, 24',
    '20 May, 24',
    '01 Jul, 24',
    '13 Aug, 24',
    '25 Sep, 24',
    '06 Nov, 24',
  ];

  // GlobalKey for slide-from-top inbox transition
  final GlobalKey _inboxButtonKey = GlobalKey();

  // ── lifecycle ─────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadLocalImage();
    _loadUserData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── helpers ───────────────────────────────────────────────────────────────
  Future<void> _loadLocalImage() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _imagePath = prefs.getString('profileImagePath'));
  }

  Future<void> _loadUserData() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      return;
    }

    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!mounted) return;
      final data = doc.data();
      final profileImageUrl = data?['profileImageUrl'] as String?;
      setState(() {
        _username = (data?['username'] as String?) ??
            _auth.currentUser?.displayName ??
            _auth.currentUser?.email ??
            'Traveller';
        _bio = (data?['bio'] as String?) ?? '';
        _followerCount = (data?['followerCount'] as int?) ?? 0;
        _followingCount = (data?['followingCount'] as int?) ?? 0;
        _postsCount = (data?['postsCount'] as int?) ?? 0;
        if ((_imagePath == null || _imagePath!.isEmpty) &&
            profileImageUrl != null &&
            profileImageUrl.isNotEmpty) {
          _imagePath = profileImageUrl;
        }
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _username = _auth.currentUser?.displayName ??
            _auth.currentUser?.email ??
            'Traveller';
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  void _navigateToInbox() {
    final renderBox =
        _inboxButtonKey.currentContext?.findRenderObject() as RenderBox?;
    final buttonPosition = renderBox?.localToGlobal(Offset.zero) ?? Offset.zero;

    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, _) => const InboxPage(),
        transitionsBuilder: (context, animation, _, child) =>
            OpenFromTopTransition(
          animation: animation,
          buttonPosition: buttonPosition,
          child: child,
        ),
      ),
    );
  }

  // ── build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: _buildAppBar(isDark),
      endDrawer: _buildSettingsDrawer(isDark),
      body: Column(
        children: [
          _buildProfileHeader(isDark),
          _buildTabBar(isDark),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildNextDestinationsGrid(),
                _buildMemoryLaneGrid(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      title: Text(
        'Profile',
        style: GoogleFonts.quicksand(
          color: AppColors.primary,
          fontSize: 26,
          fontWeight: FontWeight.w900,
        ),
      ),
      actions: [
        // Inbox icon with slide-from-top transition
        GestureDetector(
          key: _inboxButtonKey,
          onTap: _navigateToInbox,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Icon(
              Icons.move_to_inbox_rounded,
              size: 28,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
        // Settings icon — opens end drawer
        Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.settings_rounded, size: 28),
            color: isDark ? Colors.white : AppColors.textPrimary,
            onPressed: () => Scaffold.of(ctx).openEndDrawer(),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }

  // ── Profile Header ────────────────────────────────────────────────────────
  Widget _buildProfileHeader(bool isDark) {
    final textSecondary = isDark ? Colors.white70 : AppColors.textSecondary;

    return Container(
      color: isDark ? AppColors.darkSurface : AppColors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EditProfilePage()),
                  );
                  _loadLocalImage();
                  _loadUserData();
                },
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary,
                          width: 2.5,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 44,
                        backgroundColor: AppColors.primarySurface,
                        backgroundImage: profileImageProvider(_imagePath),
                        child: _imagePath == null
                            ? const Icon(
                                Icons.person_rounded,
                                size: 48,
                                color: AppColors.primary,
                              )
                            : null,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit,
                            size: 12, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              // Username + bio
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.xs),
                    _isLoading
                        ? Container(
                            height: 20,
                            width: 120,
                            decoration: BoxDecoration(
                              color: AppColors.divider,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                          )
                        : Text(
                            _username,
                            style: GoogleFonts.quicksand(
                              color: AppColors.primary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                    const SizedBox(height: AppSpacing.xs),
                    if (_bio.isNotEmpty)
                      Text(
                        _bio,
                        style: GoogleFonts.inter(
                          color: textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Stats row
          Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkBackground.withOpacity(0.5)
                  : AppColors.primarySurface,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                _buildStatItem(
                  count: _postsCount,
                  label: 'Posts',
                  isDark: isDark,
                  onTap: null,
                ),
                _buildStatDivider(isDark),
                _buildStatItem(
                  count: _followerCount,
                  label: 'Followers',
                  isDark: isDark,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const FollowersListPage()),
                  ),
                ),
                _buildStatDivider(isDark),
                _buildStatItem(
                  count: _followingCount,
                  label: 'Following',
                  isDark: isDark,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const FollowingListPage()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider(bool isDark) => Container(
        width: 1,
        height: 36,
        color: isDark ? Colors.white.withOpacity(0.1) : AppColors.divider,
      );

  Widget _buildStatItem({
    required int count,
    required String label,
    required bool isDark,
    required VoidCallback? onTap,
  }) {
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              count >= 1000
                  ? '${(count / 1000).toStringAsFixed(1)}K'
                  : count.toString(),
              style: GoogleFonts.quicksand(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.inter(
                color: onTap != null ? AppColors.primary : textColor,
                fontSize: 12,
                fontWeight: onTap != null ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Tab Bar ───────────────────────────────────────────────────────────────
  Widget _buildTabBar(bool isDark) {
    return Container(
      color: isDark ? AppColors.darkSurface : AppColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(
            height: 1,
            thickness: 1,
            color: isDark ? Colors.white.withOpacity(0.08) : AppColors.divider,
          ),
          TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: GoogleFonts.quicksand(
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
            unselectedLabelStyle: GoogleFonts.quicksand(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            tabs: const [
              Tab(text: 'Next Destinations'),
              Tab(text: 'Memory Lane'),
            ],
          ),
        ],
      ),
    );
  }

  // ── Next Destinations Grid ────────────────────────────────────────────────
  Widget _buildNextDestinationsGrid() {
    final itemCount = _nextDestIndices.length; // fixed 16
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
        childAspectRatio: 1.0,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        final imgIndex = _nextDestIndices[index];
        final catIndex = imgIndex % _categoryList.length;
        final dateLabel = _nextDestDates[index % _nextDestDates.length];

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (ctx, anim, _) => const TripDetailPage(tripId: ''),
                transitionsBuilder: (ctx, anim, _, child) =>
                    ZoomInZoomOutTransition(animation: anim, child: child),
              ),
            );
          },
          child: _buildGridCell(
            imagePath: _cardImageList[imgIndex],
            dateLabel: dateLabel,
            categoryLabel: _categoryList[catIndex],
            showCategory: true,
          ),
        );
      },
    );
  }

  // ── Memory Lane Grid ──────────────────────────────────────────────────────
  Widget _buildMemoryLaneGrid() {
    final itemCount = _memoryIndices.length; // fixed 16
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
        childAspectRatio: 1.0,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        final imgIndex = _memoryIndices[index];
        final dateLabel = _memoryDates[index % _memoryDates.length];
        final catIndex = imgIndex % _categoryList.length;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (ctx, anim, _) => const MemoryLanePage(),
                transitionsBuilder: (ctx, anim, _, child) =>
                    ZoomInZoomOutTransition(animation: anim, child: child),
              ),
            );
          },
          child: _buildGridCell(
            imagePath: _cardImageList[imgIndex],
            dateLabel: dateLabel,
            categoryLabel: _categoryList[catIndex],
            showCategory: false,
          ),
        );
      },
    );
  }

  Widget _buildGridCell({
    required String imagePath,
    required String dateLabel,
    required String categoryLabel,
    required bool showCategory,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(0),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(imagePath, fit: BoxFit.cover),
          // Gradient overlay
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.55),
                ],
                stops: const [0.5, 1.0],
              ),
            ),
          ),
          // Date label — top left
          Positioned(
            top: 6,
            left: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                dateLabel,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          // Category label — bottom
          if (showCategory)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: Text(
                  categoryLabel,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    shadows: const [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 4,
                      )
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Settings End Drawer ───────────────────────────────────────────────────
  Widget _buildSettingsDrawer(bool isDark) {
    final bg = isDark ? AppColors.darkSurface : AppColors.surface;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    return Drawer(
      backgroundColor: bg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
              child: Text(
                'Settings',
                style: GoogleFonts.quicksand(
                  color: textColor,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Divider(
              color: isDark ? Colors.white.withOpacity(0.1) : AppColors.divider,
              height: 1,
            ),
            const SizedBox(height: AppSpacing.sm),

            // Edit Profile
            _buildDrawerTile(
              icon: Icons.person_outline_rounded,
              title: 'Edit Profile',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfilePage()),
                ).then((_) {
                  _loadLocalImage();
                  _loadUserData();
                });
              },
            ),

            // Change Theme
            _buildDrawerTile(
              icon: Icons.palette_outlined,
              title: 'Change Theme',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChangeThemePage()),
                );
              },
            ),

            // Account Privacy
            _buildDrawerTile(
              icon: Icons.lock_outline_rounded,
              title: 'Account Privacy',
              isDark: isDark,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AccountPrivacyPage()),
                );
              },
            ),

            const Spacer(),
            Divider(
              color: isDark ? Colors.white.withOpacity(0.1) : AppColors.divider,
              height: 1,
            ),
            const SizedBox(height: AppSpacing.sm),

            // Logout
            _buildDrawerTile(
              icon: Icons.logout_rounded,
              title: 'Logout',
              isDark: isDark,
              iconColor: AppColors.error,
              titleColor: AppColors.error,
              onTap: () {
                Navigator.pop(context);
                _showLogoutDialog();
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerTile({
    required IconData icon,
    required String title,
    required bool isDark,
    required VoidCallback onTap,
    Color? iconColor,
    Color? titleColor,
  }) {
    final defaultIconColor = isDark ? Colors.white70 : AppColors.textSecondary;
    final defaultTitleColor = isDark ? Colors.white : AppColors.textPrimary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 2,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (iconColor ?? AppColors.primary).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child:
                    Icon(icon, size: 22, color: iconColor ?? defaultIconColor),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                title,
                style: GoogleFonts.inter(
                  color: titleColor ?? defaultTitleColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (titleColor == null)
                Icon(Icons.chevron_right_rounded,
                    size: 20,
                    color: isDark ? Colors.white38 : AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(
          'Logout',
          style: GoogleFonts.quicksand(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Are you sure you want to logout?',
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
              _logout();
            },
            child: Text(
              'Logout',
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
}
