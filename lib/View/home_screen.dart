import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../widgets/AppColors.dart';
import 'website_screen.dart';
import 'category_screen.dart';
import 'transaction_history.dart';
import 'product_detail_screen.dart';
import 'product_screen.dart';
import 'return_policy_screen.dart';
import 'checkout_screen.dart';
import 'sign_in.dart';
import 'about_screen.dart';
import 'disclaimer_screen.dart';
import 'contact_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, String>> categories = [];
  List<Map<String, dynamic>> featured = [];
  bool isLoading = true;

  void checkUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('userId');
    print('✅ Saved userId: $id');
  }

  @override
  void initState() {
    super.initState();
    checkUserId();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    await Future.wait([fetchCategories(), fetchFeaturedProducts()]);
    setState(() => isLoading = false);
  }

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> fetchCategories() async {
    final headers = await _getAuthHeaders();

    final baseUrl = dotenv.env['API_BASE_URL'] ?? '';
    if (baseUrl.isEmpty) {
      print('❌ API_BASE_URL not set in .env');
      return;
    }

    final url = Uri.parse('$baseUrl/categories');

    print('🔗 Fetching categories from: $url');

    try {
      final res = await http.get(url, headers: headers);
      print('📶 Categories response status: ${res.statusCode}');
      if (res.statusCode == 200) {
        final decoded = json.decode(res.body);
        final List<dynamic> dataList = decoded is List
            ? decoded
            : (decoded['data'] ?? []);

        final List<Map<String, String>> parsed = dataList.map((item) {
          final map = <String, String>{};
          if (item is Map) {
            item.forEach((key, value) {
              map[key.toString()] = value?.toString() ?? '';
            });
          }
          return map;
        }).toList();

        setState(() {
          categories = parsed;
        });
      } else {
        print('❌ Failed loading categories: ${res.statusCode}');
        print('Response body: ${res.body}');
      }
    } catch (e) {
      print('❌ Error fetching categories: $e');
    }
  }

  Future<void> fetchFeaturedProducts() async {
    final headers = await _getAuthHeaders();

    final baseUrl = dotenv.env['API_BASE_URL'] ?? '';
    if (baseUrl.isEmpty) {
      print('❌ API_BASE_URL not set in .env');
      return;
    }

    final url = Uri.parse('$baseUrl/products/features');

    print('🔗 Fetching featured products from: $url');

    try {
      final res = await http.get(url, headers: headers);
      print('📶 Featured products response status: ${res.statusCode}');
      if (res.statusCode == 200) {
        final decoded = json.decode(res.body);
        final dataList = decoded['data'] ?? [];

        setState(() {
          featured = List<Map<String, dynamic>>.from(dataList);
        });
      } else {
        print('❌ Failed loading featured products: ${res.statusCode}');
        print('Response body: ${res.body}');
      }
    } catch (e) {
      print('❌ Error fetching featured products: $e');
    }
  }

  Color _parseHex(String hex) {
    final hexClean = hex.replaceAll('#', '').padLeft(8, 'FF');
    return Color(int.tryParse(hexClean, radix: 16) ?? 0xFF2196F3);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(title: const Text('Home Screen')),
      drawer: _buildDrawer(),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // _buildSearchBox(),
                    // const SizedBox(height: 20),
                    _buildCategorySection(),
                    const SizedBox(height: 20),
                    _buildFeaturedSection(),
                  ],
                ),
              ),
            ),
    );
  }

  // Widget _buildSearchBox() => Container(
  //   padding: const EdgeInsets.symmetric(horizontal: 16),
  //   decoration: BoxDecoration(
  //     color: Colors.grey[200],
  //     borderRadius: BorderRadius.circular(12),
  //   ),
  //   child: const TextField(
  //     decoration: InputDecoration(
  //       hintText: 'Search Your Product',
  //       border: InputBorder.none,
  //       icon: Icon(Icons.search),
  //     ),
  //   ),
  // );

  Widget _buildCategorySection() => SizedBox(
    height: 90,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: categories.length,
      itemBuilder: (_, i) {
        final cat = categories[i];
        final title = cat['name'] ?? cat['title'] ?? 'Unknown';
        final colorStr = cat['color'] ?? '#2196F3';

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CategoryScreen(categoryName: title),
              ),
            );
          },
          child: Container(
            width: 110,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: _parseHex(colorStr),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Center(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.text,
                ),
                maxLines: 2, // only one line
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _buildFeaturedSection() => SizedBox(
    //height: 350,
    height: MediaQuery.of(context).size.height*0.35,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: featured.length,
      itemBuilder: (_, i) => _buildFeaturedCard(featured[i]),
    ),
  );

  // Widget _buildFeaturedCard(Map<String, dynamic> prod) {
  //   final title = prod['name'] ?? '';
  //   final price = prod['price']?.toString() ?? '0';
  //   final image = prod['images']?.isNotEmpty == true
  //       ? prod['images'][0]['url']
  //       : '';
  //   final description = prod['description'] ?? '';
  //
  //   return GestureDetector(
  //     onTap: () {
  //       Navigator.push(
  //         context,
  //         MaterialPageRoute(builder: (_) => ProductDetailScreen(product: prod)),
  //       );
  //     },
  //     child: Container(
  //       width: 180,
  //       margin: const EdgeInsets.only(right: 16),
  //       padding: const EdgeInsets.all(8),
  //       decoration: BoxDecoration(
  //         border: Border.all(color: Colors.grey.shade300),
  //         borderRadius: BorderRadius.circular(12),
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           AspectRatio(
  //             aspectRatio: 3 / 4,
  //             child: ClipRRect(
  //               borderRadius: BorderRadius.circular(12),
  //               child: image.isNotEmpty
  //                   ? InteractiveViewer(
  //                       child: Image.network(
  //                         image,
  //                         fit: BoxFit.cover,
  //                         errorBuilder: (_, __, ___) =>
  //                             const Icon(Icons.broken_image),
  //                       ),
  //                     )
  //                   : const Center(child: Icon(Icons.image_not_supported)),
  //             ),
  //           ),
  //           const SizedBox(height: 8),
  //           Text(
  //             '\$$price',
  //             style: const TextStyle(fontWeight: FontWeight.bold),
  //           ),
  //           Text(title, style: const TextStyle(color: Colors.grey)),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildFeaturedCard(Map<String, dynamic> prod) {
    final title = prod['name'] ?? '';
    final price = prod['price']?.toString() ?? '0';
    final image = prod['images']?.isNotEmpty == true
        ? prod['images'][0]['url']
        : '';
    final description = prod['description'] ?? '';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: prod)),
        );
      },
      child: Container(
        height: MediaQuery.of(context).size.height * 0.2,
        width: MediaQuery.of(context).size.width*0.5,
        //width: 180,
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
         // mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 180, // fixed height for image area
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: image.isNotEmpty
                    ? InteractiveViewer(
                  child: Image.network(
                    image,
                    fit: BoxFit.contain, // full image inside area
                    width: double.infinity,
                    errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image),
                  ),
                )
                    : const Center(child: Icon(Icons.image_not_supported)),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                '\$$price',
                style: const TextStyle(fontWeight: FontWeight.bold,color:AppColors.primary),
              ),
            ),
            Align(
              alignment: Alignment.center,
                child: Text(title, style: const TextStyle(color: Colors.black),
                  textAlign: TextAlign.center,)),
          ],
        ),
      ),
    );
  }


  Widget _buildDrawer() {
    return Drawer(
      //backgroundColor: AppColors.primary,
      child: Column(
        children: [
          FutureBuilder<SharedPreferences>(
            future: SharedPreferences.getInstance(),
            builder: (context, snap) {
              final email = snap.data?.getString('email') ?? '';
              final username = snap.data?.getString('username') ?? '';
              return UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  color: AppColors.primary, //  Change header background color here
                ),
                accountName: Text(username),
                accountEmail: Text(email),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: AppColors.background,
                  child: Text(
                    username.isNotEmpty ? username[0].toUpperCase() : 'Null',
                    style: const TextStyle(fontSize: 40, color:AppColors.text),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          ...[
            'Product',
            'Website',
            'Return Policy',
            'Disclaimer',
            'Check Out/Cart',
            'Transaction History',
            'About',
            'Contact',
            'Logout',
          ].map(
            (label) => ListTile(
              title: Text(label),
              onTap: () => _onDrawerItemTap(context, label),
            ),
          ),
        ],
      ),
    );
  }

  void _onDrawerItemTap(BuildContext context, String label) {
    switch (label) {
      case 'Product':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProductScreen()),
        );
        break;
      case 'Website':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const WebsiteScreen()),
        );
        break;
      case 'Return Policy':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ReturnPolicyScreen()),
        );
        break;
      case 'Disclaimer':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DisclaimerScreen()),
        );
        break;
      case 'Check Out/Cart':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CheckoutScreen()),
        );
        break;
      case 'Transaction History':
        _navigateToTransactionHistory(context);
        break;
      case 'About':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AboutScreen()),
        );
        break;
      case 'Contact':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ContactUsScreen()),
        );
        break;
      case 'Logout':
        logout(context);
        break;
      default:
        Navigator.pop(context);
    }
  }

  Future<void> _navigateToTransactionHistory(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId') ?? '';
    final token = prefs.getString('token') ?? '';

    if (userId.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TransactionHistory(userId: userId, authToken: token),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User ID not found. Please log in again.'),
        ),
      );
    }
  }

  void logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }
}
