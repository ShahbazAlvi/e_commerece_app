import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Transaction {
  final String id;
  final String status;
  final double amount;
  final DateTime date;

  Transaction({
    required this.id,
    required this.status,
    required this.amount,
    required this.date,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['_id']?.toString() ?? 'N/A',
      status: json['status'] ?? 'Unknown',
      amount: (json['amount'] is num)
          ? (json['amount'] as num).toDouble()
          : double.tryParse(json['amount']?.toString() ?? '') ?? 0.0,
      date: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}

class TransactionHistory extends StatefulWidget {
  final String userId;
  final String authToken;

  const TransactionHistory({
    super.key,
    required this.userId,
    required this.authToken,
  });

  @override
  State<TransactionHistory> createState() => _TransactionHistoryState();
}

class _TransactionHistoryState extends State<TransactionHistory> {
  bool isLoading = true;
  String errorMessage = '';
  List<Transaction> transactions = [];

  @override
  void initState() {
    super.initState();
    fetchTransactionHistory();
  }

  Future<void> fetchTransactionHistory() async {
    final baseUrl = dotenv.env['API_BASE_URL'] ?? '';
    if (baseUrl.isEmpty) {
      setState(() {
        errorMessage = 'API_BASE_URL not set in .env file.';
        isLoading = false;
      });
      return;
    }

    final url = Uri.parse(
      '${baseUrl.replaceAll(RegExp(r"/$"), "")}/transactions/transaction-history/${widget.userId}',
    );
    print('Requesting: $url');

    try {
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${widget.authToken}',
      };

      final response = await http.get(url, headers: headers);

      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      if (response.statusCode == 200 &&
          response.headers['content-type']?.contains('application/json') ==
              true) {
        final decoded = jsonDecode(response.body);

        // Assuming the backend returns a list directly or inside `transactions`
        final List<dynamic> txList = decoded is List
            ? decoded
            : decoded['transactions'] ?? decoded['data'] ?? [];

        final List<Transaction> fetched = txList
            .map((json) => Transaction.fromJson(json))
            .toList();

        setState(() {
          transactions = fetched;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage =
              'Error ${response.statusCode}: ${response.reasonPhrase}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Exception: $e';
        isLoading = false;
      });
    }
  }

  String formatDate(DateTime dt) {
    return "${dt.day.toString().padLeft(2, '0')}/"
        "${dt.month.toString().padLeft(2, '0')}/"
        "${dt.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction History')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
          ? Center(
              child: Text(
                errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
            )
          : transactions.isEmpty
          ? const Center(child: Text('No transactions found.'))
          : ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final tx = transactions[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 16,
                  ),
                  child: ListTile(
                    title: Text('Transaction ID: ${tx.id}'),
                    subtitle: Text(
                      'Status: ${tx.status}\nDate: ${formatDate(tx.date)}',
                    ),
                    trailing: Text('\$${tx.amount.toStringAsFixed(2)}'),
                  ),
                );
              },
            ),
    );
  }
}
