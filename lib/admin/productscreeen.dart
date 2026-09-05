// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mylaptopharbor/admin/addptoduct.dart';
import 'package:mylaptopharbor/admin/customerscreen.dart';
import 'package:mylaptopharbor/admin/dashboardscreen.dart';
import 'package:mylaptopharbor/admin/orderscreen.dart';

Stream<List<Map<String, dynamic>>> fetchProducts() {
  return FirebaseFirestore.instance.collection('Products').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      return {
        'id': doc.id,
        ...data,
      };
    }).toList();
  });
}

class Productscreen extends StatefulWidget {
  const Productscreen({super.key});

  @override
  State<Productscreen> createState() => _ProductscreenState();
}

class _ProductscreenState extends State<Productscreen> {
  List<String> categories = ['All Product', 'Gaming', 'Business', 'Ultrabook'];
  String selectedCategory = 'All Product';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF1E3A8A),
        title: Text('Manage Product', style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1.0),
          child: Container(color: Colors.grey.shade300, height: 3),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (context) => AddProductScreen())),
            icon: Icon(Icons.add_circle, color: Colors.white),
          )
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1E3A8A)),
              accountName: Text("LaptopHarbor"),
              accountEmail: Text("Admin Panel"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.admin_panel_settings,
                    size: 30, color: Color(0xFF1E3A8A)),
              ),
            ),
            ListTile(
                leading: Icon(Icons.dashboard, color: Color(0xFF1E3A8A)),
                title: Text('Dashboard'),
                onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) => AdminDashboardScreen()))),
            ListTile(
              leading: Icon(Icons.laptop_mac, color: Color(0xFF1E3A8A)),
              title: Text('Manage Products'),
            ),
            ListTile(
                leading: Icon(Icons.receipt_long, color: Color(0xFF1E3A8A)),
                title: Text('Manage Orders'),
                onTap: () => Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (context) => Orderscreen()))),
            ListTile(
                leading: Icon(Icons.group, color: Color(0xFF1E3A8A)),
                title: Text('Manage Users'),
                onTap: () => Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (context) => CustomerScreen()))),


          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: Row(
              children: categories.map((cat) {
                bool isSelected = selectedCategory == cat;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => selectedCategory = cat),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.indigo : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Text(cat,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: fetchProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.isEmpty)
                  return Center(child: Text('Data Not Found'));
                List<Map<String, dynamic>> products = snapshot.data!;
                if (selectedCategory != 'All Product') {
                  products =
                      products.where((p) => p['category'] == selectedCategory).toList();
                }
                return ListView.builder(
                  padding: EdgeInsets.all(12),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    var product = products[index];

                    int stock = 0;
                    try {
                      stock = int.parse(product['quantity'].toString());
                    } catch (_) {}

                    String stockText;
                    Color stockColor;
                    if (stock <= 0) {
                      stockText = "Out of Stock";
                      stockColor = Colors.red;
                    } else if (stock <= 3) {
                      stockText = "Low Stock ($stock)";
                      stockColor = Colors.orange;
                    } else {
                      stockText = "In Stock ($stock)";
                      stockColor = Colors.green;
                    }

                    return Container(
                      margin: EdgeInsets.symmetric(vertical: 8),
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.grey.shade300)),
                      child: Row(
                        children: [
                          ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                  product['imageUrl'] ?? '',
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      Icon(Icons.broken_image, size: 80))),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(product['productName'] ?? "No Name",
                                    style: TextStyle(fontWeight: FontWeight.bold)),
                                Text("${product['brand'] ?? ''} | ${product['category'] ?? ''}", style: TextStyle(color: Colors.grey, fontSize: 15)),
                                Text("Rs ${product['price'].toString()}",
                                    style: TextStyle(color: Colors.indigo)),
                                SizedBox(height: 4),
                                Text(stockText,
                                    style: TextStyle(
                                        color: stockColor,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              TextEditingController nameController = TextEditingController(text: product['productName']);
                              TextEditingController priceController = TextEditingController(text: product['price'].toString());
                              TextEditingController imgController = TextEditingController(text: product['imageUrl'] ?? "");
                              TextEditingController ramController = TextEditingController(text: product['memory'] ?? "");
                              TextEditingController procController = TextEditingController(text: product['processor'] ?? "");
                              TextEditingController gpuController = TextEditingController(text: product['graphics'] ?? "");
                              TextEditingController dispController = TextEditingController(text: product['displaySize'] ?? "");
                              TextEditingController descController = TextEditingController(text: product['description'] ?? "");
                              TextEditingController quantityController = TextEditingController(text: product['quantity'].toString());

                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text("Edit Product"),
                                  content: SingleChildScrollView(
                                    child: Column(
                                      children: [
                                        TextField(controller: imgController, decoration: InputDecoration(labelText: "Image URL")),
                                        TextField(controller: nameController, decoration: InputDecoration(labelText: "Product Name")),
                                        TextField(controller: priceController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: "Price")),
                                        TextField(controller: quantityController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: "Quantity")),
                                        TextField(controller: ramController, decoration: InputDecoration(labelText: "RAM")),
                                        TextField(controller: procController, decoration: InputDecoration(labelText: "Processor")),
                                        TextField(controller: gpuController, decoration: InputDecoration(labelText: "Graphics")),
                                        TextField(controller: dispController, decoration: InputDecoration(labelText: "Display Size")),
                                        TextField(controller: descController, maxLines: 3, decoration: InputDecoration(labelText: "Description")),
                                      ],
                                    ),
                                  ),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
                                    ElevatedButton(
                                      onPressed: () async {
                                        // FIXED LOGIC: Price ko safely parse kar rahe hain
                                        String pText = priceController.text.replaceAll(RegExp(r'[^0-9.]'), '');

                                        await FirebaseFirestore.instance
                                            .collection('Products')
                                            .doc(product['id'])
                                            .update({
                                          'imageUrl': imgController.text,
                                          'productName': nameController.text,
                                          'price': double.tryParse(pText) ?? (double.tryParse(product['price'].toString()) ?? 0.0),
                                          'quantity': int.tryParse(quantityController.text) ?? 0,
                                          'memory': ramController.text,
                                          'processor': procController.text,
                                          'graphics': gpuController.text,
                                          'displaySize': dispController.text,
                                          'description': descController.text,
                                        });
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Updated Successfully!")));
                                      },
                                      child: Text("Update"),
                                    )
                                  ],
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: Text("Confirm Delete"),
                                  content: Text("Are you sure you want to delete this product?"),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Cancel")),
                                    TextButton(onPressed: () => Navigator.pop(context, true), child: Text("Delete")),
                                  ],
                                ),
                              );
                              if (confirm ?? false) {
                                await FirebaseFirestore.instance.collection('Products').doc(product['id']).delete();
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Color(0xFF1E3A8A),
        unselectedItemColor: Colors.grey,
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AdminDashboardScreen()));
          if (index == 1) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Productscreen()));
          if (index == 2) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Orderscreen()));
          if (index == 3) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CustomerScreen()));
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.laptop_mac), label: 'Products'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Users'),
        ],
      ),
    );
  }
}