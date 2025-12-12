//import 'package:e_commerece_app/confirmation_screen.dart';
import 'package:flutter/material.dart';

import 'confirmation_screen.dart';

class PaymentScreen1 extends StatelessWidget {
  final double subtotal = 160.0;
  final double discountPercent = 5.0;
  final double shipping = 10.0;

  const PaymentScreen1({super.key});

  @override
  Widget build(BuildContext context) {
    final double discountAmount = subtotal * (discountPercent / 100);
    final double total = subtotal - discountAmount + shipping;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text("Payment", style: TextStyle(color: Colors.black)),
        actions: const <Widget>[
          Icon(Icons.notifications_none, color: Colors.black),
          SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            /// Credit Card UI
            Container(
              height: 200,
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: NetworkImage('https://i.imgur.com/lC6FZ5M.png'),
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            const SizedBox(height: 24),

            /// Price Summary
            _buildPriceRow("Subtotal", "\$${subtotal.toStringAsFixed(2)}"),
            _buildPriceRow(
              "Discount",
              "${discountPercent.toStringAsFixed(0)}%",
            ),
            _buildPriceRow("Shipping", "\$${shipping.toStringAsFixed(2)}"),
            const Divider(),
            _buildPriceRow(
              "Total",
              "\$${total.toStringAsFixed(2)}",
              isBold: true,
            ),
            const SizedBox(height: 24),

            /// Add Card Section
            InkWell(
              onTap: () {
                // Handle add card tap
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blueAccent, width: 1.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(Icons.add, color: Colors.blueAccent),
                    SizedBox(width: 8),
                    Text(
                      "Add Card",
                      style: TextStyle(color: Colors.blueAccent),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),

            /// Checkout Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (BuildContext context) =>
                          const ConfirmationScreen(),
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Payment Successful")),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text("Checkout", style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: 15,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
