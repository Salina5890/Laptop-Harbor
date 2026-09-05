import 'package:flutter/material.dart';
import 'package:mylaptopharbor/productdetail.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Images extends StatefulWidget {
  final String productId,
      image,
      name,
      description,
      rating,
      title,
      price,
      memory,
      storage,
      display,
      graphics,
      battery,
      warranty,
      brand,
      category,
      modelNumber,
      quantity;

  const Images(
      this.productId,
      this.image,
      this.name,
      this.description,
      this.rating,
      this.title,
      this.price,
      this.memory,
      this.storage,
      this.display,
      this.graphics,
      this.battery,
      this.warranty,
      this.brand,
      this.category,
      this.modelNumber,
      this.quantity,
      {super.key});

  @override
  State<Images> createState() => _ImagesState();
}

class _ImagesState extends State<Images> {
  bool isFav = false;

  @override
  void initState() {
    super.initState();
    FirebaseFirestore.instance
        .collection('Wishlist')
        .where('userId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
        .where('productId', isEqualTo: widget.productId)
        .snapshots()
        .listen((snapshot) {
      setState(() {
        isFav = snapshot.docs.isNotEmpty;
      });
    });
  }

  void addToWishlist(BuildContext context) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null && !isFav) {
      await FirebaseFirestore.instance.collection('Wishlist').add({
        'userId': user.uid,
        'productId': widget.productId,
        'ProductImg': widget.image,
        'ProductName': widget.name,
        'ProductPrice': widget.price,
        'ProductDescription': widget.description,
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Added to Wishlist")));
      }
    }
  }

  void addtocard(BuildContext context, String productId, int qtyToAdd) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    int currentQty = int.tryParse(widget.quantity) ?? 0;
    String rawPrice =
    widget.price.toString().replaceAll(RegExp(r'[^0-9.]'), '');
    double numericPrice = double.tryParse(rawPrice) ?? 0.0;

    var cartRef = FirebaseFirestore.instance.collection('cart').doc(productId);
    var cartDoc = await cartRef.get();

    int newQty = qtyToAdd;
    if (cartDoc.exists) {
      newQty = (cartDoc.data() as Map<String, dynamic>)['selectedQuantity'] +
          qtyToAdd;
    }

    await cartRef.set({
      'userId': user.uid,
      'productId': productId,
      'ProductImg': widget.image,
      'ProductName': widget.name,
      'ProductDescription': widget.description,
      'selectedQuantity': newQty,
      'UnitPrice': numericPrice,
      'TotalPrice': numericPrice * newQty,
      'maxLimit': currentQty,
    });

    await FirebaseFirestore.instance
        .collection('Products')
        .doc(productId)
        .update({
      'quantity': (currentQty - qtyToAdd).toString(),
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Added to Cart!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    int qty = int.tryParse(widget.quantity) ?? 0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => Productdetail(
                  widget.image,
                  widget.name,
                  widget.description,
                  widget.rating,
                  widget.title,
                  widget.price,
                  widget.memory,
                  widget.storage,
                  widget.display,
                  widget.graphics,
                  widget.battery,
                  widget.warranty,
                  widget.brand,
                  widget.category,
                  widget.modelNumber,
                  widget.quantity,
                  widget.productId,
                )));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  margin: EdgeInsets.all(4),
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                      color: Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(10)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(widget.image,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Icon(Icons.laptop)),
                  ),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                    onPressed: () {
                      addToWishlist(context);
                    },
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.grey,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 2),
                  Text(widget.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, color: Colors.grey)),
                  SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 15),
                      Flexible(
                          child: Text(widget.rating,
                              style: TextStyle(fontSize: 16),
                              overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("Rs. ${widget.price}",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.indigo,
                                    fontSize: 15)),
                            Text(
                              qty <= 0
                                  ? "STOCK OUT"
                                  : (qty <= 3
                                  ? "LOW STOCK ($qty)"
                                  : "IN STOCK ($qty)"),
                              style: TextStyle(
                                fontSize: 9,
                                color: qty <= 0
                                    ? Colors.red
                                    : (qty <= 3 ? Colors.orange : Colors.green),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(maxWidth: 30, maxHeight: 30),
                        onPressed: qty > 0
                            ? () => addtocard(context, widget.productId, 1)
                            : null,
                        icon: Icon(Icons.add_circle, color: Colors.indigo, size: 30),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}