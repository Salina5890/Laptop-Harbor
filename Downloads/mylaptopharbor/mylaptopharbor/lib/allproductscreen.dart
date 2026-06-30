import 'package:flutter/material.dart';
import 'package:mylaptopharbor/categoryscreen.dart';
import 'package:mylaptopharbor/comparsion_screen.dart';
import 'package:mylaptopharbor/images.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mylaptopharbor/mycart_screen.dart';
import 'package:mylaptopharbor/ordersreeen.dart';
import 'package:mylaptopharbor/profile_screen.dart';
import 'package:mylaptopharbor/wishlistscreen.dart';

Stream<List<Map<String, dynamic>>> fetchProducts() {
  return FirebaseFirestore.instance.collection('Products').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>}).toList();
  });
}


class Allproductscreen extends StatefulWidget {
  const  Allproductscreen({super.key});

  @override
  State<Allproductscreen> createState() => _AllproductscreenState();
}

class _AllproductscreenState extends State<Allproductscreen> {
  String selectedCategory = 'All Product';
  String selectedBrand = 'All';
  String selectedPrice = 'Any Price';
  String searchQuery = "";
  String selectedSort = "None";

  List<String> prices = ['Any Price', 'Under 50k', '50k - 100k', 'Above 100k'];
  List<String> categories = ['All Product', 'Gaming', 'Business', 'Ultrabook'];
  List<String> brands = ['All', 'HP', 'DELL', 'APPLE', 'LENOVO'];

