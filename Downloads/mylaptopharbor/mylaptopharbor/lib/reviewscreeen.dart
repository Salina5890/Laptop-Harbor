import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

class Reviewscreen extends StatefulWidget {
  final String productName;

  Reviewscreen({required this.productName});

  @override
  _ReviewscreenState createState() => _ReviewscreenState();
}

class _ReviewscreenState extends State<Reviewscreen> {
  final TextEditingController _commentController = TextEditingController();
  double _selectedRating = 0.0;

  Future<void> addReview() async {
    final user = FirebaseAuth.instance.currentUser;


    if (_selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please select a rating star!")),
      );
      return;
    }


    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please write a comment!")),
      );
      return;
    }


    if (RegExp(r'[0-9]').hasMatch(_commentController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Numbers are not allowed in comments!")),
      );
      return;
    }

    try {
      String nameToShow = "User";
      if (user?.displayName != null && user!.displayName!.isNotEmpty) {
        nameToShow = user.displayName!;
      } else if (user?.email != null) {
        nameToShow = user!.email!.split('@')[0];
      }

      await FirebaseFirestore.instance.collection('Review').add({
        'productName': widget.productName,
        'userName': nameToShow,
        'rating': _selectedRating,
        'comment': _commentController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Something went wrong. Please try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Write Review"),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black),
        titleTextStyle: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Text("Tap to Rate:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedRating = index + 1.0;
                    });
                  },
                  child: Icon(
                    index < _selectedRating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 45,
                  ),
                );
              }),
            ),
            SizedBox(height: 30),
            TextField(
              controller: _commentController,
              maxLines: 4,

              decoration: InputDecoration(
                hintText: "Share your experience (Numbers not allowed)...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Color(0xFF1D35A6), width: 2),
                ),
              ),
            ),
            SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1D35A6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: addReview,
                child: Text("SUBMIT REVIEW", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}