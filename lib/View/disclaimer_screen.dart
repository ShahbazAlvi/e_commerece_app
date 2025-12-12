import 'package:flutter/material.dart';

class DisclaimerScreen extends StatelessWidget {
  const DisclaimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Disclaimer'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Center(
              child: Text(
                'Product Disclaimer',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 5 Cards in Grid Layout
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: const [
                  DisclaimerCard(
                    icon: Icons.warning_amber_rounded,
                    title: 'Accuracy of Information',
                    description:
                        'We strive for accuracy but cannot guarantee all descriptions and prices are error-free or up-to-date.',
                  ),
                  DisclaimerCard(
                    icon: Icons.inventory_2_rounded,
                    title: 'Product Availability',
                    description:
                        'All products are subject to availability. We may limit quantities or discontinue any product without notice.',
                  ),
                  DisclaimerCard(
                    icon: Icons.health_and_safety_rounded,
                    title: 'Health & Safety',
                    description:
                        'Read all labels and warnings before use. We are not responsible for misuse or resulting effects.',
                  ),
                  DisclaimerCard(
                    icon: Icons.link,
                    title: 'External Links',
                    description:
                        'We may link to third-party sites for more info. We’re not responsible for their content or accuracy.',
                  ),
                  DisclaimerCard(
                    icon: Icons.assignment,
                    title: 'Legal Liability',
                    description:
                        'We are not liable for any damages resulting from product misuse. See our Terms & Conditions.',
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

class DisclaimerCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const DisclaimerCard({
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
