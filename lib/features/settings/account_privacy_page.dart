import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:travel_sync/core/theme/app_theme.dart';

/// AccountPrivacyPage
///
/// Presents toggle-driven privacy settings and persists them via
/// SharedPreferences. No provider is wired here — a full provider-based
/// approach would be needed to propagate settings app-wide at runtime.
class AccountPrivacyPage extends StatefulWidget {
  const AccountPrivacyPage({super.key});

  @override
  State<AccountPrivacyPage> createState() => _AccountPrivacyPageState();
}

class _AccountPrivacyPageState extends State<AccountPrivacyPage> {
  // ── settings state ────────────────────────────────────────────────────────
  bool _privateAccount = false;
  bool _showTravelHistory = true;
  bool _allowNotifications = true;
  bool _shareLocation = false;
  bool _isLoading = true;

  // SharedPreferences keys
  static const String _keyPrivate = 'privacy_private_account';
  static const String _keyHistory = 'privacy_show_history';
  static const String _keyNotifications = 'privacy_allow_notifications';
  static const String _keyLocation = 'privacy_share_location';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _privateAccount = prefs.getBool(_keyPrivate) ?? false;
      _showTravelHistory = prefs.getBool(_keyHistory) ?? true;
      _allowNotifications = prefs.getBool(_keyNotifications) ?? true;
      _shareLocation = prefs.getBool(_keyLocation) ?? false;
      _isLoading = false;
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  // ── build ─────────────────────────────────────────────────────────────────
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
          'Account Privacy',
          style: GoogleFonts.quicksand(
            color: AppColors.primary,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                // ── Section: Account ──────────────────────────────────
                _buildSectionHeader('Account', isDark),
                _buildSettingsCard(
                  isDark: isDark,
                  children: [
                    _buildToggleTile(
                      icon: Icons.lock_outline_rounded,
                      iconColor: AppColors.primary,
                      title: 'Private Account',
                      subtitle:
                          'Only approved followers can see your trips and memories',
                      value: _privateAccount,
                      isDark: isDark,
                      onChanged: (val) {
                        setState(() => _privateAccount = val);
                        _saveSetting(_keyPrivate, val);
                      },
                    ),
                    _buildDivider(isDark),
                    _buildToggleTile(
                      icon: Icons.history_rounded,
                      iconColor: const Color(0xFF8B5CF6),
                      title: 'Show Travel History',
                      subtitle:
                          'Let others see the places you have visited before',
                      value: _showTravelHistory,
                      isDark: isDark,
                      onChanged: (val) {
                        setState(() => _showTravelHistory = val);
                        _saveSetting(_keyHistory, val);
                      },
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.md),

                // ── Section: Notifications & Location ─────────────────
                _buildSectionHeader('Notifications & Location', isDark),
                _buildSettingsCard(
                  isDark: isDark,
                  children: [
                    _buildToggleTile(
                      icon: Icons.notifications_outlined,
                      iconColor: const Color(0xFFF59E0B),
                      title: 'Allow Notifications',
                      subtitle:
                          'Receive updates about trip requests and new buddies',
                      value: _allowNotifications,
                      isDark: isDark,
                      onChanged: (val) {
                        setState(() => _allowNotifications = val);
                        _saveSetting(_keyNotifications, val);
                      },
                    ),
                    _buildDivider(isDark),
                    _buildToggleTile(
                      icon: Icons.location_on_outlined,
                      iconColor: AppColors.error,
                      title: 'Share Location',
                      subtitle:
                          'Allow trip buddies to see your live location during trips',
                      value: _shareLocation,
                      isDark: isDark,
                      onChanged: (val) {
                        setState(() => _shareLocation = val);
                        _saveSetting(_keyLocation, val);
                      },
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xl),

                // Info note
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Settings are saved automatically and take effect immediately for new content.',
                          style: GoogleFonts.inter(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
    );
  }

  // ── helpers ───────────────────────────────────────────────────────────────
  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(
          left: AppSpacing.xs, bottom: AppSpacing.sm),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.inter(
          color: isDark ? Colors.white38 : AppColors.textTertiary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsCard({
    required bool isDark,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildDivider(bool isDark) => Divider(
        height: 1,
        indent: 60,
        color: isDark
            ? Colors.white.withOpacity(0.07)
            : AppColors.divider,
      );

  Widget _buildToggleTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required bool isDark,
    required ValueChanged<bool> onChanged,
  }) {
    final textPrimary = isDark ? Colors.white : AppColors.textPrimary;
    final textSecondary =
        isDark ? Colors.white54 : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon container
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.md),
          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    color: textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    color: textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Switch
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
