import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mylaptopharbor/mycart_screen.dart';
import 'package:mylaptopharbor/ordersreeen.dart';
import 'package:mylaptopharbor/profile_screen.dart';

Future<List<Map<String, dynamic>>> addwishlist() async {
  User? user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('Wishlist')
        .where('userId', isEqualTo: user.uid)
        .get();
    return querySnapshot.docs
        .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
        .toList();
  }
  return [];
}

Stream<double> getAverageRating(String productName) {
  return FirebaseFirestore.instance
      .collection('Review')
      .where('productName', isEqualTo: productName)
      .snapshots()
      .map((snapshot) {
    if (snapshot.docs.isEmpty) return 0.0;
    double total = 0;
    for (var doc in snapshot.docs) {
      total += (doc['rating'] as num).toDouble();
    }
    return total / snapshot.docs.length;
  });
}

class WishlistScreen extends StatefulWidget {
  WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  Future<void> deleteAllWishlist() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      var snapshots = await FirebaseFirestore.instance
          .collection('Wishlist')
          .where('userId', isEqualTo: user.uid)
          .get();
      for (var doc in snapshots.docs) {
        await doc.reference.delete();
      }
      if (mounted) setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('All items removed from wishlist')));
    }
  }

  void myalertdeleteAll() {
    double w = MediaQuery.of(context).size.width;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Wishlist',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: w * 0.045)),
        content: Text(
            'Are you sure you want to delete all products from your wishlist?',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: w * 0.04)),
        icon: Icon(Icons.delete_forever, color: Colors.red, size: w * 0.15),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                minimumSize: Size(w * 0.25, 50)),
            onPressed: () async {
              Navigator.pop(context);
              await deleteAllWishlist();
            },
            child: Text('Delete All', style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void myalertdelete(Map data) {
    double w = MediaQuery.of(context).size.width;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Product',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: w * 0.045)),
        content: Text('Are you sure you want to delete this product?',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: w * 0.04)),
        icon: Icon(Icons.warning_amber_outlined, color: Colors.red, size: w * 0.15),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: Size(w * 0.25, 50)),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('Wishlist')
                  .doc(data['id'])
                  .delete();
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Product Deleted Successfully')));
                setState(() {});
              }
            },
            child: Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.black, size: w * 0.05),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Wishlist',
            style:
            TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: w * 0.045)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey.shade300,
            height: w * 0.014,
          ),
        ),
      ),
      body: Stack(
        children: [
          FutureBuilder<List<Map<String, dynamic>>>(
            future: addwishlist(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                    child: Text('Your wishlist is empty',
                        style: TextStyle(fontSize: w * 0.04)));
              }

              return ListView.builder(
                padding: EdgeInsets.fromLTRB(w * 0.05, h * 0.015, w * 0.05, h * 0.12),
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  var product = snapshot.data![index];

                  return StreamBuilder<double>(
                    stream: getAverageRating(product['ProductName'] ?? ""),
                    builder: (context, reviewSnapshot) {
                      double avgRating = reviewSnapshot.hasData ? reviewSnapshot.data! : 0.0;

                      return Container(
                        margin: EdgeInsets.only(bottom: h * 0.02),
                        padding: EdgeInsets.all(w * 0.03),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(w * 0.05),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: h * 0.12,
                              width: w * 0.25,
                              decoration: BoxDecoration(
                                color: Color(0xFFF5F5F5),
                                borderRadius: BorderRadius.circular(w * 0.04),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(w * 0.04),
                                child: Image.network(
                                  product['ProductImg'] ?? '',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            SizedBox(width: w * 0.04),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: h * 0.005),
                                  Text(
                                    product['ProductName'] ?? 'No Name',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.04),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: h * 0.005),
                                  Text(
                                    product['ProductDescription'] ?? "High performance laptop",
                                    style: TextStyle(color: Colors.grey.shade500, fontSize: w * 0.03),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: h * 0.005),
                                  Row(
                                    children: [
                                      Icon(Icons.star, color: Colors.amber, size: w * 0.035),
                                      Text(avgRating.toStringAsFixed(1),
                                          style: TextStyle(color: Colors.grey.shade600, fontSize: w * 0.03)),
                                    ],
                                  ),
                                  SizedBox(height: h * 0.015),
                                  Text(
                                    "Rs. ${product['ProductPrice']}",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1A237E),
                                        fontSize: w * 0.038),
                                  ),
                                  SizedBox(height: h * 0.01),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: SizedBox(
                                          height: h * 0.04,
                                          child: ElevatedButton(
                                            onPressed: () async {

                                              User? user = FirebaseAuth.instance.currentUser;
                                              if (user == null) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text("Please login to add to cart")),
                                                );
                                                return;
                                              }

                                              int qtyToAdd = 1;

                                              String cleanPrice = (product['ProductPrice'] ?? '0')
                                                  .toString()
                                                  .replaceAll(RegExp(r'[^\d.]'), '');
                                              double unitPrice = double.tryParse(cleanPrice) ?? 0.0;
                                              double totalPrice = unitPrice * qtyToAdd;

                                              DocumentSnapshot productDoc = await FirebaseFirestore.instance
                                                  .collection('Products')
                                                  .doc(product['productId'])
                                                  .get();
                                              int currentQty = int.tryParse(productDoc['quantity'].toString()) ?? 0;

                                              if (currentQty >= qtyToAdd) {
                                                try {
                                                  await FirebaseFirestore.instance.collection('cart').add({
                                                    'userId': user.uid,
                                                    'productId': product['productId'],
                                                    'ProductImg': product['ProductImg'],
                                                    'ProductName': product['ProductName'],
                                                    'UnitPrice': unitPrice,
                                                    'TotalPrice': totalPrice,
                                                    'ProductDescription': product['ProductDescription'],
                                                    'selectedQuantity': qtyToAdd,
                                                    'maxLimit': qtyToAdd,
                                                  });

                                                  await FirebaseFirestore.instance
                                                      .collection('Products')
                                                      .doc(product['productId'])
                                                      .update({
                                                    'quantity': (currentQty - qtyToAdd).toString(),
                                                  });

                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(content: Text("Added to Cart!"), backgroundColor: Colors.black),
                                                  );
                                                } catch (e) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red),
                                                  );
                                                }
                                              } else {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text("Only $currentQty left in stock!")),
                                                );
                                              }

                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.indigo,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(w * 0.02)),
                                            ),
                                            child: Text(
                                              "Add to Bag",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: w * 0.028,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: w * 0.02),
                                      IconButton(
                                        onPressed: () => myalertdelete(product),
                                        icon: Icon(Icons.delete, color: Colors.red, size: w * 0.07),
                                      )
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
          Positioned(
            bottom: 100,
            left: w * 0.05,
            right: w * 0.05,
            child: SizedBox(
              height: h * 0.06,
              child: ElevatedButton.icon(
                onPressed: myalertdeleteAll,
                icon: Icon(Icons.delete_sweep, color: Colors.white, size: w * 0.06),
                label: Text("Delete All Wishlist",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: w * 0.038)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(w * 0.04)),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 90,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.indigo,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.home, color: Colors.white, size: 24),
                          Flexible(
                            child: FittedBox(
                              child: Text("Home",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 10, height: 1)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => WishlistScreen())),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.favorite, color: Colors.white, size: 24),
                          Flexible(
                            child: FittedBox(
                              child: Text("Wishlist",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 10, height: 1)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Spacer(),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => OrderHistoryScreen())),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.shopping_bag, color: Colors.white, size: 24),
                          Flexible(
                            child: FittedBox(
                              child: Text("Order",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 10, height: 1)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(context,
                            MaterialPageRoute(builder: (context) => UserScreen()));
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.person, color: Colors.white, size: 24),
                          Flexible(
                            child: FittedBox(
                              child: Text("Profile",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 10, height: 1)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: CircleAvatar(
                radius: w * 0.075,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: w * 0.065,
                  backgroundColor: Colors.indigo.shade900,
                  child: GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(context,
                            MaterialPageRoute(builder: (context) => MyCartScreen()));
                      },
                      child: Icon(Icons.shopping_cart, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}