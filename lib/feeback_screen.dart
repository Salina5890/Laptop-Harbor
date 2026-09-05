import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  int _selectedEmoji = 2;
  final List<String> _emojis = ["😞", "😐", "😊", "😍", "🤩"];
  final List<String> _labels = ["Bad", "Neutral", "Good", "Loved it", "Excellent"];
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitFeedback() async {
    if (_controller.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please write some feedback")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      String username = "User";
      if (user != null) {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists) {
          username = doc.data()?['username'] ?? "User";
        }
      }

      await FirebaseFirestore.instance.collection('feedbacks').add({
        'userId': user?.uid ?? "Anonymous",
        'username': username,
        'userEmail': user?.email ?? "No Email",
        'ratingLabel': _labels[_selectedEmoji],
        'emoji': _emojis[_selectedEmoji],
        'description': _controller.text,
        'timestamp': FieldValue.serverTimestamp(),
        'status': "New",
        'response': "",
        'responseTimestamp': null,
      });

      setState(() => _isLoading = false);
      _controller.clear();
      _showSuccessDialog();
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Icon(Icons.check_circle, color: Colors.green, size: 60),
        content: Text(
          "Feedback Submitted Successfully!",
          textAlign: TextAlign.center,
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "OK",
                style: TextStyle(
                  color: Color(0xFF1A237E),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      case 'resolved':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FD),
      appBar: AppBar(
        title: Text(
          "Feedback",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji Rating
            Text("How was your experience?", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(5, (index) => GestureDetector(
                onTap: () => setState(() => _selectedEmoji = index),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _selectedEmoji == index ? Color(0xFF1A237E).withOpacity(0.1) : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Text(_emojis[index], style: TextStyle(fontSize: 32)),
                    ),
                    SizedBox(height: 5),
                    Text(_labels[index], style: TextStyle(fontSize: 12, color: _selectedEmoji == index ? Color(0xFF1A237E) : Colors.grey)),
                  ],
                ),
              )),
            ),
            SizedBox(height: 30),

            // Feedback Text
            Text("Describe your inquiry or issue", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 15),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
              ),
              child: TextField(
                controller: _controller,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: "Write your feedback here...",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(20),
                ),
              ),
            ),
            SizedBox(height: 40),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1A237E),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: _isLoading ? null : _submitFeedback,
                child: _isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text("Submit Feedback", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            SizedBox(height: 20),
            Divider(thickness: 1),
            SizedBox(height: 10),
            Text("Admin Responses", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.indigo)),
            SizedBox(height: 10),

            // Admin Responses List
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('feedbacks')
                  .where('userId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
                  return Center(child: Text("No admin responses yet."));

                final docs = snapshot.data!.docs;
                final respondedDocs = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final response = data['response'] ?? "";
                  return response.toString().trim().isNotEmpty;
                }).toList();

                if (respondedDocs.isEmpty)
                  return Center(child: Text("No admin responses yet."));

                respondedDocs.sort((a, b) {
                  final dataA = a.data() as Map<String, dynamic>;
                  final dataB = b.data() as Map<String, dynamic>;
                  Timestamp? t1 = dataA['timestamp'];
                  Timestamp? t2 = dataB['timestamp'];
                  if (t1 == null) return -1;
                  if (t2 == null) return 1;
                  return t2.compareTo(t1);
                });

                return ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: respondedDocs.length,
                  itemBuilder: (context, index) {
                    final data = respondedDocs[index].data() as Map<String, dynamic>;
                    final currentStatus = data['status'] ?? "New";

                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        padding: EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Your Feedback:", style: TextStyle(fontWeight: FontWeight.bold)),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(currentStatus).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    currentStatus.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: _getStatusColor(currentStatus),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 5),
                            Text(data['description'] ?? ""),
                            SizedBox(height: 15),
                            Text("Admin Response:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
                            SizedBox(height: 5),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                  color: Colors.indigo.shade50,
                                  borderRadius: BorderRadius.circular(8)
                              ),
                              child: Text(
                                data['response'] ?? "No response yet",
                                style: TextStyle(
                                    color: Colors.indigo,
                                    fontWeight: FontWeight.w500
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}