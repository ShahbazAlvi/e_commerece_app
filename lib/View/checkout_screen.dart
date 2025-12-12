import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'package:shared_preferences/shared_preferences.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  List<Map<String, dynamic>> cartItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<String?> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userId'); // ✅ now matches
  }

  void checkUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('userId');
    print('✅ Saved userId: $id');
  }

  // Load Cart Items
  Future<void> _loadCart() async {
    final userId = await _getUserId();
    print("userId$userId");
    checkUserId();

    print('userid $userId');

    if (userId != null) {
      final url = Uri.parse('${dotenv.env['API_BASE_URL']}/cart/$userId');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['items'] != null && data['items'] is List) {
          setState(() {
            cartItems = List<Map<String, dynamic>>.from(data['items']);
            isLoading = false;
          });
        } else {
          _showErrorSnackBar('No items in cart or unexpected format');
          setState(() => isLoading = false);
        }
      } else {
        _showErrorSnackBar('Failed to load cart');
        setState(() => isLoading = false);
      }
    } else {
      _showErrorSnackBar('User is not logged in');
      setState(() => isLoading = false);
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Remove item from cart (both locally and in the API)
  Future<void> removeItemFromCart(String userId, String productId) async {
    if (userId.isNotEmpty && productId.isNotEmpty) {
      final url = Uri.parse('${dotenv.env['API_BASE_URL']}/cart/remove');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId, 'productId': productId}),
      );

      if (response.statusCode == 200) {
        _showSuccessSnackBar('Item removed from cart');
        // Reload the cart after removal
        _loadCart();
      } else {
        _showErrorSnackBar('Failed to remove item from cart');
      }
    } else {
      _showErrorSnackBar('Invalid userId or productId');
    }
  }

  // increase and decrease qunatity
  Future<void> increaseQuantity(
    String userId,
    String productId,
    int quantity,
  ) async {
    final index = cartItems.indexWhere(
      (item) => item['productId']['_id'] == productId,
    );
    if (index == -1) return;

    // ✅ This is INCREASE
    setState(() {
      cartItems[index]['quantity'] += 1;
    });
  }

  Future<void> decreaseQuantity(
    String userId,
    String productId,
    int quantity,
  ) async {
    final index = cartItems.indexWhere(
      (item) => item['productId']['_id'] == productId,
    );
    if (index == -1) return;

    // ✅ This is DECREASE
    if (quantity <= 1) {
      setState(() {
        cartItems.removeAt(index);
      });
    } else {
      setState(() {
        cartItems[index]['quantity'] -= 1;
      });
    }
  }

  // Total Amount
  double getTotalAmount() {
    return cartItems.fold(0.0, (sum, item) {
      final product = item['productId'];
      if (product != null && item['quantity'] > 0) {
        return sum + (product['price'] * item['quantity']);
      }
      return sum;
    });
  }

  // checkout btn
  Future<void> checkout() async {
    final userId = await _getUserId();
    print("userId$userId");
    checkUserId();

    print('userid $userId');

    if (userId != null) {
      final url = Uri.parse(
        '${dotenv.env['API_BASE_URL']}/transactions/create-checkout-session',
      );

      final products = cartItems
          .where(
            (item) =>
                item['quantity'] > 0 &&
                item['productId'] != null &&
                item['productId']['name'] != null &&
                item['productId']['price'] != null,
          )
          .map((item) {
            final product = item['productId'];
            return {
              'name': product['name'],
              'price': product['price'],
              'quantity': item['quantity'],
            };
          })
          .toList();

      // print('Products is $products');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'userId': userId,
          'products': products,
          'success_url': 'http://localhost:5500/myapp://success',
          'cancel_url': 'http://localhost:5500/myapp://cancel',
        }),
      );

      // print('Response is $response');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final checkoutUrl = data['url'];
        print('Checkout URL is $checkoutUrl');

        if (checkoutUrl != null) {
          final Uri uri = Uri.parse(checkoutUrl);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            _showErrorSnackBar('Could not open checkout page.');
          }
        } else {
          _showErrorSnackBar('Missing checkout URL from response.');
        }
      } else {
        final errorData = json.decode(response.body);
        String errorMessage =
            errorData['message'] ?? 'Checkout failed. Please try again.';
        _showErrorSnackBar(errorMessage);
      }
    } else {
      _showErrorSnackBar('User not logged in.');
    }
  }

  // Show Error SnackBar
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final item = cartItems[index];

                // Access product details from 'productId'
                final product = item['productId'];
                final quantity = item['quantity'];

                if (product == null) {
                  return const ListTile(
                    title: Text('No product available'),
                    subtitle: Text('Product data is missing'),
                  );
                }

                // Safely access fields to avoid null errors
                final productId = product['_id'] ?? '';
                final productName = product['name'] ?? 'Unknown';
                final productPrice = product['price'] ?? 0;
                final userId = product['userId'] ?? '';

                return ListTile(
                  title: Text(productName),
                  subtitle: Text('Price: \$$productPrice x $quantity'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          // 🔻 Decrease quantity (− button)
                          decreaseQuantity(userId, productId, quantity); //
                        },
                      ),
                      Text('Qty: $quantity'),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          // 🔺 Increase quantity (+ button)
                          increaseQuantity(userId, productId, quantity);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  '\$${getTotalAmount().toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: checkout,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Proceed to Checkout'),
            ),
          ],
        ),
      ),
    );
  }
}
