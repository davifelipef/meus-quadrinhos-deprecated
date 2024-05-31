import 'package:flutter/material.dart';

class DetailPage extends StatelessWidget {

  static const String routeName = "/detail";

  final Map<String, dynamic> item;

  const DetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(item["comic"] ?? "Detalhes",
        style: const TextStyle(
            fontSize: 20,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item["comic"] ?? "No Title",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              item["description"] ?? "No Description",
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}