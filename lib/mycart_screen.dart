import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mylaptopharbor/checkoutscreen.dart';
import 'package:mylaptopharbor/home_screen.dart';

class MyCartScreen extends StatefulWidget {
  const MyCartScreen({super.key});

  @override
  State<MyCartScreen> createState() => _MyCartScreenState();
}

class _MyCartScreenState extends State<MyCartScreen> {
  final String uid = FirebaseAuth.instance.currentUser?.uid ?? "";

  void _showDeleteDialog(String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Remove Item"),
        content: Text("Are you sure you want to remove this item?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          TextButton(
            onPressed: () {
              FirebaseFirestore.instance.collection('cart').doc(docId).delete();
              Navigator.pop(context);
            },
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }


  void _updateQuantity(String docId, String productId, int qty, double unitPrice, int maxLimit, bool increment) async {
    if (productId.isEmpty) return;

    final cartRef = FirebaseFirestore.instance.collection('cart').doc(docId);
    final productRef = FirebaseFirestore.instance.collection('Products').doc(productId);

    final productSnap = await productRef.get();
    int productStock = 0;
    if (productSnap.exists) {
      productStock = int.tryParse(productSnap.data()?['quantity'].toString() ?? "0") ?? 0;
    }

    int newQty = increment ? qty + 1 : qty - 1;


    if (!increment && newQty < 1) return;
    int maxIncrement = qty + productStock;

    if (increment && newQty > maxIncrement) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Sorry! Available stock: $maxIncrement items.")));
      return;
    }

    if (increment && productStock < 1) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Stock not available.")));
      return;
    }


    await cartRef.update({
      'selectedQuantity': newQty,
      'TotalPrice': unitPrice * newQty,
    });


    await productRef.update({
      'quantity': (increment ? productStock - 1 : productStock + 1).toString()
    });
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;
    final Color primaryBlue = Color(0xFF1A3B8E);

    return Scaffold(
      backgroundColor: Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => Homescreen())),
          child: Icon(Icons.arrow_back_ios, color: Colors.black, size: w * 0.05),
        ),
        title: Text("My Cart",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: w * 0.05)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize:  Size.fromHeight(1.0),
          child: Container(color: Colors.grey.shade300, height: w * 0.014),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('cart').where('userId', isEqualTo: uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return Center(child: Text("Your cart is empty"));

          final cartDocs = snapshot.data!.docs;
          double subtotal = 0;
          for (var doc in cartDocs) {
            subtotal += (doc.data() as Map<String, dynamic>)['TotalPrice']?.toDouble() ?? 0.0;
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: cartDocs.length,
                  padding: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: h * 0.02),
                  itemBuilder: (context, index) {
                    var doc = cartDocs[index];
                    var item = doc.data() as Map<String, dynamic>;
                    int qty = item['selectedQuantity'] ?? 1;
                    double unitPrice = (item['UnitPrice'] ?? 0.0).toDouble();
                    double itemTotal = (item['TotalPrice'] ?? 0.0).toDouble();
                    int maxLimit = int.tryParse(item['maxLimit']?.toString() ?? "5") ?? 5;

                    final productId = item['productId'] ?? "";
                    final productName = item['ProductName'] ?? "No Name";
                    final productImg = item['ProductImg'] ?? "";

                    return Container(
                      margin: EdgeInsets.only(bottom: h * 0.02),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                      child: Row(
                        children: [
                          Container(
                            width: w * 0.2,
                            height: w * 0.2,
                            decoration: BoxDecoration(color: Color(0xFFF1F1F1), borderRadius: BorderRadius.circular(12)),
                            child: productImg != "" ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(productImg, fit: BoxFit.cover)) : Icon(Icons.laptop_mac, size: w * 0.1, color: primaryBlue),
                          ),
                          SizedBox(width: w * 0.04),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(productName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.04)),
                                Text(item['ProductDescription'] ?? "No Description", maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey, fontSize: w * 0.03)),
                                SizedBox(height: h * 0.01),
                                Text("Rs. ${itemTotal.toStringAsFixed(0)}", style: TextStyle(fontWeight: FontWeight.bold, color: primaryBlue, fontSize: w * 0.045)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              GestureDetector(onTap: () => _showDeleteDialog(doc.id), child: Icon(Icons.delete_outline, color: Colors.red, size: w * 0.06)),
                              SizedBox(height: h * 0.015),
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => _updateQuantity(doc.id, productId, qty, unitPrice, maxLimit, false),
                                    child: Container(decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(5)), child: Icon(Icons.remove, size: w * 0.07)),
                                  ),
                                  Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text("$qty", style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.035))),
                                  GestureDetector(
                                    onTap: () => _updateQuantity(doc.id, productId, qty, unitPrice, maxLimit, true),
                                    child: Container(decoration: BoxDecoration(color: primaryBlue, borderRadius: BorderRadius.circular(5)), child: Icon(Icons.add, size: w * 0.07, color: Colors.white)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: EdgeInsets.all(w * 0.06),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30)), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
                child: Column(
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Subtotal", style: TextStyle(fontSize: w * 0.045)), Text("Rs. ${subtotal.toStringAsFixed(0)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.045))]),
                    Divider(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          if (snapshot.data!.docs.isNotEmpty) {
                            var firstItem = snapshot.data!.docs[0].data() as Map<String, dynamic>;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CheckoutPage(
                                  cartTotal: subtotal.toString(),
                                  productName: firstItem['ProductName'] ?? "Multiple Items",
                                  productImg: firstItem['ProductImg'] ?? "",
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: primaryBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                        child: Text("Proceed to Checkout", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}