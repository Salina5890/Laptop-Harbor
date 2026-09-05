import 'package:flutter/material.dart';
import 'package:mylaptopharbor/allreview.dart';
import 'package:mylaptopharbor/checkoutscreen.dart';
import 'package:mylaptopharbor/specificationscreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mylaptopharbor/reviewscreeen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Productdetail extends StatefulWidget {
  final String image, name, description, rating, title, price, memory,
      storage, display, graphics, battery, warranty, brand,
      category, modelNumber, quantity,productId;

  const Productdetail(
      this.image, this.name, this.description, this.rating, this.title, this.price,
      this.memory, this.storage, this.display, this.graphics, this.battery,
      this.warranty, this.brand, this.category, this.modelNumber, this.quantity,this.productId,
      {super.key});

  @override
  State<Productdetail> createState() => _ProductdetailState();
}

class _ProductdetailState extends State<Productdetail> {
  int userQuantity = 1;

  void addtocard(BuildContext context, String productId, int qtyToAdd) async {
    User? user = FirebaseAuth.instance.currentUser;


    String cleanPrice = widget.price.replaceAll(RegExp(r'[^\d.]'), '');
    double unitPrice = double.tryParse(cleanPrice) ?? 0.0;
    double totalPrice = unitPrice * qtyToAdd;

    DocumentSnapshot doc = await FirebaseFirestore.instance.collection('Products').doc(productId).get();
    int currentQty = int.tryParse(doc['quantity'].toString()) ?? 0;

    if (user != null && currentQty >= qtyToAdd) {
      try {
        await FirebaseFirestore.instance.collection('cart').add({
          'userId': user.uid,
          'productId': productId,
          'ProductImg': widget.image,
          'ProductName': widget.name,
          'UnitPrice': unitPrice,
          'TotalPrice': totalPrice,
          'ProductDescription': widget.description,
          'selectedQuantity': qtyToAdd,
          'maxLimit': qtyToAdd,
        });

        await FirebaseFirestore.instance.collection('Products').doc(productId).update({
          'quantity': (currentQty - qtyToAdd).toString(),
        });

        ScaffoldMessenger.of(context).showSnackBar( SnackBar(content: Text("Added to Cart!"), backgroundColor: Colors.black));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar( SnackBar(content: Text("Insufficient stock!")));
    }
  }

  Future<List<Map<String, dynamic>>> fetchProducts() async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('Products')
        .where('modelNumber', isEqualTo: widget.modelNumber)
        .get();
    return querySnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }

