import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import 'dart:math' as math;
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/extensions/localization_extension.dart';

class ProfileBuilderCompleteScreen extends StatefulWidget {
  const ProfileBuilderCompleteScreen({super.key});

  @override
  State<ProfileBuilderCompleteScreen> createState() =>
      _ProfileBuilderCompleteScreenState();
}

class _ProfileBuilderCompleteScreenState extends State<ProfileBuilderCompleteScreen>
    with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _iconAnimationController;
  late AnimationController _arrowAnimationController;
  
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _arrowOffsetAnimation;

  @override
  void initState() {
    super.initState();
    
    // 1. Initialize Controllers
    _confettiController = ConfettiController(duration: const Duration(milliseconds: 800));

    _iconAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _arrowAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // 2. Initialize Animations
    _scaleAnimation = CurvedAnimation(
      parent: _iconAnimationController,
      curve: const Interval(0.2, 1.0, curve: Curves.elasticOut),
    );

    _opacityAnimation = CurvedAnimation(
      parent: _iconAnimationController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
    );

    _arrowOffsetAnimation = Tween<double>(begin: 0.0, end: 8.0).animate(
      CurvedAnimation(
        parent: _arrowAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    // 3. Start Animations
    _arrowAnimationController.repeat(reverse: true);

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _iconAnimationController.forward();
        _confettiController.play();
      }
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _iconAnimationController.dispose();
    _arrowAnimationController.dispose();
    super.dispose();
  }

  void _enterApp(BuildContext context) {
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEFF7F8),
              Colors.white,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: - size.width * 0.2,
                right: - size.width * 0.1,
                child: _buildDecorativeCircle(size.width * 0.5, AppConstants.secondaryColor.withValues(alpha: 0.05)),
              ),

              Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon + Confetti Container
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            const SizedBox(width: 20, height: 20),
                            
                            ConfettiWidget(
                              confettiController: _confettiController,
                              blastDirectionality: BlastDirectionality.explosive,
                              shouldLoop: false,
                              colors: const [
                                AppConstants.secondaryColor,
                                Colors.blue,
                                Colors.amber,
                                Colors.pink,
                                Colors.cyan,
                                Colors.orange,
                                Colors.purple,
                              ],
                              numberOfParticles: 15,
                              gravity: 0.1,
                              emissionFrequency: 0.06,
                              maxBlastForce: 40,
                              minBlastForce: 15,
                              minimumSize: const Size(10, 10),
                              maximumSize: const Size(20, 20),
                              createParticlePath: _drawMixedShape,
                            ),

                            // Animated Icon
                            ScaleTransition(
                              scale: _scaleAnimation,
                              child: FadeTransition(
                                opacity: _opacityAnimation,
                                child: Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: AppConstants.secondaryColor,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppConstants.secondaryColor.withValues(alpha: 0.3),
                                        blurRadius: 20,
                                        spreadRadius: 5,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    size: 64,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 40),

                        Text(
                          context.l10n.profileBuilderCompleteTitle,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: AppConstants.textPrimaryColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            context.l10n.profileBuilderCompleteSub,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppConstants.textSecondaryColor,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        const SizedBox(height: 60),

                        SizedBox(
                          width: size.width * 0.75,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () => _enterApp(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstants.secondaryColor,
                              foregroundColor: Colors.white,
                              elevation: 5,
                              shadowColor: AppConstants.secondaryColor.withValues(alpha: 0.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(27),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  context.l10n.profileBuilderStartJobSearch,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                AnimatedBuilder(
                                  animation: _arrowOffsetAnimation,
                                  builder: (context, child) {
                                    return Transform.translate(
                                      offset: Offset(_arrowOffsetAnimation.value, 0),
                                      child: child,
                                    );
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.only(left: 8),
                                    child: Icon(Icons.arrow_forward_rounded, size: 24),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDecorativeCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  /// A custom path to draw mixed shapes (star, circle, rectangle)
  Path _drawMixedShape(Size size) {
    final random = math.Random();
    final chance = random.nextDouble();

    if (chance < 0.25) {
      // Star shape logic (25%)
      double degToRad(double deg) => deg * (math.pi / 180.0);
      const numberOfPoints = 5;
      final halfWidth = size.width / 2;
      final externalRadius = halfWidth;
      final internalRadius = halfWidth / 2.5;
      final degreesPerStep = degToRad(360 / numberOfPoints);
      final halfDegreesPerStep = degreesPerStep / 2;
      final path = Path();
      final fullAngle = degToRad(360);
      path.moveTo(size.width, halfWidth);

      for (double step = 0; step < fullAngle; step += degreesPerStep) {
        path.lineTo(halfWidth + externalRadius * math.cos(step),
            halfWidth + externalRadius * math.sin(step));
        path.lineTo(halfWidth + internalRadius * math.cos(step + halfDegreesPerStep),
            halfWidth + internalRadius * math.sin(step + halfDegreesPerStep));
      }
      path.close();
      return path;
    } else if (chance < 0.45) {
      // Circle shape (20%)
      return Path()..addOval(Rect.fromLTWH(0, 0, size.width, size.height));
    } else {
      // Long rectangle shape (55%)
      return Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height * 0.3));
    }
  }
}
