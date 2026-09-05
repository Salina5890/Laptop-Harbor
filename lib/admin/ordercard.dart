import 'package:flutter/material.dart';

class Ordercard extends StatelessWidget {

  final IconData icon;
  final String title;
  final String count;
  final Color color;


  const Ordercard({
    super.key,
    required this.icon,
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:  EdgeInsets.all(10.0),
      child: Container(
        height: 150,
        width: 150,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 10,
              offset:  Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
             SizedBox(height: 10),
            Text(title, style:  TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(count, style:  TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}