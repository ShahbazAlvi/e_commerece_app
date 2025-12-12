// lib/screens/category_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'product_detail_screen.dart';

class CategoryScreen extends StatefulWidget {
  final String categoryName;

  const CategoryScreen({super.key, required this.categoryName});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<Map<String, dynamic>> products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProductsByCategory();
  }

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> fetchProductsByCategory() async {
    final headers = await _getAuthHeaders();
    final baseUrl = dotenv.env['API_BASE_URL'];
    final encodedCategory = Uri.encodeComponent(widget.categoryName);
    final url = Uri.parse('$baseUrl/products/$encodedCategory');
    print(url);

    try {
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final data = decoded['data'];

        List<Map<String, dynamic>> loadedProducts = [];

        if (data is List) {
          // If data is already a list of products
          loadedProducts = List<Map<String, dynamic>>.from(data);
        } else if (data is Map && data.containsKey('products')) {
          // If data is a map containing 'products' list
          loadedProducts = List<Map<String, dynamic>>.from(data['products']);
        } else {
          // If data is something else or missing, fallback empty list
          loadedProducts = [];
        }

        setState(() {
          products = loadedProducts;
          isLoading = false;
        });
      } else {
        print('Error: ${response.statusCode}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Fetch error: $e');
      setState(() => isLoading = false);
    }

    print("Products $products");
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(title: Text(widget.categoryName)),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : products.isEmpty
          ? const Center(child: Text('No products found.'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.7,
              ),
              itemBuilder: (_, i) => _buildProductCard(products[i]),
            ),
    );
  }

  // Widget _buildProductCard(Map<String, dynamic> product) {
  //   final imageUrl = product['images']?.isNotEmpty == true
  //       ? product['images'][0]['url']
  //       : '';
  //   final name = product['name'] ?? '';
  //   final price = product['price']?.toString() ?? '0';
  //
  //   return GestureDetector(
  //     onTap: () {
  //       Navigator.push(
  //         context,
  //         MaterialPageRoute(
  //           builder: (_) => ProductDetailScreen(product: product),
  //         ),
  //       );
  //     },
  //     child: Container(
  //       // // height: MediaQuery.of(context).size.height*0.4,
  //       // width: MediaQuery.of(context).size.height*0.4,
  //       decoration: BoxDecoration(
  //         border: Border.all(color: Colors.grey.shade300),
  //         borderRadius: BorderRadius.circular(10),
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           AspectRatio(
  //             aspectRatio: 3 / 4,
  //             child: ClipRRect(
  //               borderRadius: const BorderRadius.vertical(
  //                 top: Radius.circular(10),
  //               ),
  //               child: imageUrl.isNotEmpty
  //                   ? Image.network(
  //                       imageUrl,
  //                       fit: BoxFit.contain,
  //                       errorBuilder: (_, __, ___) =>
  //                           const Icon(Icons.broken_image),
  //                     )
  //                   : const Center(child: Icon(Icons.image_not_supported)),
  //             ),
  //           ),
  //           Flexible(
  //             child: Padding(
  //               padding: const EdgeInsets.all(8),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
  //                   const SizedBox(height: 4),
  //                   Text(
  //                     '\$$price',
  //                     style: const TextStyle(fontWeight: FontWeight.bold),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
  Widget _buildProductCard(Map<String, dynamic> product) {
    final imageUrl = product['images']?.isNotEmpty == true
        ? product['images'][0]['url']
        : '';
    final name = product['name'] ?? '';
    final price = product['price']?.toString() ?? '0';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Image Section
            Expanded(
              flex: 7,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10),
                ),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                  const Icon(Icons.broken_image),
                )
                    : const Center(child: Icon(Icons.image_not_supported)),
              ),
            ),

            // Text Section
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center, // center text
                  children: [
                    Text(
                      '\$$price',
                      style: const TextStyle(fontWeight: FontWeight.bold,color: Colors.blueAccent),

                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
