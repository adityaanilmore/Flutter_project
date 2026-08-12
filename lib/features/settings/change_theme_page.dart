import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:travel_sync/core/providers/theme_provider.dart';
import 'package:travel_sync/core/theme/app_theme.dart';

// ---------------------------------------------------------------------------
// NOTE: Theme switching UI only.
//
// Actual runtime theme switching (dark ↔ light ↔ system) requires a state
// management solution such as a Provider/Notifier at the app root. This page
// saves the selected theme to SharedPreferences under the key 'themeMode'
// (values: 'light' | 'dark' | 'system'). The app's main.dart or a
// ThemeNotifier should read this key on startup and listen to changes.
//
// Example integration (in main.dart with provider):
//   themeMode = prefs.getString('themeMode') == 'dark'
//       ? ThemeMode.dark
//       : prefs.getString('themeMode') == 'light'
//           ? ThemeMode.light
//           : ThemeMode.system;
// ---------------------------------------------------------------------------

class ChangeThemePage extends StatefulWidget {
  const ChangeThemePage({super.key});

  @override
  State<ChangeThemePage> createState() => _ChangeThemePageState();
}

class _ChangeThemePageState extends State<ChangeThemePage> {
  static const String _prefKey = 'themeMode';

  // Possible values stored in prefs
  static const String _light = 'light';
  static const String _dark = 'dark';
  static const String _system = 'system';

  String _selectedTheme = _system;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _selectedTheme = prefs.getString(_prefKey) ?? _system;
      _isLoading = false;
    });
  }

  Future<void> _saveTheme(String value) async {
    await context.read<ThemeProvider>().setThemeMode(value);
    if (!mounted) return;
    setState(() => _selectedTheme = value);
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
          'Change Theme',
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
                const SizedBox(height: AppSpacing.sm),

                // ── Intro text ───────────────────────────────────────
                Text(
                  'Appearance',
                  style: GoogleFonts.quicksand(
                    color: isDark ? Colors.white70 : AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // ── Theme option cards ───────────────────────────────
                _buildThemeCard(
                  value: _light,
                  label: 'Light',
                  description: 'Clean white canvas for day-time exploring',
                  icon: Icons.wb_sunny_rounded,
                  previewBg: const Color(0xFFFFF8F4),
                  previewSurface: Colors.white,
                  previewAccent: AppColors.primary,
                  isDark: isDark,
                ),
                const SizedBox(height: AppSpacing.sm),

                _buildThemeCard(
                  value: _dark,
                  label: 'Dark',
                  description: 'Easy on the eyes during night adventures',
                  icon: Icons.nightlight_round,
                  previewBg: AppColors.darkBackground,
                  previewSurface: AppColors.darkSurface,
                  previewAccent: AppColors.primaryLight,
                  isDark: isDark,
                ),
                const SizedBox(height: AppSpacing.sm),

                _buildThemeCard(
                  value: _system,
                  label: 'System Default',
                  description: 'Follows your device display settings',
                  icon: Icons.phone_android_rounded,
                  previewBg: const Color(0xFFE8EAF0),
                  previewSurface: Colors.white,
                  previewAccent: AppColors.primary,
                  isDark: isDark,
                ),

                const SizedBox(height: AppSpacing.xl),

                // ── Info note ────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                        color: AppColors.primary.withOpacity(0.2)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Theme changes apply immediately across the app.',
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

  // ── theme option card ─────────────────────────────────────────────────────
  Widget _buildThemeCard({
    required String value,
    required String label,
    required String description,
    required IconData icon,
    required Color previewBg,
    required Color previewSurface,
    required Color previewAccent,
    required bool isDark,
  }) {
    final isSelected = _selectedTheme == value;
    final cardBg = isDark ? AppColors.darkSurface : AppColors.surface;
    final textPrimary = isDark ? Colors.white : AppColors.textPrimary;
    final textSecondary =
        isDark ? Colors.white54 : AppColors.textSecondary;

    return GestureDetector(
      onTap: () => _saveTheme(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDark
                    ? Colors.white.withOpacity(0.08)
                    : AppColors.border),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  )
                ]
              : AppShadows.card,
        ),
        child: Row(
          children: [
            // Preview thumbnail
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: previewBg,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: Colors.black.withOpacity(0.06),
                ),
              ),
              child: Stack(
                children: [
                  // Simulated surface card
                  Positioned(
                    top: 10,
                    left: 8,
                    right: 8,
                    child: Container(
                      height: 16,
                      decoration: BoxDecoration(
                        color: previewSurface,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  // Simulated accent bar
                  Positioned(
                    bottom: 10,
                    left: 8,
                    child: Container(
                      width: 28,
                      height: 8,
                      decoration: BoxDecoration(
                        color: previewAccent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  // Icon overlay
                  Center(
                    child: Icon(icon, size: 20, color: previewAccent),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // Label + description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.quicksand(
                      color: isSelected ? AppColors.primary : textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: GoogleFonts.inter(
                      color: textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            // Radio indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 2 : 1.5,
                ),
                color: isSelected ? AppColors.primary : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
