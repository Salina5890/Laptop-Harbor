import 'package:flutter/material.dart';

class SpecificationScreen extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  SpecificationScreen(
      this.icon,
      this.title,
      this.subtitle,
      {super.key});

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;

    return Container(
      width: w * 0.28,
      padding: EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            // withOpacity ko withValues se badal diya
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: Colors.blueAccent,
            size: w * 0.07,
          ),
          SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: w * 0.032,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: w * 0.026,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}