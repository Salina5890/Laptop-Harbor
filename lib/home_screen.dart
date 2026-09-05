import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mylaptopharbor/comparsion_screen.dart';
import 'package:mylaptopharbor/images.dart';
import 'package:mylaptopharbor/allproductscreen.dart';
import 'package:mylaptopharbor/categoryscreen.dart';
import 'package:mylaptopharbor/mycart_screen.dart';
import 'package:mylaptopharbor/ordersreeen.dart';
import 'package:mylaptopharbor/profile_screen.dart';
import 'package:mylaptopharbor/wishlistscreen.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:firebase_auth/firebase_auth.dart';


Stream<List<Map<String, dynamic>>> fetchProducts() {
  return FirebaseFirestore.instance.collection('Products').snapshots().map(
          (snapshot) => snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList());
}

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {

  String selectedBrand = 'All';
  String selectedCategory = 'All Product';
  String selectedPrice = 'Any Price';
  String searchQuery = "";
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
            const SnackBar(content: Text("Sirf 2 laptops compare kar sakte hain!")),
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
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 50,
        title: Row(
          children: [
            Expanded(
              child: StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(FirebaseAuth.instance.currentUser?.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  String userName = (snapshot.hasData && snapshot.data!.exists)
                      ? snapshot.data!['username'] ?? "User"
                      : "User";
                  return Text(
                    "Welcome, $userName 👋",
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: Colors.indigo,
                        fontSize: 16,
                        fontWeight: FontWeight.w600),
                  );
                },
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  isSelectionMode = !isSelectionMode;
                  if (!isSelectionMode) compareList.clear();
                });
              },
              icon: Icon(isSelectionMode ? Icons.close : Icons.compare_arrows,
                  color: isSelectionMode ? Colors.red : Colors.indigo),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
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
              padding:
              EdgeInsets.symmetric(horizontal: w * 0.05, vertical: h * 0.015),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: TextField(
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value.trim().toLowerCase();
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search models, brands, or specs...',
                          prefixIcon: const Icon(Icons.search, color: Colors.indigo),
                          suffixIcon: searchQuery.isNotEmpty
                              ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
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
                  ),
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
              padding: EdgeInsets.symmetric(horizontal: w * 0.03),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CarouselSlider(
                  options: CarouselOptions(
                    height: h * 0.20,
                    autoPlay: true,
                    autoPlayInterval: const Duration(seconds: 3),
                    viewportFraction: 1.0,
                    enlargeCenterPage: true,
                    enableInfiniteScroll: true,
                    scrollPhysics: const BouncingScrollPhysics(),
                  ),
                  items: [
                    "assets/images/banner.jpg",
                    "assets/images/banner2.jpg",
                    "assets/images/banner3.jpg",
                  ].map((image) {
                    return Builder(
                      builder: (BuildContext context) {
                        return Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Image.asset(
                            image,
                            fit: BoxFit.cover,
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: w * 0.05, top: h * 0.02),
              child: Text('Category',
                  style:
                  TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.05)),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: w * 0.03, vertical: h * 0.01),
              child: Row(
                children: categories
                    .map((cat) => Padding(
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
                ))
                    .toList(),
              ),
            ),


            Padding(
              padding: EdgeInsets.only(left: w * 0.05, top: h * 0.01),
              child: Text('Brands',
                  style:
                  TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.05)),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: w * 0.03, vertical: h * 0.01),
              child: Row(
                children: brands
                    .map((brand) => Padding(
                  padding: EdgeInsets.only(right: w * 0.02),
                  child: ChoiceChip(
                    label: Text(brand),
                    selected: selectedBrand == brand,
                    onSelected: (bool selected) {
                      setState(() {
                        selectedBrand = brand;
                        selectedCategory = 'All Product';
                      });
                    },
                    selectedColor: Colors.indigo,
                    labelStyle: TextStyle(
                        color: selectedBrand == brand
                            ? Colors.white
                            : Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: w * 0.03),
                  ),
                ))
                    .toList(),
              ),
            ),


            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: h * 0.01),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Popular Laptop',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: w * 0.05)),
                  GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => Allproductscreen())),
                    child: Text('See All',
                        style: TextStyle(
                            color: Colors.indigo,
                            fontWeight: FontWeight.bold,
                            fontSize: w * 0.035)),
                  ),
                ],
              ),
            ),


            StreamBuilder<List<Map<String, dynamic>>>(
              stream: fetchProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child: CircularProgressIndicator(color: Colors.indigo));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Data Not Found'));
                }

                var products = snapshot.data!;
                if (searchQuery.isNotEmpty) {
                  products = products.where((p) {
                    String name = (p['productName'] ?? "").toString().toLowerCase();
                    String brand = (p['brand'] ?? "").toString().toLowerCase();
                    String desc = (p['description'] ?? "").toString().toLowerCase();
                    return name.contains(searchQuery) ||
                        brand.contains(searchQuery) ||
                        desc.contains(searchQuery);
                  }).toList();
                }

                if (selectedCategory != 'All Product') {
                  products = products
                      .where((p) =>
                  p['category'].toString().toLowerCase() ==
                      selectedCategory.toLowerCase())
                      .toList();
                }

                if (selectedBrand != 'All') {
                  products = products
                      .where((p) =>
                  p['brand'].toString().toLowerCase() ==
                      selectedBrand.toLowerCase())
                      .toList();
                }

                if (selectedPrice != 'Any Price') {
                  products = products.where((p) {
                    int price = int.tryParse(
                        p['price'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ??
                        0;
                    if (selectedPrice == 'Under 50k') return price < 50000;
                    if (selectedPrice == '50k - 100k') return price >= 50000 && price <= 100000;
                    if (selectedPrice == 'Above 100k') return price > 100000;
                    return true;
                  }).toList();
                }

                if (products.isEmpty) return const Center(child: Text("No Laptops found."));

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
                  itemCount: products.length > 4 ? 4 : products.length,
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
                                  top: 5,
                                  left: 5,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                        color: Colors.white, shape: BoxShape.circle),
                                    child: Icon(
                                      isSelected
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      color: Colors.indigo,
                                      size: 28,
                                    ),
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


            Padding(
              padding: EdgeInsets.only(left: w * 0.05, top: h * 0.02),
              child: Text('Hot Deals',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: w * 0.05)),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.03, vertical: 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 10)
                    ]),
                child: Row(
                  children: [
                    Container(
                      width: w * 0.25,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        image: const DecorationImage(
                          image: NetworkImage(
                              'https://m.media-amazon.com/images/I/616jxxM4VLL._AC_UY218_.jpg'),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text("HP Victus 15",
                              style:
                              TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text("Gaming Laptop, 16GB RAM",
                              style: TextStyle(color: Colors.grey, fontSize: 12)),
                          Text("Rs. 185,000",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, color: Colors.indigo)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: (isSelectionMode && compareList.length == 2)
          ? FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      ComparisonResultScreen(laptop1: compareList[0], laptop2: compareList[1])));
        },
        label: const Text("Compare Now",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.compare_arrows, color: Colors.white),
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
                borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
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
                          const Icon(Icons.home, color: Colors.white, size: 24),
                          Flexible(
                            child: FittedBox(
                              child: Text("Home",
                                  style: const TextStyle(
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
                          const Icon(Icons.favorite, color: Colors.white, size: 24),
                          Flexible(
                            child: FittedBox(
                              child: Text("Wishlist",
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 10, height: 1)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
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
                          const Icon(Icons.shopping_bag, color: Colors.white, size: 24),
                          Flexible(
                            child: FittedBox(
                              child: Text("Order",
                                  style: const TextStyle(
                                      color: Colors.white, fontSize:  10,
                                      height: 1)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => UserScreen(),));
                      },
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
                  }, child: const Icon(Icons.shopping_cart, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}