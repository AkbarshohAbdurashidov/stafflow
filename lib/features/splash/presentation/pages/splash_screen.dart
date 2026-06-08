import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:nexflow/core/widgets/main_background.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MainBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            // Top-left blur effect
            Positioned(
              top: MediaQuery.of(context).size.height * 0.1,
              left: -100,
              child: _buildBlurCircle(300, 0.4),
            ),
            // Bottom-right blur effect
            Positioned(
              bottom: MediaQuery.of(context).size.height * 0.1,
              right: -80,
              child: _buildBlurCircle(250, 0.3),
            ),

            // Logo and Text with Shimmer "Shine"
            Center(
              child: Stack(
                children: [
                  // 1. Static Content (Base layer)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/images/staff_splash.svg',
                        width: 120,
                        height: 120,
                      ),
                      const SizedBox(height: 20),
                      RichText(
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: 'Nex',
                              style: TextStyle(
                                fontSize: 54,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF3B6785),
                                letterSpacing: -1,
                              ),
                            ),
                            TextSpan(
                              text: 'Flow',
                              style: TextStyle(
                                fontSize: 54,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFD64438),
                                letterSpacing: -1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // 2. Shimmer Overlay (Masked to the content)
                  ShaderMask(
                    shaderCallback: (bounds) {
                      return LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.0),
                          Colors.white.withOpacity(0.5),
                          Colors.white.withOpacity(0.0),
                        ],
                        stops: const [0.35, 0.5, 0.65],
                      ).createShader(bounds);
                    },
                    blendMode: BlendMode.srcATop,
                    child: Shimmer.fromColors(
                      baseColor: Colors.transparent,
                      highlightColor: Colors.white.withOpacity(0.8),
                      period: const Duration(milliseconds: 2000),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/images/staff_splash.svg',
                            width: 120,
                            height: 120,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            width: 250,
                            height: 60,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Loading indicator at bottom
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Center(
                child: Shimmer.fromColors(
                  baseColor: const Color(0xFFD64438),
                  highlightColor: Colors.white.withOpacity(0.5),
                  child: Container(
                    width: 45,
                    height: 8,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD64438),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlurCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            const Color(0xFF2E5B7E).withOpacity(opacity),
            const Color(0xFF2E5B7E).withOpacity(0.0),
          ],
        ),
      ),
    );
  }
}
