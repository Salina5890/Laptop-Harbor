import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  // Controllers
  final productNameController = TextEditingController();
  final productPriceController = TextEditingController();
  final productImgController = TextEditingController();
  final productDescriptionController = TextEditingController();
  final productModelController = TextEditingController();
  final productQuantityController = TextEditingController();
  final productBatteryController = TextEditingController();
  final productWarrantyController = TextEditingController();
  final productSkuController = TextEditingController();

  String? selectedBrand;
  String? selectedCategory;
  String? selectedProcessor;
  String? selectedRam;
  String? selectedStorage;
  String? selectedGraphics;
  String? selectedDisplay;

  bool isUploading = false;
  final String cloudName = 'don1e4hj5';
  final String uploadPreset = 'flutter_upload';

  // Validation Logic
  bool validateForm() {
    return productNameController.text.isNotEmpty &&
        selectedBrand != null &&
        productModelController.text.isNotEmpty &&
        selectedCategory != null &&
        productImgController.text.isNotEmpty &&
        productPriceController.text.isNotEmpty &&
        productQuantityController.text.isNotEmpty &&
        productSkuController.text.isNotEmpty;
  }

  // Data Map (Updated with Dell Graphics)
  final Map<String, Map<String, List<String>>> brandData = {
    "Apple": {"Processor": ["Apple M2", "Apple M3"], "Graphics": ["Apple 8-core GPU", "Apple 10-core GPU"], "Display": ["13.3-inch", "13.6-inch", "14.2-inch"]},
    "HP": {"Processor": ["Intel i7", "Intel i9", "AMD Ryzen 7"], "Graphics": ["NVIDIA RTX 4050", "Integrated"], "Display": ["15.6-inch", "16-inch"]},
    "Dell": {"Processor": ["Intel i7", "Intel i9"], "Graphics": ["Intel Iris Xe Graphics", "NVIDIA RTX 4060", "Integrated"], "Display": ["13.4-inch", "15.6-inch"]},
    "LENOVO": {"Processor": ["Intel i7", "AMD Ryzen 9"], "Graphics": ["NVIDIA RTX 4070", "Integrated"], "Display": ["14-inch", "16-inch"]},
  };

  void onBrandChanged(String? value) {
    setState(() {
      selectedBrand = value;
      selectedProcessor = null;
      selectedGraphics = null;
      selectedDisplay = null;
    });
  }

  Future<void> addProduct() async {
    if (!validateForm()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields!'), backgroundColor: Colors.red));
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('Products').add({
        'productName': productNameController.text,
        'brand': selectedBrand,
        'modelNumber': productModelController.text,
        'category': selectedCategory,
        'processor': selectedProcessor,
        'memory': selectedRam,
        'storage': selectedStorage,
        'graphics': selectedGraphics,
        'displaySize': selectedDisplay,
        'battery': productBatteryController.text,
        'warranty': productWarrantyController.text,
        'description': productDescriptionController.text,
        'price': productPriceController.text,
        'quantity': productQuantityController.text,
        'sku': productSkuController.text,
        'imageUrl': productImgController.text,
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product Added Successfully!'), backgroundColor: Colors.indigo));
      // Optionally clear fields here
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add product.'), backgroundColor: Colors.red));
    }
  }

  Future<void> pickAndUploadImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;
    setState(() => isUploading = true);
    try {
      final bytes = await image.readAsBytes();
      final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
      var request = http.MultipartRequest('POST', url);
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(http.MultipartFile.fromBytes('file', bytes, filename: 'product.jpg'));
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      if (response.statusCode == 200) {
        setState(() => productImgController.text = json.decode(responseData)['secure_url']);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => isUploading = false);
    }
  }

  Widget buildTextField(String label, TextEditingController controller, {TextInputType keyboardType = TextInputType.text, int maxLines = 1, bool isImage = false}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      const SizedBox(height: 5),
      TextField(controller: controller, keyboardType: keyboardType, maxLines: maxLines, decoration: InputDecoration(border: const OutlineInputBorder(), contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12), suffixIcon: isImage ? (isUploading ? const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()) : IconButton(icon: const Icon(Icons.upload_file), onPressed: pickAndUploadImage)) : null)),
      const SizedBox(height: 10),
    ]);
  }

  Widget buildDropdown(String label, List<String> items, String? selectedValue, Function(String?) onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      const SizedBox(height: 5),
      DropdownButtonFormField(decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12)), value: selectedValue, items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: onChanged),
      const SizedBox(height: 10),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(title: const Text("Add New Product")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            buildTextField("Product Name", productNameController),
            buildDropdown("Brand", brandData.keys.toList(), selectedBrand, onBrandChanged),
            buildTextField("Model Number", productModelController),
            buildDropdown("Category", ["Ultrabook", "Gaming", "Business"], selectedCategory, (v) => setState(() => selectedCategory = v)),
          ])),
          const SizedBox(height: 16),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (selectedBrand != null) ...[
              buildDropdown("Processor", brandData[selectedBrand]!["Processor"]!, selectedProcessor, (v) => setState(() => selectedProcessor = v)),
              buildDropdown("Graphics Card", brandData[selectedBrand]!["Graphics"]!, selectedGraphics, (v) => setState(() => selectedGraphics = v)),
              buildDropdown("Display Size", brandData[selectedBrand]!["Display"]!, selectedDisplay, (v) => setState(() => selectedDisplay = v)),
            ],
            buildDropdown("RAM", ["8GB", "16GB", "32GB"], selectedRam, (v) => setState(() => selectedRam = v)),
            buildDropdown("Storage", ["256GB SSD", "512GB SSD", "1TB SSD"], selectedStorage, (v) => setState(() => selectedStorage = v)),
            buildTextField("Battery", productBatteryController),
            buildTextField("Warranty", productWarrantyController),
          ])),
          const SizedBox(height: 16),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)), child: buildTextField("Product Description", productDescriptionController, maxLines: 4)),
          const SizedBox(height: 16),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)), child: buildTextField("Image URL", productImgController, isImage: true)),
          const SizedBox(height: 16),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)), child: Column(children: [
            buildTextField("Price (PKR)", productPriceController, keyboardType: TextInputType.number),
            buildTextField("Stock Quantity", productQuantityController, keyboardType: TextInputType.number),
            buildTextField("SKU", productSkuController),
          ])),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel"))),
            const SizedBox(width: 16),
            Expanded(child: ElevatedButton(onPressed: addProduct, child: const Text("Save Product"))),
          ]),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }
}