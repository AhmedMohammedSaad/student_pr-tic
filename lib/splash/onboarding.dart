import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:student_prtec/auth/screen/sign_in.dart';
import 'package:student_prtec/core/colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late AnimationController _rotateController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _rotateController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Initialize animations
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.elasticOut),
        );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.bounceOut),
    );

    _rotateAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _rotateController, curve: Curves.linear));

    // Start animations
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _fadeController.forward();

    await Future.delayed(const Duration(milliseconds: 500));
    _slideController.forward();

    await Future.delayed(const Duration(milliseconds: 300));
    _scaleController.forward();

    // Start continuous rotation for logo
    _rotateController.repeat();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _scaleController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final isPortrait = mediaQuery.orientation == Orientation.portrait;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.background,
              const Color(0xFF1a0033),
              const Color(0xFF0d001a),
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Responsive breakpoints
              final isSmallScreen = constraints.maxHeight < 600;
              final isMediumScreen =
                  constraints.maxHeight >= 600 && constraints.maxHeight < 800;

              // Dynamic paddings
              final horizontalPadding = screenSize.width * 0.05;
              final contentPadding = isSmallScreen
                  ? 12.0
                  : (isMediumScreen ? 20.0 : 30.0);

              // Dynamic sizes
              final logoSize = isSmallScreen
                  ? 80.0
                  : (isMediumScreen ? 100.0 : 120.0);
              final titleFontSize = isSmallScreen
                  ? 24.0
                  : (isMediumScreen ? 28.0 : 32.0);
              final subtitleFontSize = isSmallScreen ? 14.0 : 16.0;
              final buttonHeight = isSmallScreen ? 50.0 : 60.0;
              final buttonFontSize = isSmallScreen ? 16.0 : 18.0;

              // Dynamic flex values
              int logoFlex = isPortrait ? (isSmallScreen ? 2 : 3) : 2;
              int contentFlex = isPortrait ? (isSmallScreen ? 3 : 2) : 3;
              int buttonFlex = isPortrait ? 1 : 1;

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: isPortrait
                    ? _buildPortraitLayout(
                        logoFlex,
                        contentFlex,
                        buttonFlex,
                        logoSize,
                        titleFontSize,
                        subtitleFontSize,
                        contentPadding,
                        buttonHeight,
                        buttonFontSize,
                        isSmallScreen,
                      )
                    : _buildLandscapeLayout(
                        logoSize,
                        titleFontSize,
                        subtitleFontSize,
                        contentPadding,
                        buttonHeight,
                        buttonFontSize,
                        isSmallScreen,
                      ),
              );
            },
          ),
        ),
      ),
    );
  }

  // Portrait Layout
  Widget _buildPortraitLayout(
    int logoFlex,
    int contentFlex,
    int buttonFlex,
    double logoSize,
    double titleFontSize,
    double subtitleFontSize,
    double contentPadding,
    double buttonHeight,
    double buttonFontSize,
    bool isSmallScreen,
  ) {
    return Column(
      children: [
        // Animated Logo Section
        Expanded(
          flex: logoFlex,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildAnimatedLogo(logoSize, isSmallScreen),
                SizedBox(height: isSmallScreen ? 20 : 30),
                _buildAnimatedTitle(titleFontSize, subtitleFontSize),
              ],
            ),
          ),
        ),

        // Content Section
        Expanded(
          flex: contentFlex,
          child: _buildContentSection(contentPadding, isSmallScreen),
        ),

        // Button Section
        Expanded(
          flex: buttonFlex,
          child: _buildButtonSection(
            buttonHeight,
            buttonFontSize,
            isSmallScreen,
          ),
        ),
      ],
    );
  }

  // Landscape Layout
  Widget _buildLandscapeLayout(
    double logoSize,
    double titleFontSize,
    double subtitleFontSize,
    double contentPadding,
    double buttonHeight,
    double buttonFontSize,
    bool isSmallScreen,
  ) {
    return Row(
      children: [
        // Left side - Logo and Title
        Expanded(
          flex: 2,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildAnimatedLogo(logoSize * 0.8, isSmallScreen),
                SizedBox(height: isSmallScreen ? 15 : 20),
                _buildAnimatedTitle(
                  titleFontSize * 0.9,
                  subtitleFontSize * 0.9,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 20),

        // Right side - Content and Button
        Expanded(
          flex: 3,
          child: Column(
            children: [
              Expanded(
                flex: 3,
                child: _buildContentSection(
                  contentPadding * 0.8,
                  isSmallScreen,
                ),
              ),
              Expanded(
                flex: 1,
                child: _buildButtonSection(
                  buttonHeight * 0.9,
                  buttonFontSize * 0.9,
                  isSmallScreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Animated Logo Widget
  Widget _buildAnimatedLogo(double logoSize, bool isSmallScreen) {
    return AnimatedBuilder(
      animation: _rotateAnimation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _rotateAnimation.value * 0.1,
          child: Container(
            width: logoSize,
            height: logoSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.accent],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: isSmallScreen ? 15 : 20,
                  spreadRadius: isSmallScreen ? 3 : 5,
                ),
              ],
            ),
            child: Container(
              padding: EdgeInsets.all(logoSize * 0.125), // 15/120 ratio
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
              child: ClipOval(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: Image.asset(
                    'assets/prtec.png',
                    width: logoSize * 0.75, // 90/120 ratio
                    height: logoSize * 0.75,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.school,
                        size: logoSize * 0.5, // 60/120 ratio
                        color: AppColors.primary,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Animated Title Widget
  Widget _buildAnimatedTitle(double titleFontSize, double subtitleFontSize) {
    return SlideTransition(
      position: _slideAnimation,
      child: Column(
        children: [
          Text(
            'PR-TEC Academy',
            style: GoogleFonts.cairo(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            'مرحبًا بك في رحلة التعليم الذكية',
            style: GoogleFonts.cairo(
              fontSize: subtitleFontSize,
              color: Colors.white70,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Content Section Widget
  Widget _buildContentSection(double contentPadding, bool isSmallScreen) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(contentPadding),
        margin: EdgeInsets.symmetric(vertical: isSmallScreen ? 8 : 0),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(isSmallScreen ? 20 : 30),
          border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: isSmallScreen ? 15 : 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              children: [
                _buildFeatureItem(
                  Icons.trending_up,
                  'تتبع تقدمك',
                  'راقب تطورك في التعلم بشكل مستمر',
                  isSmallScreen,
                ),
                SizedBox(height: isSmallScreen ? 12 : 20),
                _buildFeatureItem(
                  Icons.analytics,
                  'تحليلات ذكية',
                  'احصل على تقارير مفصلة عن أدائك',
                  isSmallScreen,
                ),
                SizedBox(height: isSmallScreen ? 12 : 20),
                _buildFeatureItem(
                  Icons.group,
                  'تفاعل مع المدربين',
                  'تواصل مباشر مع فريق التدريب',
                  isSmallScreen,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Button Section Widget
  Widget _buildButtonSection(
    double buttonHeight,
    double buttonFontSize,
    bool isSmallScreen,
  ) {
    return Column(
      children: [
        SizedBox(height: isSmallScreen ? 15 : 30),

        // Animated Button
        ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            width: double.infinity,
            height: buttonHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.accent],
              ),
              borderRadius: BorderRadius.circular(buttonHeight / 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const SignIn(),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                    transitionDuration: const Duration(milliseconds: 500),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(buttonHeight / 2),
                ),
              ),
              child: Text(
                'ابدأ رحلتك الآن',
                style: GoogleFonts.cairo(
                  fontSize: buttonFontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),

        // Footer
        FadeTransition(
          opacity: _fadeAnimation,
          child: Text(
            '© PR-TEC Academy',
            style: GoogleFonts.cairo(
              fontSize: isSmallScreen ? 10 : 12,
              color: Colors.white60,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(
    IconData icon,
    String title,
    String description,
    bool isSmallScreen,
  ) {
    final iconSize = isSmallScreen ? 40.0 : 50.0;
    final iconInnerSize = isSmallScreen ? 18.0 : 24.0;
    final titleFontSize = isSmallScreen ? 14.0 : 16.0;
    final descriptionFontSize = isSmallScreen ? 11.0 : 13.0;
    final spacing = isSmallScreen ? 10.0 : 15.0;

    return Row(
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.2),
            borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 15),
          ),
          child: Icon(icon, color: AppColors.primary, size: iconInnerSize),
        ),
        SizedBox(width: spacing),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: GoogleFonts.cairo(
                  fontSize: descriptionFontSize,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
