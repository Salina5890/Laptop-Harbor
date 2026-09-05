import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mylaptopharbor/home_screen.dart';

class OrderModel {
  final String id;
  final String productName;
  final String imageUrl;
  final double price;
  final String orderDate;
  final String status;

  OrderModel({
    required this.id,
    required this.productName,
    required this.imageUrl,
    required this.price,
    required this.orderDate,
    required this.status,
  });
}

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  String _selectedStatus = 'All';
  final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Delivered': return Color(0xFF22C55E);
      case 'Processing': return Color(0xFFF59E0B);
      case 'Pending': return Colors.blue;
      case 'Cancelled': return  Color(0xFFEF4444);
      default: return  Color(0xFF9CA3AF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor:  Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('My order',
            style: TextStyle(color:  Color(0xFF1F2937), fontWeight: FontWeight.bold, fontSize: w * 0.05)),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color:  Color(0xFF1F2937), size: w * 0.05),
          onPressed: () {
           Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Homescreen(),));
          },
        ),
        bottom: PreferredSize(
          preferredSize:  Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey.shade300,
            height: w * 0.014,
          ),
        ),
      ),
      body: currentUserId.isEmpty
          ?  Center(child: Text("Please login to see orders"))
          : Column(
        children: [
          SizedBox(height: h * 0.02),
          _buildStatusTabs(w, h),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .where('userId', isEqualTo: currentUserId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return  Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }

                List<OrderModel> orders = snapshot.data!.docs.map((doc) {
                  Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                  String dateStr = "Recent";
                  if (data['timestamp'] != null) {
                    DateTime dt = (data['timestamp'] as Timestamp).toDate();
                    dateStr = "${dt.day}/${dt.month}/${dt.year}";
                  }

                  return OrderModel(
                    id: data['orderId'] ?? doc.id.substring(0, 5).toUpperCase(),
                    productName: data['productName'] ?? data['ProductName'] ?? "Unknown",
                    imageUrl: data['ProductImg'] ?? data['productImg'] ?? "",
                    price: double.tryParse(data['totalPrice']?.toString() ?? "0") ?? 0.0,
                    orderDate: dateStr,
                    status: data['status'] ?? "Pending",
                  );
                }).toList();

                List<OrderModel> filtered = _selectedStatus == 'All'
                    ? orders
                    : orders.where((o) => o.status == _selectedStatus).toList();

                if (filtered.isEmpty) return _buildEmptyState();

                return GridView.builder(
                  padding: EdgeInsets.all(w * 0.04),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: w > 700 ? 2 : 1,
                    childAspectRatio: w > 400 ? 2.8 : 2.2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) => _buildOrderCard(filtered[index], w, h),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTabs(double w, double h) {
    final tabs = ['All', 'Pending', 'Processing', 'Delivered', 'Cancelled'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: w * 0.04),
      child: Row(
        children: tabs.map((tab) {
          final isSelected = _selectedStatus == tab;
          return Padding(
            padding: EdgeInsets.only(right: w * 0.03),
            child: GestureDetector(
              onTap: () => setState(() => _selectedStatus = tab),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: w * 0.04, vertical: h * 0.01),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.indigo : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: isSelected ? null : Border.all(color:  Color(0xFFE5E7EB)),
                ),
                child: Text(tab,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.indigo,
                        fontSize: w * 0.035)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order, double w, double h) {
    return Container(
      padding: EdgeInsets.all(w * 0.03),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: w * 0.2,
            height: w * 0.2,
            decoration: BoxDecoration(
                color:  Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(10)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                order.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Icon(Icons.laptop, color: Colors.grey, size: w * 0.08),
              ),
            ),
          ),
          SizedBox(width: w * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('#${order.id}',
                    style: TextStyle(fontSize: w * 0.025, color: Colors.grey, fontWeight: FontWeight.bold)),
                Text(order.productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.038)),
                Text(order.orderDate,
                    style: TextStyle(fontSize: w * 0.03, color: Colors.grey)),
                SizedBox(height: h * 0.005),
                Text('Rs. ${order.price.toStringAsFixed(0)}',
                    style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: w * 0.035)),
              ],
            ),
          ),
          _buildStatusBadge(order.status, w),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, double w) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: w * 0.02, vertical: 4),
      decoration: BoxDecoration(
          color: _getStatusColor(status).withOpacity(0.1),
          borderRadius: BorderRadius.circular(6)),
      child: Text(status,
          style: TextStyle(fontSize: w * 0.025, fontWeight: FontWeight.bold, color: _getStatusColor(status))),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
        child: Text("No Orders Found",
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)));
  }
}