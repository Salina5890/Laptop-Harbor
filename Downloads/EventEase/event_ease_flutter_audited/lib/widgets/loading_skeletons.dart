import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../app/theme/app_colors.dart';


Widget _pulseBlock({double? width, double? height, BorderRadius? radius, Color color = AppColors.stone200}) {
  return Container(
    width: width,
    height: height,
    decoration: BoxDecoration(color: color, borderRadius: radius ?? BorderRadius.circular(6)),
  ).animate(onPlay: (c) => c.repeat(reverse: true)).fadeOut(duration: 900.ms, begin: 1, curve: Curves.easeInOut);
}

class EventCardSkeleton extends StatelessWidget {
  const EventCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.stone200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _pulseBlock(height: 176),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  _pulseBlock(width: 80, height: 14, radius: BorderRadius.circular(999)),
                  _pulseBlock(width: 48, height: 14, radius: BorderRadius.circular(999)),
                ]),
                const SizedBox(height: 10),
                _pulseBlock(width: 200, height: 18),
                const SizedBox(height: 8),
                _pulseBlock(width: 120, height: 12),
                const SizedBox(height: 10),
                _pulseBlock(height: 8, radius: BorderRadius.circular(999)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ListItemSkeleton extends StatelessWidget {
  const ListItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)),
      child: Row(
        children: [
          _pulseBlock(width: 56, height: 56, radius: BorderRadius.circular(14)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _pulseBlock(width: double.infinity, height: 14),
                const SizedBox(height: 8),
                _pulseBlock(width: 90, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
