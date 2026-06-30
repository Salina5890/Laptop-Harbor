import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Allreview extends StatelessWidget {
  final String productName;
  const Allreview({super.key, required this.productName});

  Future<List<Map<String, dynamic>>> fetchReview() async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('Review')
        .where('productName', isEqualTo: productName)
        .get();

    return querySnapshot.docs.map((doc) => {
      'id': doc.id,
      ...doc.data() as Map<String, dynamic>
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor:  Color(0xFFF8F9FA),
      appBar: AppBar(
        title:  Text('Customer Reviews', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        bottom: PreferredSize(
          preferredSize:  Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey.shade300,
            height: w * 0.014,
          ),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchReview(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return  Center(child: CircularProgressIndicator(color: Colors.blue));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return  Center(child: Text('No reviews yet.'));
          }

          return ListView.builder(
            padding:  EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final data = snapshot.data![index];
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
                            data['userName']?[0].toUpperCase() ?? "U",
                            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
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
                                    color: starIndex < (data['rating'] ?? 0) ? Colors.amber : Colors.grey.shade300,
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          "${data['rating']}.0",
                          style:  TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      data['comment'] ?? "",
                      style:  TextStyle(color: Colors.black87, height: 1.4),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: Container(
        height: 90,
        color: Colors.transparent,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: 70,
              decoration: BoxDecoration(
                color: Colors.indigo,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.home, color: Colors.white, size: 24),
                      Text("Home", style: TextStyle(color: Colors.white, fontSize: 10)),
                    ],
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.favorite, color: Colors.white, size: 24),
                      SizedBox(height: 4),
                      Text("Wishlist", style: TextStyle(color: Colors.white, fontSize: 10)),
                    ],
                  ),
                  SizedBox(width: 60),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shopping_bag, color: Colors.white, size: 24),
                      Text("My Order", style: TextStyle(color: Colors.white, fontSize: 10)),
                    ],
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person, color: Colors.white, size: 24),
                      Text("Profile", style: TextStyle(color: Colors.white, fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: Container(
                padding: EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.indigo.shade900,
                  child: Icon(
                      Icons.shopping_cart,
                      color: Colors.white,
                      size: 30
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}