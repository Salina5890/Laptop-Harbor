// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:mylaptopharbor/admin/customerscreen.dart';
import 'package:mylaptopharbor/admin/dashboardscreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:mylaptopharbor/admin/ordercard.dart';
import 'package:mylaptopharbor/admin/productscreeen.dart';

Stream<List<Map<String, dynamic>>> fetchOrders() {
  return FirebaseFirestore.instance.collection('orders').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      return {
        'id': doc.id,
        ...data,
      };
    }).toList();
  });
}

class Orderscreen extends StatelessWidget {
  const Orderscreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Orders', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Color(0xFF1E3A8A),
        iconTheme: IconThemeData(color: Colors.white),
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
            ListTile(
                leading: Icon(Icons.dashboard, color: Color(0xFF1E3A8A)),
                title: Text('Dashboard'),
                onTap: () => Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (context) => AdminDashboardScreen()))),
            ListTile(
                leading: Icon(Icons.laptop_mac, color: Color(0xFF1E3A8A)),
                title: Text('Manage Products'),
                onTap: () => Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (context) => Productscreen()))),
            ListTile(
                leading: Icon(Icons.receipt_long, color: Color(0xFF1E3A8A)),
                title: Text('Manage Orders')),
            ListTile(
                leading: Icon(Icons.group, color: Color(0xFF1E3A8A)),
                title: Text('Manage Users'),
                onTap: () => Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (context) => CustomerScreen()))),


          ],
        ),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: fetchOrders(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          var orders = snapshot.data!;
          int pendingCount = orders.where((o) => o['status'] == 'Pending').length;
          int processingCount = orders.where((o) => o['status'] == 'Processing').length;
          int deliveredCount = orders.where((o) => o['status'] == 'Delivered').length;
          int cancelledCount = orders.where((o) => o['status'] == 'Cancelled').length;

          return SingleChildScrollView(
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                     Ordercard(icon: Icons.bar_chart, title: 'Total', count: '${orders.length}', color: Colors.blue),
                      Ordercard(icon: Icons.pending_actions, title: 'Pending', count: '$pendingCount', color: Colors.orange),
                      Ordercard(icon: Icons.autorenew, title: 'Processing', count: '$processingCount', color: Colors.purple),
                      Ordercard(icon: Icons.check_circle_outline, title: 'Delivered', count: '$deliveredCount', color: Colors.green),
                      Ordercard(icon: Icons.check_circle_outline, title: 'Cancelled', count: '$cancelledCount', color: Colors.green),
                    ],
                  ),
                ),


                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    var order = orders[index];
                    String formattedDate = "N/A";
                    if (order['timestamp'] is Timestamp) {
                      formattedDate = DateFormat('MMM dd, yyyy').format((order['timestamp'] as Timestamp).toDate());
                    }

                    String status = (order['status'] ?? "Pending").toString();
                    Color statusColor = status.toLowerCase() == 'pending' ? Colors.orange :
                    status.toLowerCase() == 'processing' ? Colors.blue :
                    status.toLowerCase() == 'delivered' ? Colors.green : Colors.red;

                    return InkWell(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => OrderDetailScreen(orderData: order),
                        );
                      },
                      child: Container(
                        height: 120,
                        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.grey.shade300),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4))],
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: EdgeInsets.all(8.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(order['ProductImg'] ?? '', width: 100, height: 100, fit: BoxFit.cover),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(child: Text(order['orderId'] ?? "", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                                        Text(status.toUpperCase(), style: TextStyle(color: statusColor, fontWeight: FontWeight.bold))
                                      ],
                                    ),
                                    Text(order['customerName'] ?? "", style: TextStyle(color: Colors.black, fontSize: 16)),
                                    SizedBox(height: 5),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(formattedDate, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
                                        Text("\$${order['totalPrice'] ?? 0}", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1E3A8A),
        unselectedItemColor: Colors.grey,
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AdminDashboardScreen()));
          if (index == 1) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Productscreen()));
          if (index == 2) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Orderscreen()));
          if (index == 3) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CustomerScreen()));
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.laptop_mac), label: 'Products'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Users'),
        ],
      ),
    );
  }
}


class OrderDetailScreen extends StatefulWidget {
  final Map<String, dynamic> orderData;
  const OrderDetailScreen({super.key, required this.orderData});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late String currentStatus;

  @override
  void initState() {
    super.initState();
    currentStatus = widget.orderData['status'] ?? 'Pending';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 30),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text("Order Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(widget.orderData['orderId'] ?? "", style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold))
                ]),
                IconButton(icon: Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            SizedBox(height: 20),
            Text("CUSTOMER INFO", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(radius: 25, backgroundImage: NetworkImage(widget.orderData['ProductImg'] ?? '')),
                      SizedBox(width: 15),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(widget.orderData['customerName'] ?? "", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ])
                    ],
                  ),
                  SizedBox(height: 15),
                  Row(children: [Icon(Icons.phone, size: 16, color: Colors.indigo), SizedBox(width: 5), Text(widget.orderData['phone'] ?? "")]),
                  Row(children: [Icon(Icons.location_on, size: 16, color: Colors.indigo), SizedBox(width: 5), Text(widget.orderData['address'] ?? "")]),
                ],
              ),
            ),
            SizedBox(height: 20),
            Text("ORDERED PRODUCTS", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(widget.orderData['productName'] ?? "", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text("\$${widget.orderData['totalPrice'] ?? 0}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
                ],
              ),
            ),
            SizedBox(height: 20),
            Text('Summary'),
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text("Total Amount"),
                Text("\$${widget.orderData['totalPrice'] ?? 0}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
              ]),
            ),
            SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: currentStatus,
              decoration: InputDecoration(labelText: "Update Status", border: OutlineInputBorder()),
              items: ['Pending', 'Processing', 'Delivered','Cancelled'].map((status) => DropdownMenuItem(value: status, child: Text(status))).toList(),
              onChanged: (val) => setState(() => currentStatus = val!),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance.collection('orders').doc(widget.orderData['id']).update({'status': currentStatus});
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, minimumSize: Size(double.infinity, 50)),
              child: Text("Save & Update", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}