  Stream<List<Map<String, dynamic>>> getReviews() {
    return FirebaseFirestore.instance
        .collection('Review')
        .where('productName', isEqualTo: widget.name)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
        .toList());
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(widget.name, style: TextStyle(fontSize: w * 0.045)),
        bottom: PreferredSize(
          preferredSize:  Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey.shade300,
            height: w * 0.014,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: h * 0.02),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.05),
              child: Container(
                height: h * 0.35,
                width: w * 0.90,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(w * 0.03),
                  color: Colors.white,
                ),
                child: Padding(
                  padding: EdgeInsets.all(w * 0.04),
                  child: Image.network(widget.image, fit: BoxFit.contain),
                ),
              ),
            ),
            SizedBox(height: h * 0.02),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.05),
              child: Container(
                width: w * 0.90,
                padding: EdgeInsets.all(w * 0.04),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(w * 0.03),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.050)),
                    SizedBox(height: h * 0.015),
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: w * 0.06),
                        SizedBox(width: w * 0.01),
                        Flexible(child: Text("${widget.rating} (342 reviews)", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey, fontSize: w * 0.035), overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                    SizedBox(height: h * 0.015),
                    Text("Rs. ${widget.price}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.055, color: Colors.indigo)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: w * 0.05, top: h * 0.025),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Key Specification', style: TextStyle(fontSize: w * 0.045, fontWeight: FontWeight.w600)),
              ),
            ),
            SizedBox(height: h * 0.015),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.03),
              child: Row(
                children: [
                  Expanded(child: SpecificationScreen(Icons.memory_outlined, widget.memory, "Memory")),
                  SizedBox(width: w * 0.02),
                  Expanded(child: SpecificationScreen(Icons.storage_rounded, widget.storage, "Storage")),
                  SizedBox(width: w * 0.02),
                  Expanded(child: SpecificationScreen(Icons.monitor, widget.display, "Display")),
                ],
              ),
            ),
            SizedBox(height: h * 0.02),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.05),
              child: Container(
                width: w * 0.90,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(w * 0.03),
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
                ),
                child: ExpansionTile(
                  initiallyExpanded: true,
                  title: Text('Full Specification', style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.04)),
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: h * 0.015),
                      child: Column(
                        children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Memory (RAM)", style: TextStyle(color: Colors.grey, fontSize: w * 0.035)), Expanded(child: Text(widget.memory, style: TextStyle(fontWeight: FontWeight.w500, fontSize: w * 0.035), textAlign: TextAlign.right))]),
                          SizedBox(height: h * 0.01),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Storage", style: TextStyle(color: Colors.grey, fontSize: w * 0.035)), Expanded(child: Text(widget.storage, style: TextStyle(fontWeight: FontWeight.w500, fontSize: w * 0.035), textAlign: TextAlign.right))]),
                          SizedBox(height: h * 0.01),
                          // Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Resolution", style: TextStyle(color: Colors.grey, fontSize: w * 0.035)), Expanded(child: Text(widget.resolution, style: TextStyle(fontWeight: FontWeight.w500, fontSize: w * 0.035), textAlign: TextAlign.right))]),
                          SizedBox(height: h * 0.01),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Graphics", style: TextStyle(color: Colors.grey, fontSize: w * 0.035)), Expanded(child: Text(widget.graphics, style: TextStyle(fontWeight: FontWeight.w500, fontSize: w * 0.035), textAlign: TextAlign.right))]),
                          SizedBox(height: h * 0.01),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Battery", style: TextStyle(color: Colors.grey, fontSize: w * 0.035)), Expanded(child: Text(widget.battery, style: TextStyle(fontWeight: FontWeight.w500, fontSize: w * 0.035), textAlign: TextAlign.right))]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: h * 0.02),
            Container(
              width: w * 0.90,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(w * 0.03), color: Colors.white),
              child: ExpansionTile(
                title: Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.04)),
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: w * 0.04, right: w * 0.04, bottom: h * 0.02),
                    child: Text(widget.description, style: TextStyle(color: Colors.grey, fontSize: w * 0.035, height: 1.5)),
                  ),
                ],
              ),
            ),
            SizedBox(height: h * 0.02),
            Container(
              width: w * 0.90,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(w * 0.03), color: Colors.white),
              child: ExpansionTile(
                title: Text('Warranty Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.04)),
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: w * 0.04, right: w * 0.04, bottom: h * 0.02),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.warranty, style: TextStyle(color: Colors.grey, fontSize: w * 0.032, height: 1.5)),
                        SizedBox(height: 8),
                        Text("Note: Original box and invoice are required for claims.", style: TextStyle(color: Colors.indigo.shade400, fontSize: w * 0.03, fontStyle: FontStyle.italic, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: h * 0.01),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Customer review', style: TextStyle(fontSize: w * 0.045, fontWeight: FontWeight.bold)),
                  TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => Allreview(productName: widget.name)));
                      },
                      child: Text('View All', style: TextStyle(fontSize: w * 0.035))
                  ),
                ],
              ),
            ),

            // FIXED REVIEW LIST
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: getReviews(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text('Review not found'),
                  ));
                }

                final reviews = snapshot.data!;

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: reviews.length > 3 ? 3 : reviews.length,
                  itemBuilder: (context, index) {
                    final data = reviews[index];


                    num ratingValue = data['rating'] ?? 0;

                    return Container(
                      margin:  EdgeInsets.only(bottom: 16),
                      padding:  EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset:  Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.blue.shade50,
                                child: Text(
                                  data['userName'] != null ? data['userName'][0].toUpperCase() : "U",
                                  style:  TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                                ),
                              ),
                               SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data['userName'] ?? 'User',
                                      style:  TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    Row(
                                      children: List.generate(5, (starIndex) {
                                        return Icon(
                                          Icons.star,
                                          size: 14,
                                          color: starIndex < ratingValue.toInt() ? Colors.amber : Colors.grey.shade300,
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                "${ratingValue}.0",
                                style:  TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
                              ),
                            ],
                          ),
                           SizedBox(height: 12),
                          Text(
                            data['comment'] ?? "",
                            style: TextStyle(color: Colors.black87, height: 1.4),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: h * 0.02),
              child: SizedBox(
                width: double.infinity,
                height: h * 0.06,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => Reviewscreen(productName: widget.name)));
                  },
                  style: OutlinedButton.styleFrom(
                      side:  BorderSide(color: Colors.indigo),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(w * 0.02))
                  ),
                  child: FittedBox(child: Text("ADD YOUR REVIEW", style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold))),
                ),
              ),
            ),
            SizedBox(height: h * 0.12)
          ],
        ),
      ),
      bottomNavigationBar: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchProducts(),
        builder: (context, snapshot) {
          int maxStock = 0;
          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            maxStock = int.tryParse(snapshot.data![0]['quantity'].toString()) ?? 1;
          }

          return Container(
            height: 60,
            padding: EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
            child: Row(
              children: [
                IconButton(
                  onPressed: userQuantity > 1 ? () => setState(() => userQuantity--) : null,
                  icon: Icon(Icons.remove, color: userQuantity > 1 ? Colors.indigo : Colors.grey),
                ),
                Text('$userQuantity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  onPressed: userQuantity < maxStock ? () => setState(() => userQuantity++) : () {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Insufficient stock available!")));
                  },
                  icon: Icon(Icons.add, color: userQuantity < maxStock ? Colors.indigo : Colors.grey),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo.shade50, elevation: 0),
                      onPressed: () {
                        addtocard(context, widget.productId, userQuantity);
                        print("Added $userQuantity to Cart");
                      },
                      child: Text('Add To Cart', style: TextStyle(color: Colors.indigo, fontSize: 10)),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 15),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                      onPressed: () async {
                        String cleanPrice = widget.price.replaceAll(RegExp(r'[^\d.]'), '');
                        double unitPrice = double.tryParse(cleanPrice) ?? 0.0;
                        double cartTotal = unitPrice * userQuantity;


                        DocumentSnapshot doc = await FirebaseFirestore.instance
                            .collection('Products')
                            .doc(widget.productId)
                            .get();
                        int currentQty = int.tryParse(doc['quantity'].toString()) ?? 0;

                        if (currentQty >= userQuantity) {

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CheckoutPage(
                                cartTotal: cartTotal.toString(),
                                productName: widget.name,
                                productImg: widget.image,
                              ),
                            ),
                          );
                        } else {

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Only $currentQty left in stock!"),
                              backgroundColor: Colors.black,
                            ),
                          );
                        }
                      },
                      child: Text('Buy Now', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
