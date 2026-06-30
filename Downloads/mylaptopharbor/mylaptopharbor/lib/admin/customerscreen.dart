// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mylaptopharbor/admin/dashboardscreen.dart';
import 'package:mylaptopharbor/admin/orderscreen.dart';
import 'package:mylaptopharbor/admin/productscreeen.dart';

class CustomerScreen extends StatefulWidget {
  CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  String selectedFilter = "All";

  void _showAction(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF1E3A8A),
        duration: Duration(seconds: 1),
      ),
    );
  }


  Future<void> _deleteFeedback(String feedbackId) async {
    await FirebaseFirestore.instance
        .collection('feedbacks')
        .doc(feedbackId)
        .delete();

    _showAction("Feedback deleted");
  }

  Stream<List<Map<String, dynamic>>> fetchFeedbacks() {
    return FirebaseFirestore.instance.collection('feedbacks').snapshots().map(
          (snapshot) => snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        };
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Color(0xFF1E3A8A),
        elevation: 1,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          "Customer Support",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      drawer: _buildDrawer(),
      body: Column(
        children: [
          SizedBox(height: 10),
          _buildFilterTabs(),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: fetchFeedbacks(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                final feedbacks = snapshot.data!;
                final filtered = selectedFilter == "All"
                    ? feedbacks
                    : feedbacks
                    .where((f) =>
                f['status'].toString().toLowerCase() ==
                    selectedFilter.toLowerCase())
                    .toList();

                return ListView(
                  padding: EdgeInsets.all(16),
                  children: [
                    for (var data in filtered)
                      _buildTicketCard(
                        data['id'],
                        data['username'] ?? "Unknown",
                        data['status'] ?? "New",
                        data['userEmail'] ?? "",
                        data['description'] ?? "",
                        data['response'],
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Color(0xFF1E3A8A)),
            accountName: Text("LaptopHarbor"),
            accountEmail: Text("Admin Panel"),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.admin_panel_settings,
                  size: 30, color: Color(0xFF1E3A8A)),
            ),
          ),
          ListTile(
            leading: Icon(Icons.dashboard),
            title: Text("Dashboard"),
            onTap: () {
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => AdminDashboardScreen()));
            },
          ),
          ListTile(
            leading: Icon(Icons.laptop),
            title: Text("Products"),
            onTap: () {
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => Productscreen()));
            },
          ),
          ListTile(
            leading: Icon(Icons.receipt),
            title: Text("Orders"),
            onTap: () {
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => Orderscreen()));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = ["All", "New", "Resolved"];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: tabs.map((tab) {
          bool isSelected = selectedFilter == tab;
          return Padding(
            padding: EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Text(tab),
              selected: isSelected,
              selectedColor: Color(0xFF1E3A8A),
              labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold),
              onSelected: (_) {
                setState(() {
                  selectedFilter = tab;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTicketCard(
      String feedbackId,
      String name,
      String status,
      String email,
      String description,
      String? response) {
    TextEditingController replyController = TextEditingController();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              children: [
                CircleAvatar(child: Icon(Icons.person)),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(email,
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),


                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: status == "Resolved"
                          ? Colors.green[100]
                          : Colors.orange[100],
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(status),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text("Delete Feedback"),
                        content: Text(
                            "Are you sure you want to delete this feedback?"),
                        actions: [
                          TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text("Cancel")),
                          TextButton(
                            onPressed: () async {
                              await _deleteFeedback(feedbackId);
                              Navigator.pop(context);
                            },
                            child:
                            Text("Delete", style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(description),
            if (response != null)
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text("Admin: $response",
                    style: TextStyle(color: Colors.green)),
              ),
            SizedBox(height: 10),


            TextField(
              controller: replyController,
              decoration: InputDecoration(
                hintText: "Type response...",
                suffixIcon: IconButton(
                  icon: Icon(Icons.send, color: Colors.green),
                  onPressed: () async {
                    if (replyController.text.isNotEmpty) {
                      await FirebaseFirestore.instance
                          .collection('feedbacks')
                          .doc(feedbackId)
                          .update({
                        'response': replyController.text,
                        'status': 'Resolved',
                        'responseTimestamp': FieldValue.serverTimestamp(),
                      });
                      _showAction("Response Sent");
                      replyController.clear();
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Color(0xFF1E3A8A),
      currentIndex: 3,
      onTap: (index) {
        if (index == 0) {
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => AdminDashboardScreen()));
        }
        if (index == 1) {
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => Productscreen()));
        }
        if (index == 2) {
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => Orderscreen()));
        }
      },
      items: [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Dashboard"),
        BottomNavigationBarItem(icon: Icon(Icons.laptop), label: "Products"),
        BottomNavigationBarItem(icon: Icon(Icons.receipt), label: "Orders"),
        BottomNavigationBarItem(icon: Icon(Icons.group), label: "Users"),
      ],
    );
  }
}