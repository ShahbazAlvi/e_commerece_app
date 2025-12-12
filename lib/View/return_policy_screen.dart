import 'package:flutter/material.dart';

class ReturnPolicyScreen extends StatelessWidget {
  const ReturnPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Return Policy'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'Return Policy',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'We want you to love your purchase! If you\'re not satisfied, our return process is simple and transparent.',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Cards Grid
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: const [
                  ReturnPolicyCard(
                    icon: Icons.refresh,
                    title: 'Easy Returns',
                    description:
                        'You can return most products within 14 days of delivery for a full refund or exchange.',
                  ),
                  ReturnPolicyCard(
                    icon: Icons.schedule,
                    title: 'Return Window',
                    description:
                        'Returns must be initiated within 14 days of receiving your order. Items must be unused and in resalable condition.',
                  ),
                  ReturnPolicyCard(
                    icon: Icons.block,
                    title: 'Non-Returnable Items',
                    description:
                        'Certain items like perishable goods and personal care products are not eligible for return.',
                  ),
                  ReturnPolicyCard(
                    icon: Icons.attach_money,
                    title: 'Refunds',
                    description:
                        'Refunds are processed to your original payment method within 5–7 business days after return inspection.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReturnPolicyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const ReturnPolicyCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.grey.shade300,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 36, color: Colors.teal),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(description, style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}
