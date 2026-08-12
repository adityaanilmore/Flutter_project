import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:travel_sync/core/theme/app_theme.dart';
import 'package:travel_sync/features/auth/login_page.dart';

class LandingInfoData {
  final String imagePath;
  final Widget titleWidget;
  final String subtitle;

  LandingInfoData({
    required this.imagePath,
    required this.titleWidget,
    required this.subtitle,
  });
}

class LandingInfoView extends StatefulWidget {
  const LandingInfoView({super.key});

  @override
  State<LandingInfoView> createState() => _LandingInfoViewState();
}

class _LandingInfoViewState extends State<LandingInfoView>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  int _currentIndex = 0;

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final List<LandingInfoData> _pages = [
    LandingInfoData(
      imagePath: 'assets/bed0c27c689d97aca9be2214585985de.jpeg',
      titleWidget: RichText(
        text: const TextSpan(
          children: [
            TextSpan(
              text: "People don't take trips,\n",
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.3,
              ),
            ),
            TextSpan(
              text: 'trips take ',
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.3,
              ),
            ),
            TextSpan(
              text: 'people',
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryLight,
                height: 1.3,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.primaryLight,
                decorationThickness: 2,
              ),
            ),
          ],
        ),
      ),
      subtitle:
          'Discover new destinations and connect with fellow travel enthusiasts on every journey.',
    ),
    LandingInfoData(
      imagePath: 'assets/8d578b5f8dbeba5f2769f6f4cec4a264.jpeg',
      titleWidget: RichText(
        text: const TextSpan(
          children: [
            TextSpan(
              text: "Plan together,\n",
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.3,
              ),
            ),
            TextSpan(
              text: 'travel ',
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.3,
              ),
            ),
            TextSpan(
              text: 'better',
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryLight,
                height: 1.3,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.primaryLight,
                decorationThickness: 2,
              ),
            ),
          ],
        ),
      ),
      subtitle:
          'Coordinate itineraries, share costs, and make group travel planning a breeze.',
    ),
    LandingInfoData(
      imagePath: 'assets/1decf1f5b7331af1e37b270466fc58ab.jpeg',
      titleWidget: RichText(
        text: const TextSpan(
          children: [
            TextSpan(
              text: "Create memories\nthat last a ",
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.3,
              ),
            ),
            TextSpan(
              text: 'lifetime',
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryLight,
                height: 1.3,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.primaryLight,
                decorationThickness: 2,
              ),
            ),
          ],
        ),
      ),
      subtitle:
          'Capture every moment and share your travel diaries with a vibrant community.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _goToNext() {
    if (_currentIndex < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _goToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
              _animController.forward(from: 0);
            },
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              final page = _pages[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    page.imagePath,
                    fit: BoxFit.cover,
                  ),
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 1.5, sigmaY: 1.5),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.25),
                            Colors.black.withOpacity(0.65),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            right: 20,
            child: GestureDetector(
              onTap: _goToLogin,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.xs + 2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(AppRadius.full.toDouble()),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.4),
                    width: 1,
                  ),
                ),
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg.toDouble(),
                    AppSpacing.xl.toDouble(),
                    AppSpacing.lg.toDouble(),
                    MediaQuery.of(context).padding.bottom +
                        AppSpacing.lg.toDouble(),
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                        Colors.black.withOpacity(0.85),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _pages[_currentIndex].titleWidget,
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        _pages[_currentIndex].subtitle,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.75),
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _buildDots(),
                      const SizedBox(height: AppSpacing.lg),
                      _buildNextButton(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        final isActive = index == _currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : Colors.white.withOpacity(0.4),
            borderRadius: BorderRadius.circular(AppRadius.full.toDouble()),
          ),
        );
      }),
    );
  }

  Widget _buildNextButton() {
    return GestureDetector(
      onTap: _goToNext,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: AppColors.primaryGradient,
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl.toDouble()),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Text(
            _currentIndex == _pages.length - 1 ? 'Get Started' : 'Next',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
