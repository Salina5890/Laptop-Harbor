import 'package:flutter/material.dart';

class Brandscreen extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const Brandscreen({
    required this.title,
    required this.isSelected,
    required this.onTap,
    super.key
  });

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: h * 0.5,
        padding: EdgeInsets.symmetric(horizontal: w * 0.04),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Colors.indigo : Colors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
              color: isSelected ? Colors.indigo : Colors.grey.shade300,
              width: 1
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: (w * 0.035).clamp(12.0, 16.0),

            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}