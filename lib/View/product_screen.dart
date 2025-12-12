import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'product_detail_screen.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  List<Map<String, dynamic>> products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> _loadProducts() async {
    final headers = await _getAuthHeaders();
    final baseUrl = dotenv.env['API_BASE_URL'] ?? '';

    if (baseUrl.isEmpty) {
      print('❌ API_BASE_URL is not set');
      return;
    }

    final url = Uri.parse('$baseUrl/products');
    print('📡 Fetching products from: $url');

    try {
      final res = await http.get(url, headers: headers);
      print('📶 Response status: ${res.statusCode}');

      if (res.statusCode == 200) {
        final decoded = json.decode(res.body);
        final dataList = decoded['data'] ?? [];

        setState(() {
          products = List<Map<String, dynamic>>.from(dataList);
          isLoading = false;
        });
      } else {
        print('❌ Failed to load products: ${res.body}');
      }
    } catch (e) {
      print('❌ Error fetching products: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        backgroundColor: Colors.blueAccent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(children: [_buildProductList()]),
              ),
            ),
    );
  }

  Widget _buildProductList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      itemBuilder: (_, i) {
        final prod = products[i];
        final title = prod['name'] ?? '';
        final price = prod['price']?.toString() ?? '0';
        final image = prod['images']?.isNotEmpty == true
            ? prod['images'][0]['url']
            : '';

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: prod),
              ),
            );
          },
          child: Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              leading: image.isNotEmpty
                  ? Image.network(
                      image,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.broken_image),
                    )
                  : const Icon(Icons.image_not_supported),
              title: Text(title),
              subtitle: Text('\$$price'),
            ),
          ),
        );
      },
    );
  }
}
