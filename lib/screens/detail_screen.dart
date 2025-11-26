// lib/screens/detail_screen.dart

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/amiibo.dart';
import '../service/hive_service.dart';

class DetailScreen extends StatelessWidget {
  final Amiibo amiibo;

  const DetailScreen({super.key, required this.amiibo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(amiibo.name),
        actions: [
          ValueListenableBuilder(
            valueListenable: Hive.box('favorites').listenable(),
            builder: (context, box, _) {
              final isFav = HiveService.isFavorite(amiibo);
              return IconButton(
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
                color: isFav ? Colors.red : Colors.white,
                onPressed: () => HiveService.toggleFavorite(amiibo),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.network(
                  amiibo.image,
                  height: 320,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Nama sebagai judul besar
            Text(
              amiibo.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.pink,
              ),
            ),
            const SizedBox(height: 8),
            

            // Card Info Utama (Character, Game Series, dll)
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow("Character", amiibo.character),
                    const Divider(height: 24),
                    _infoRow("Game Series", amiibo.gameSeries),
                    const Divider(height: 24),
                    _infoRow("Amiibo Series", amiibo.amiiboSeries),
                    const Divider(height: 24),
                    _infoRow("Type", amiibo.type),
                    const Divider(height: 24),
                    _infoRow("Head", amiibo.head),
                    const Divider(height: 24),
                    _infoRow("Tail", amiibo.tail),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Card Release Dates (satu card aja)
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Release Dates",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...amiibo.release.entries.map((e) {
                      final region = {
                        'au': 'Australia',
                        'eu': 'Europe',
                        'jp': 'Japan',
                        'na': 'North America',
                      }[e.key] ?? e.key.toUpperCase();

                      final date = e.value ?? "Not released";

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              region,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              date,
                              style: TextStyle(color: date == "Not released" ? Colors.grey : null),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.pink,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(fontSize: 16),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}