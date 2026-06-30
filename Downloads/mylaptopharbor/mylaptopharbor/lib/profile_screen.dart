import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'package:mylaptopharbor/account_settings_screen.dart';
import 'package:mylaptopharbor/feeback_screen.dart';
import 'package:mylaptopharbor/home_screen.dart';
import 'package:mylaptopharbor/loginscreen.dart';
import 'package:mylaptopharbor/ordersreeen.dart';
import 'package:mylaptopharbor/wishlistscreen.dart';

class UserScreen extends StatefulWidget {
  UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  Uint8List? selectedImage;
  final String cloudName = 'don1e4hj5';
  final String uploadPreset = 'flutter_upload';
  final ImagePicker _picker = ImagePicker();

  Future<void> pickAndUploadImage() async {
    // Gallery se image pick karein
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final bytes = await image.readAsBytes();

    setState(() {
      selectedImage = bytes;
    });

    final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
    var request = http.MultipartRequest('POST', url);
    request.fields['upload_preset'] = uploadPreset;
    request.files.add(http.MultipartFile.fromBytes('file', bytes, filename: 'profile.jpg'));

    var response = await request.send();
    var responseData = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final decode = json.decode(responseData);
      final imageUrl = decode['secure_url'];

      final user = FirebaseAuth.instance.currentUser;
      await user?.updatePhotoURL(imageUrl);
      await user?.reload();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .set({'photoURL': imageUrl}, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Profile Image Updated")),
        );
      }
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Log Out", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to log out?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => LoginScreen()), (route) => false);
              }
            },
            child: Text("Log Out", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final size = MediaQuery.of(context).size;
    final double paddingValue = size.width * 0.05;

    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Homescreen())),
        ),
        title: Text("Profile", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: size.width * 0.05)),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          String name = "User Name";
          String? photoUrl = user?.photoURL;
          if (snapshot.hasData && snapshot.data!.exists) {
            var data = snapshot.data!.data() as Map<String, dynamic>;
            name = data['username'] ?? data['name'] ?? "User Name";
            photoUrl = data['photoURL'] ?? photoUrl;
          }
          return SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: size.height * 0.04),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30))),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.indigo.shade50, width: 5)),
                            child: CircleAvatar(
                              radius: size.width * 0.12,
                              backgroundColor: Color(0xFFE8EAF6),
                              backgroundImage: selectedImage != null ? MemoryImage(selectedImage!) : (photoUrl != null ? NetworkImage(photoUrl) : null),
                              child: selectedImage == null && photoUrl == null ? Icon(Icons.person, size: size.width * 0.12, color: Color(0xFF1A237E)) : null,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: pickAndUploadImage,
                              child: Container(
                                padding: EdgeInsets.all(6),
                                decoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                                child: Icon(Icons.edit, color: Colors.white, size: size.width * 0.04),
                              ),
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: 15),
                      Text(name, style: TextStyle(fontSize: size.width * 0.06, fontWeight: FontWeight.bold)),
                      SizedBox(height: 5),
                      Text(user?.email ?? "User Email", style: TextStyle(color: Colors.grey.shade600, fontSize: size.width * 0.035)),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: paddingValue),
                  child: Column(
                    children: [
                      ProfileMenuItem(text: "Account Settings", icon: Icons.person_outline_rounded, iconColor: Colors.blue, press: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AccountSettingsScreen()))),
                      ProfileMenuItem(text: "My Orders", icon: Icons.shopping_bag_outlined, iconColor: Colors.indigo, press: () => Navigator.push(context, MaterialPageRoute(builder: (context) => OrderHistoryScreen()))),
                      ProfileMenuItem(text: "Wishlist", icon: Icons.favorite_border_rounded, iconColor: Colors.redAccent, press: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WishlistScreen()))),
                      ProfileMenuItem(text: "Feedback & Support", icon: Icons.chat_bubble_outline_rounded, iconColor: Colors.orange, press: () => Navigator.push(context, MaterialPageRoute(builder: (context) => FeedbackScreen()))),
                      Divider(height: 40, thickness: 1, indent: 10, endIndent: 10),
                      ProfileMenuItem(text: "Log Out", icon: Icons.logout_rounded, iconColor: Colors.red, press: () => _showLogoutDialog(context)),
                    ],
                  ),
                ),
                SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ProfileMenuItem extends StatelessWidget {
  ProfileMenuItem({Key? key, required this.text, required this.icon, required this.iconColor, this.press}) : super(key: key);
  final String text;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? press;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      margin: EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: press,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: EdgeInsets.all(size.width * 0.04),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
          child: Row(
            children: [
              Container(height: size.width * 0.1, width: size.width * 0.1, decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: iconColor, size: size.width * 0.05)),
              SizedBox(width: 20),
              Expanded(child: Text(text, style: TextStyle(fontSize: size.width * 0.04, fontWeight: FontWeight.w600))),
              Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}