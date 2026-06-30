import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mylaptopharbor/mycart_screen.dart';

class ComparisonResultScreen extends StatelessWidget {
  final Map<String, dynamic> laptop1;
  final Map<String, dynamic> laptop2;

  ComparisonResultScreen({
    super.key,
    required this.laptop1,
    required this.laptop2,
  });

  Future<void> addtocard(
      BuildContext context, Map<String, dynamic> laptop, int qtyToAdd) async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Please login first")),
      );
      return;
    }


    String cleanPrice =
    laptop['price'].toString().replaceAll(RegExp(r'[^\d.]'), '');
    double unitPrice = double.tryParse(cleanPrice) ?? 0.0;


    String productId = laptop['productId'] ?? laptop['id'] ?? "";

    if (productId.isEmpty) return;

    DocumentSnapshot productDoc = await FirebaseFirestore.instance
        .collection('Products')
        .doc(productId)
        .get();

    int currentQty =
        int.tryParse(productDoc['quantity']?.toString() ?? "0") ?? 0;

    if (currentQty >= qtyToAdd) {
      await FirebaseFirestore.instance.collection('cart').add({
        'userId': user.uid,
        'productId': productId,
        'ProductImg': laptop['imageUrl'],
        'ProductName': laptop['productName'],
        'ProductDescription': laptop['description'],
        'selectedQuantity': qtyToAdd,
        'UnitPrice': unitPrice,
        'TotalPrice': unitPrice * qtyToAdd,
        'maxLimit': currentQty,
      });

      await FirebaseFirestore.instance
          .collection('Products')
          .doc(productId)
          .update({
        'quantity': (currentQty - qtyToAdd).toString(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
          content: Text("Added to Cart"),
          backgroundColor: Colors.black,
        ),
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) =>  MyCartScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Only $currentQty items are left in stock"),
        ),
      );
    }
  }

  Widget specRow(String title, String left, String right) {
    return Container(
      margin:  EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      padding:  EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          Text(
            title,
            style:  TextStyle(
                color: Colors.indigo,
                fontWeight: FontWeight.bold,
                fontSize: 10),
          ),
           SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: Text(left,
                      textAlign: TextAlign.center,
                      style:  TextStyle(fontSize: 12))),
               Text("|", style: TextStyle(color: Colors.grey)),
              Expanded(
                  child: Text(right,
                      textAlign: TextAlign.center,
                      style:  TextStyle(fontSize: 12))),
            ],
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  Color(0xFFF7F8FA),
      appBar: AppBar(
        title:  Text(
          "Expert Analysis",
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [

            Padding(
              padding:  EdgeInsets.all(15),
              child: Container(
                padding:  EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        Image.network(laptop1['imageUrl'] ?? "",
                            height: 70, width: 90),
                       SizedBox(height: 5),
                        SizedBox(
                          width: 100,
                          child: Text(
                            laptop1['productName'] ?? "",
                            textAlign: TextAlign.center,
                            style:  TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 10),
                          ),
                        )
                      ],
                    ),
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: Color(0xFFE8EAF6),
                      child: Text(
                        "VS",
                        style: TextStyle(
                            color: Colors.indigo,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    Column(
                      children: [
                        Image.network(laptop2['imageUrl'] ?? "",
                            height: 70, width: 90),
                        SizedBox(height: 5),
                        SizedBox(
                          width: 100,
                          child: Text(
                            laptop2['productName'] ?? "",
                            textAlign: TextAlign.center,
                            style:  TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 10),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
            specRow("PRICE", "${laptop1['price']}", "${laptop2['price']}"),
            specRow("BRAND", "${laptop1['brand']}", "${laptop2['brand']}"),
            specRow("CATEGORY", "${laptop1['category']}", "${laptop2['category']}"),
            specRow("MEMORY", "${laptop1['memory']}", "${laptop2['memory']}"),
            specRow("STORAGE", "${laptop1['storage']}", "${laptop2['storage']}"),
            specRow("DISPLAY", "${laptop1['displaySize']}", "${laptop2['displaySize']}"),
            specRow("PROCESSOR", "${laptop1['processor']}", "${laptop2['processor']}"),
            specRow("GRAPHICS", "${laptop1['graphics']}", "${laptop2['graphics']}"),
            specRow("BATTERY", "${laptop1['battery']}", "${laptop2['battery']}"),
            specRow("WARRANTY", "${laptop1['warranty']}", "${laptop2['warranty']}"),
            specRow("DESCRIPTION", "${laptop1['description']}", "${laptop2['description']}"),
            SizedBox(height: 120),
          ],
        ),
      ),
      bottomSheet: Container(
        height: 80,
        padding:  EdgeInsets.all(15),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo),
                onPressed: () => addtocard(context, laptop1, 1),
                child:  Text(
                  "SELECT LEFT",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
             SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black),
                onPressed: () => addtocard(context, laptop2, 1),
                child:  Text(
                  "SELECT RIGHT",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}