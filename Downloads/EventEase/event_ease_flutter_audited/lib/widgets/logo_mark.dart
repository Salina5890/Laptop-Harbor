import 'package:flutter/material.dart';

enum LogoSize { sm, md, lg, xl }

enum LogoVariant { creamOnGreen, greenOnCream, white }


class LogoMark extends StatelessWidget {
  final LogoSize size;
  final LogoVariant variant;

  const LogoMark({super.key, this.size = LogoSize.md, this.variant = LogoVariant.greenOnCream});

  double get _box => switch (size) {
        LogoSize.sm => 24,
        LogoSize.md => 36,
        LogoSize.lg => 56,
        LogoSize.xl => 80,
      };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _box,
      height: _box,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_box * 0.24),
        child: Image.asset(
          'assets/images/logo_placeholder.png',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => _fallback(),
        ),
      ),
    );
  }

  Widget _fallback() {
    final base = switch (variant) {
      LogoVariant.creamOnGreen => const Color(0xFFF6F3EA),
      LogoVariant.white => Colors.white,
      LogoVariant.greenOnCream => const Color(0xFF163327),
    };
    return Container(
      color: const Color(0xFF163327),
      alignment: Alignment.center,
      child: Text(
        'E',
        style: TextStyle(color: base, fontWeight: FontWeight.w800, fontSize: _box * 0.5),
      ),
    );
  }
}
