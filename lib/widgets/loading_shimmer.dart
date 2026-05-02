// lib/widgets/loading_shimmer.dart

import 'package:flutter/material.dart';

class LoadingShimmer extends StatefulWidget {
  const LoadingShimmer({super.key});

  @override
  State<LoadingShimmer> createState() => _LoadingShimmerState();
}

class _LoadingShimmerState extends State<LoadingShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 0.7).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4A90E2), Color(0xFF87CEEB)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 60),
                _shimmerBox(200, 30),
                const SizedBox(height: 12),
                _shimmerBox(140, 20),
                const SizedBox(height: 24),
                _shimmerBox(100, 100, radius: 50),
                const SizedBox(height: 20),
                _shimmerBox(120, 70),
                const SizedBox(height: 12),
                _shimmerBox(160, 24),
                const SizedBox(height: 40),
                _shimmerContainer(height: 120),
                const SizedBox(height: 16),
                _shimmerContainer(height: 200),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _shimmerBox(double width, double height, {double radius = 8}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(_animation.value),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  Widget _shimmerContainer({required double height}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(_animation.value * 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
