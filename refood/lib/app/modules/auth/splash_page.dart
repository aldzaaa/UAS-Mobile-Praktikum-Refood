import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'auth_controller.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashState();
}

class _SplashState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(
      const Duration(seconds: 2),
      () => Get.find<AuthController>().bootstrap(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    body: LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;
        final contentWidth = screenWidth > 430 ? 430.0 : screenWidth;
        final heroSize = (contentWidth * .81).clamp(0.0, 320.0);

        return Center(
          child: SizedBox(
            width: contentWidth,
            height: screenHeight,
            child: Stack(
              children: [
                Positioned(
                  left: -contentWidth * .16,
                  top: screenHeight * .56,
                  child: Container(
                    width: contentWidth * .88,
                    height: contentWidth * .88,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDCECCB),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: -contentWidth * .09,
                  top: screenHeight * .367,
                  child: Container(
                    width: contentWidth * .46,
                    height: contentWidth * .46,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFC99F),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  left: 28,
                  top: screenHeight * .073,
                  child: Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFF13866D),
                      shape: BoxShape.circle,
                    ),
                    child: const Text(
                      'RF',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 30,
                  right: 20,
                  top: screenHeight * .211,
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ReFood',
                        style: TextStyle(
                          color: Color(0xFF173F35),
                          fontSize: 52,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Good Food, Better Price, Less Waste',
                        style: TextStyle(
                          color: Color(0xFF53665F),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: screenHeight * .425,
                  left: (contentWidth - heroSize) / 2,
                  child: Container(
                    width: heroSize,
                    height: heroSize,
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/splash.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const ColoredBox(
                              color: Color(0xFFF2E5D6),
                              child: Center(
                                child: Text(
                                  '🥐',
                                  style: TextStyle(fontSize: 96),
                                ),
                              ),
                            ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 30,
                  bottom: screenHeight * .077,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Makan enak. Kurangi sisa.',
                        style: TextStyle(
                          color: Color(0xFF173F35),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: 54,
                        height: 5,
                        decoration: BoxDecoration(
                          color: const Color(0xFF13866D),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
