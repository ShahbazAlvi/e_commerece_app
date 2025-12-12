// lib/ProductDetailScreen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool isAddingToCart = false;
  bool isSuccess = false;

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> _addToCart() async {
    setState(() {
      isAddingToCart = true;
      isSuccess = false;
    });

    final headers = await _getAuthHeaders();
    final url = Uri.parse('${dotenv.env['API_BASE_URL']}/cart/add');
    final body = jsonEncode({
      "productId": widget.product['_id'],
      "quantity": 1,
    });

    try {
      final res = await http.post(url, headers: headers, body: body);
      if (res.statusCode == 200) {
        setState(() => isSuccess = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Added to cart successfully")),
        );
      } else {
        throw Exception('Failed to add to cart');
      }
    } catch (e) {
      debugPrint('Add to cart error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Error adding to cart")));
    } finally {
      setState(() => isAddingToCart = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = (product['images'] as List?) ?? [];
    final price = product['price'] ?? 0;
    final name = product['name'] ?? 'Unnamed';
    final desc = product['description'] ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (images.isNotEmpty)
              // SizedBox(
              //   height: 280,
              //   child: ListView.builder(
              //     scrollDirection: Axis.horizontal,
              //     itemCount: images.length,
              //     itemBuilder: (context, i) {
              //       final imgUrl = images[i]['url'] ?? '';
              //       return Container(
              //         margin: const EdgeInsets.only(right: 12),
              //         width: MediaQuery.of(context).size.width * 0.8,
              //         child: ClipRRect(
              //           borderRadius: BorderRadius.circular(10),
              //           child: Center(
              //             child: Image.network(
              //               imgUrl,
              //               //fit: BoxFit.cover,
              //                 fit: BoxFit.contain,
              //               errorBuilder: (_, __, ___) =>
              //                   const Icon(Icons.broken_image),
              //             ),
              //           ),
              //         ),
              //       );
              //     },
              //   ),
              // ),
              SizedBox(
                height: 280,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: images.length,
                  itemBuilder: (context, i) {
                    final imgUrl = images[i]['url'] ?? '';
                    return Container(
                      margin: const EdgeInsets.only(right: 12),
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          imgUrl,
                          fit: BoxFit.contain, // 👈 ensures full image is visible
                          errorBuilder: (_, __, ___) =>
                          const Icon(Icons.broken_image),
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 20),
            Text(
              name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '\$$price',
              style: const TextStyle(fontSize: 20, color: Colors.green),
            ),
            const SizedBox(height: 16),
            Text(desc, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton.icon(
                onPressed: isAddingToCart ? null : _addToCart,
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(isAddingToCart ? 'Adding...' : 'Add to Cart'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
