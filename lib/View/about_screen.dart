import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Wahid Foods SMC'),
        backgroundColor: Colors.blueAccent,
      ),
      body: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 24),
        child: Column(
          children: [
            Text(
              'About Wahid Foods SMC',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'WahidFoodsSMC is your one-stop destination for premium electronics, fashion, '
              'home essentials, and more. We are committed to providing a seamless and enjoyable '
              'shopping experience, with a focus on quality, value, and customer satisfaction.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15.5, height: 1.5),
            ),
            SizedBox(height: 30),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  AboutCard(
                    emoji: '🚚',
                    title: 'Fast Shipping',
                    description:
                        'Get your orders delivered quickly and reliably, wherever you are.',
                    border: true,
                  ),
                  SizedBox(height: 20),
                  AboutCard(
                    emoji: '🔒',
                    title: 'Secure Payments',
                    description:
                        'Your transactions are protected with industry-leading security.',
                  ),
                  SizedBox(height: 20),
                  AboutCard(
                    emoji: '💬',
                    title: '24/7 Support',
                    description:
                        'Our support team is always here to help you with any questions.',
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Text(
              '© 2025 Wahid Foods SMC. All rights reserved.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String description;
  final bool border;

  const AboutCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.description,
    this.border = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: border ? Border.all(color: Colors.teal.shade100) : null,
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x11000000),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 30)),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5),
            ),
          ],
        ),
      ),
    );
  }
}
