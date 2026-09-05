import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:mylaptopharbor/ordersreeen.dart';

class CheckoutPage extends StatefulWidget {
  final String cartTotal;
  final String productName;
  final String productImg;

  const CheckoutPage({
    super.key,
    required this.cartTotal,
    required this.productName,
    required this.productImg,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  String deliveryMethod = "Standard";
  String paymentMethod = "Card";

  bool isProcessing = false;
  bool isSubmitted = false;

  final Color primaryBlue = Color(0xFF1A237E);

  final TextEditingController name = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController address = TextEditingController();
  final TextEditingController card = TextEditingController();
  final TextEditingController expiry = TextEditingController();
  final TextEditingController cvv = TextEditingController();

  void _handleOrder() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isProcessing = true;
      });

      try {
        User? user = FirebaseAuth.instance.currentUser;
        String uid = user?.uid ?? "guest_user";

        String orderId = "LH${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";

        double baseTotal = double.tryParse(widget.cartTotal.replaceAll(',', '')) ?? 0.0;
        double deliveryFee = deliveryMethod == "Express" ? 50.0 : 0.0;
        double totalAmount = baseTotal + deliveryFee;

        await FirebaseFirestore.instance.collection('orders').add({
          'userId': uid,
          'orderId': orderId,
          'productName': widget.productName,
          'ProductImg': widget.productImg,
          'totalPrice': totalAmount,
          'status': 'Processing',
          'timestamp': FieldValue.serverTimestamp(),
          'customerName': name.text,
          'phone': phone.text,
          'address': address.text,
          'paymentMethod': paymentMethod,
          'deliveryMethod': deliveryMethod,
        });

        var cartItems = await FirebaseFirestore.instance
            .collection('cart')
            .where('userId', isEqualTo: uid)
            .get();
        for (var doc in cartItems.docs) {
          await doc.reference.delete();
        }

        if (!mounted) return;
        setState(() {
          isProcessing = false;
          isSubmitted = true;
        });

        await Future.delayed(Duration(seconds: 2));

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => OrderHistoryScreen()),
          );
        }
      } catch (e) {
        setState(() {
          isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString()}")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double baseTotal = double.tryParse(widget.cartTotal.replaceAll(',', '')) ?? 0.0;
    double deliveryFee = deliveryMethod == "Express" ? 50.0 : 0.0;
    double totalAmount = baseTotal + deliveryFee;

    return Scaffold(
      backgroundColor: Color(0xFFF4F6FB),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Checkout",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.shield_outlined, color: Colors.blue),
          )
        ],
        bottom: PreferredSize(
          preferredSize:  Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey.shade300,
            height: 6,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _cardContainer([
                _titleRow("Shipping Address", showEdit: false),
                _inputField("Enter Full Name", name),
                _inputField("Enter Phone Number", phone),
                _inputField("Enter Address", address, isActive: true),
              ]),
              SizedBox(height: 20),
              _cardContainer([
                _titleRow("Delivery Method", showEdit: false),
                _deliveryTile("Standard Delivery", "3-5 business days", "FREE", "Standard"),
                _deliveryTile("Express Delivery", "1-2 business days", "Rs. 50", "Express"),
              ]),
              SizedBox(height: 20),
              _cardContainer([
                _titleRow("Payment Method", showEdit: false),
                _paymentTile("Credit/Debit Card", Icons.credit_card, "Card", Colors.blue),
                if (paymentMethod == "Card") ...[
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      children: [
                        _inputField("Card Number (e.g. 4242...)", card, isActive: true),
                        Row(
                          children: [
                            Expanded(child: _inputField("MM/YY", expiry)),
                            SizedBox(width: 12),
                            Expanded(child: _inputField("CVV", cvv)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                _paymentTile("Cash on Delivery", Icons.money, "COD", Colors.green),
              ]),
              SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Total Amount", style: TextStyle(color: Colors.grey, fontSize: 16)),
                  Text(
                    "Rs. ${totalAmount.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: primaryBlue,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (isProcessing || isSubmitted) ? null : _handleOrder,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    backgroundColor: isProcessing ? Colors.green : primaryBlue,
                  ),
                  child: isProcessing
                      ? SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                      : Text(
                    isSubmitted ? "ORDER CONFIRMED" : "CONFIRM ORDER",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
              SizedBox(height: 12),
              Text(
                "Your payment information is secure and encrypted",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardContainer(List<Widget> children) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(children: children),
    );
  }

  Widget _titleRow(String text, {bool showEdit = true}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          if (showEdit)
            Text("Edit", style: TextStyle(color: Colors.lightBlue, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _inputField(String hint, TextEditingController controller, {bool isActive = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        validator: (value) => (value == null || value.isEmpty) ? "Required" : null,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Color(0xFFF9FAFB),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
            BorderSide(color: isActive ? Colors.blue.shade300 : Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.blue, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _deliveryTile(String title, String subtitle, String price, String value) {
    bool selected = deliveryMethod == value;
    return GestureDetector(
      onTap: () => setState(() => deliveryMethod = value),
      child: Container(
        margin: EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: selected ? Colors.blue : Colors.grey.shade200,
              width: selected ? 2 : 1),
          color: selected ? Colors.blue.withOpacity(0.02) : Colors.white,
        ),
        child: Row(
          children: [
            Radio(
              value: value,
              groupValue: deliveryMethod,
              onChanged: (v) => setState(() => deliveryMethod = v!),
              activeColor: primaryBlue,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(subtitle, style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Text(price,
                style: TextStyle(
                    color: price == "FREE" ? Colors.green : Colors.black,
                    fontWeight: FontWeight.bold))
          ],
        ),
      ),
    );
  }

  Widget _paymentTile(String title, IconData icon, String value, Color iconColor) {
    bool selected = paymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => paymentMethod = value),
      child: Container(
        margin: EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: selected ? Colors.blue : Colors.grey.shade200,
              width: selected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Radio(
              value: value,
              groupValue: paymentMethod,
              onChanged: (v) => setState(() => paymentMethod = v!),
              activeColor: primaryBlue,
            ),
            Icon(icon, color: iconColor, size: 20),
            SizedBox(width: 10),
            Expanded(child: Text(title, style: TextStyle(fontWeight: FontWeight.w500))),
          ],
        ),
      ),
    );
  }
}