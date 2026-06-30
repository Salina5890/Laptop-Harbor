import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mylaptopharbor/admin/addptoduct.dart';
import 'package:mylaptopharbor/admin/customerscreen.dart';
import 'package:mylaptopharbor/admin/orderscreen.dart';
import 'package:mylaptopharbor/admin/productscreeen.dart';
import 'package:mylaptopharbor/loginscreen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int totalUsers = 0, totalProducts = 0, pendingOrders = 0, totalOrders = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final users = await FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'user').get();
    final products = await FirebaseFirestore.instance.collection('Products').get();
    final pending = await FirebaseFirestore.instance.collection('orders').where('status', isEqualTo: 'Pending').get();
    final orders = await FirebaseFirestore.instance.collection('orders').get();

    if (mounted) {
      setState(() {
        totalUsers = users.size;
        totalProducts = products.size;
        pendingOrders = pending.size;
        totalOrders = orders.size;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  Color(0xFFF3F4F6),
      appBar: AppBar(
        title:  Text("LaptopHarbor", style: TextStyle(color: Colors.white)),
        backgroundColor:  Color(0xFF1E3A8A),
        iconTheme:  IconThemeData(color: Colors.white),
      ),
      drawer: Drawer(
        child: Column(
          children: [
             UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1E3A8A)),
              accountName: Text("LaptopHarbor"),
              accountEmail: Text("Admin Panel"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.admin_panel_settings, size: 30, color: Color(0xFF1E3A8A)),
              ),
            ),
            ListTile(leading:  Icon(Icons.dashboard), title:  Text('Dashboard'), onTap: () => Navigator.pop(context)),
            ListTile(leading:  Icon(Icons.laptop_mac), title:  Text('Manage Products'), onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Productscreen()))),
            ListTile(leading:  Icon(Icons.receipt_long), title:  Text('Manage Orders'), onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Orderscreen()))),
            ListTile(leading:  Icon(Icons.group), title:  Text('Manage Users'), onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => CustomerScreen()))),
             Divider(),
            ListTile(
              leading:  Icon(Icons.logout, color: Colors.red),
              title:  Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title:  Text("Logout Confirmation"),
                    content:  Text("Are you sure you want to logout?"),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
                      TextButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          await FirebaseAuth.instance.signOut();
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen()));
                        },
                        child:  Text("Logout", style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: isLoading
          ?  Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding:  EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text("Admin Dashboard", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
             Padding(padding: EdgeInsets.only(top: 4, bottom: 20), child: Text("Welcome Back, Admin!", style: TextStyle(fontSize: 16, color: Colors.grey))),
            GridView(
              shrinkWrap: true,
              physics:  NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.2,
              ),
              children: [
                Container(padding:  EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.laptop, color: Colors.blue), const Spacer(), const Text("Products"), Text("$totalProducts", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))])),
                Container(padding:  EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.shopping_bag, color: Colors.purple), const Spacer(), const Text("Orders"), Text("$totalOrders", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))])),
                Container(padding: EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.hourglass_top, color: Colors.orange), const Spacer(), const Text("Pending"), Text("$pendingOrders", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))])),
                Container(padding:  EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.people, color: Colors.teal), const Spacer(), const Text("Users"), Text("$totalUsers", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))])),
              ],
            ),
             SizedBox(height: 24),
             Text("Quick Management", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
             SizedBox(height: 12),
            GridView(
              shrinkWrap: true,
              physics:  NeverScrollableScrollPhysics(),
              gridDelegate:  SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.5,
              ),
              children: [
                InkWell(onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Productscreen())), child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child:  Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.edit), SizedBox(width: 8), Text("Products")]))),
                InkWell(onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Orderscreen())), child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child:  Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.receipt_long), SizedBox(width: 8), Text("Orders")]))),
                InkWell(onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CustomerScreen())), child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child:  Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.people), SizedBox(width: 8), Text("Users")]))),
                InkWell(onTap: () {Navigator.push(context, MaterialPageRoute(builder: (context) => AddProductScreen(),));}, child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.analytics), SizedBox(width: 8), Text("Add Product")]))),
              ],
            ),
             SizedBox(height: 24),
             Text("Recent Orders", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
             SizedBox(height: 12),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('orders').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                var docs = snapshot.data!.docs;
                return ListView.builder(
                  shrinkWrap: true,
                  physics:  NeverScrollableScrollPhysics(),
                  itemCount: docs.length > 3 ? 3 : docs.length,
                  itemBuilder: (context, i) {
                    var data = docs[i].data() as Map<String, dynamic>;
                    String status = (data['status'] ?? "Pending").toString();
                    Color statusColor = status.toLowerCase() == 'pending' ? Colors.orange : (status.toLowerCase() == 'processing' ? Colors.blue : (status.toLowerCase() == 'delivered' ? Colors.green : Colors.red));
                    return Container(
                      margin:  EdgeInsets.only(bottom: 10),
                      padding:  EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [Text("${data['orderId'] ?? 'No ID'}", style:  TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), const Spacer(), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: statusColor.withOpacity(0.2), borderRadius: BorderRadius.circular(5)), child: Text(status.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold)))]),
                           SizedBox(height: 5), Text("${data['customerName'] ?? 'Guest'}", style:  TextStyle(color: Colors.black, fontSize: 18)),
                           SizedBox(height: 5), Text("\$${data['totalPrice'] ?? '0'} | ${data['productName'] ?? 'No Name'}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                        ],
                      ),
                    );
                  },
                );
              },
            )
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor:  Color(0xFF1E3A8A),
        unselectedItemColor: Colors.grey,
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AdminDashboardScreen()));
          if (index == 1) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Productscreen()));
          if (index == 2) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Orderscreen()));
          if (index == 3) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CustomerScreen()));
        },
        items:  [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.laptop_mac), label: 'Products'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Users'),
        ],
      ),
    );
  }
}