  bool isSelectionMode = false;
  List<Map<String, dynamic>> compareList = [];
  void addToCompare(Map<String, dynamic> product) {
    setState(() {
      if (compareList.any((p) => p['id'] == product['id'])) {
        compareList.removeWhere((p) => p['id'] == product['id']);
      } else {
        if (compareList.length < 2) {
          compareList.add(product);
        } else {

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Only two laptops can be compared at a time.!")),
          );
        }
      }
    });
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

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('All Laptops',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: w * 0.05)),
        actions: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints:  BoxConstraints(minWidth: 35),
            onPressed: () {
              setState(() {
                isSelectionMode = !isSelectionMode;
                if (!isSelectionMode) compareList.clear();
              });
            },
            icon: Icon(
              isSelectionMode ? Icons.close : Icons.compare_arrows,
              color: isSelectionMode ? Colors.red : Colors.indigo,
            ),
          ),

        ],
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
                padding: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: h * 0.02),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value.trim().toLowerCase();
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search models, brands, or specs...',
                          prefixIcon: Icon(Icons.search, color: Colors.indigo),

                          suffixIcon: searchQuery.isNotEmpty
                              ? IconButton(
                            icon:  Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              setState(() {
                                searchQuery = "";
                              });

                              FocusScope.of(context).unfocus();
                            },
                          )
                              : null,
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(w * 0.03),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    SizedBox(width: w * 0.02),
                    SizedBox(width: w * 0.03),
                    Container(
                      padding: EdgeInsets.all(w * 0.025),
                      decoration: BoxDecoration(
                        color: Colors.indigo,
                        borderRadius: BorderRadius.circular(w * 0.03),
                      ),
                      child: PopupMenuButton<String>(
                        tooltip: "",
                        onSelected: (value) {
                          setState(() {
                            selectedPrice = value;
                          });
                        },
                        child: Icon(Icons.tune, size: w * 0.06, color: Colors.white),
                        itemBuilder: (context) => prices.map((price) => PopupMenuItem(
                          value: price,
                          child: Text(price),
                        )).toList(),
                      ),
                    ),
                  ],
                ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.05),
              child: Row(
                children: [
                  Text(
                    'Sort',
                    style: TextStyle(
                      fontSize: w * 0.045,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: w * 0.02),

                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            setState(() {
                              selectedSort = value;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [

                                Flexible(
                                  child: Text(
                                    selectedSort,
                                    style: TextStyle(fontSize: w * 0.035),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Icon(Icons.arrow_drop_down, size: w * 0.05),
                              ],
                            ),
                          ),
                          itemBuilder: (context) => [
                            PopupMenuItem(value: 'Low to high', child: Text('Low to high')),
                            PopupMenuItem(value: 'high to Low', child: Text('high to Low')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: h * 0.01, left: w * 0.05),
              child: Text('Categories', style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.04)),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(vertical: h * 0.01, horizontal: w * 0.05),
              child: Row(
                children: categories.map((cat) => Padding(
                  padding: EdgeInsets.only(right: w * 0.03),
                  child: CategoryScreen(
                    title: cat,
                    isSelected: selectedCategory == cat,
                    onTap: () {
                      setState(() {
                        selectedCategory = cat;
                        selectedBrand = 'All';
                      });
                    },
                  ),
                )).toList(),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: h * 0.01, left: w * 0.05),
              child: Text('Brands', style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.04)),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(vertical: h * 0.01, horizontal: w * 0.05),
              child: Row(
                children: brands.map((brand) => Padding(
                  padding: EdgeInsets.only(right: w * 0.03),
                  child: CategoryScreen(
                    title: brand,
                    isSelected: selectedBrand == brand,
                    onTap: () {
                      setState(() {
                        selectedBrand = brand;
                        selectedCategory = 'All Product';
                      });
                    },
                  ),
                )).toList(),
              ),
            ),
            SizedBox(height: h * 0.02),
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: fetchProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: Colors.indigo));
                } else if (snapshot.hasError || !snapshot.hasData) {
                  return Center(child: Text('Data Not Found'));
                }

                var products = snapshot.data!;

                if (selectedSort != 'None') {
                  products.sort((a, b) {
                    var getPrice = (item) => int.tryParse(item['price'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                    return selectedSort == 'Low to high'
                        ? getPrice(a).compareTo(getPrice(b))
                        : getPrice(b).compareTo(getPrice(a));
                  });
                }
                if (searchQuery.isNotEmpty) {
                  products = products.where((p) {
                    String name = (p['productName'] ?? "")
                        .toString()
                        .toLowerCase();
                    String brand = (p['brand'] ?? "")
                        .toString()
                        .toLowerCase();
                    String desc = (p['description'] ?? "")
                        .toString()
                        .toLowerCase();


                    return name.contains(searchQuery) ||
                        brand.contains(searchQuery) ||
                        desc.contains(searchQuery);
                  }).toList();
                }
                if (selectedCategory != 'All Product') {
                  products = products.where((p) =>
                  p['category'].toString().toLowerCase() == selectedCategory.toLowerCase()
                  ).toList();
                }
                if (selectedBrand != 'All') {
                  products = products.where((p) =>
                  p['brand'].toString().toLowerCase() == selectedBrand.toLowerCase()
                  ).toList();
                }
                if (selectedPrice != 'Any Price') {
                  products = products.where((p) {
                    int price = int.tryParse(p['price'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                    if (selectedPrice == 'Under 50k') return price < 50000;
                    if (selectedPrice == '50k - 100k') return price >= 50000 && price <= 100000;
                    if (selectedPrice == 'Above 100k') return price > 100000;
                    return true;
                  }).toList();
                }

                if (products.isEmpty) return Center(child: Text("No Laptops found."));
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.6,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: products.length ,
                  itemBuilder: (context, index) {
                    var data = products[index];
                    bool isSelected = compareList.any((p) => p['id'] == data['id']);


                    return StreamBuilder<double>(
                      stream: getAverageRating(data['productName']),
                      builder: (context, reviewSnapshot) {
                        double avgRating =
                        reviewSnapshot.hasData ? reviewSnapshot.data! : 0.0;

                        return GestureDetector(
                          onTap: () {
                            if (isSelectionMode) addToCompare(data);
                          },
                          child: Stack(
                            children: [
                          Images(
                            data['id'],
                          data['imageUrl'] ?? "",
                            data['productName'] ?? "",
                            data['description'] ?? "",
                            avgRating.toStringAsFixed(1),
                            data['productName'] ?? "",
                            (data['price'] ?? "0").toString(),
                            data['memory'] ?? "",
                            data['storage'] ?? "",
                            data['displaySize'] ?? "",
                            data['graphics'] ?? "",
                            data['battery'] ?? "",
                            data['warranty'] ?? "",
                            data['brand'] ?? "",
                            data['category'] ?? "",
                            data['modelNumber'] ?? "",
                            (data['quantity'] ?? "0").toString(),
                          ),

                              if (isSelectionMode)
                                Positioned(
                                  top: 5, left: 5,
                                  child: Container(
                                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                    child: Icon(isSelected ? Icons.check_circle : Icons.radio_button_unchecked, color: Colors.indigo, size: 28),
                                  ),
                                ),

                              if (isSelected)
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                        border: Border.all(color: Colors.indigo, width: 3),
                                        color: Colors.indigo.withOpacity(0.05)),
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
            SizedBox(height: h * 0.15),
          ],
        ),
      ),

      floatingActionButton: compareList.length == 2
          ? FloatingActionButton.extended(
        onPressed: () {

          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ComparisonResultScreen(
                  laptop1: compareList[0],
                  laptop2: compareList[1],
                ),
              )
          );
        },
        label:  Text("Compare Now", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        icon:  Icon(Icons.compare_arrows, color: Colors.white),
        backgroundColor: Colors.indigo,
      )
          : null,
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
                                      color: Colors.white,
                                      fontSize: 10,
                                      height: 1)),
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
                          Icon(Icons.favorite,
                              color: Colors.white, size: 24),
                          Flexible(
                            child: FittedBox(
                              child: Text("Wishlist",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      height: 1)),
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
                              builder: (context) =>
                                  OrderHistoryScreen())),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.shopping_bag,
                              color: Colors.white, size: 24),
                          Flexible(
                            child: FittedBox(
                              child: Text("Order",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      height: 1)),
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
                              builder: (context) =>
                                  UserScreen())),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.person,
                              color: Colors.white, size: 24),
                          Flexible(
                            child: FittedBox(
                              child: Text("Profile",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      height: 1)),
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
                  child: GestureDetector(onTap: () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MyCartScreen(),));
                  }, child:  Icon(Icons.shopping_cart, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}