import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/amiibo.dart';
import '../service/hive_service.dart';

class AmiiboCard extends StatelessWidget {
  final Amiibo amiibo;
  final VoidCallback onTap;

  const AmiiboCard({super.key, required this.amiibo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  amiibo.image,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      amiibo.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.pinkAccent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      amiibo.gameSeries,
                      style: TextStyle(color: Colors.pink[700]),
                    ),
                  ],
                ),
              ),
              ValueListenableBuilder(
                valueListenable: Hive.box('favorites').listenable(),
                builder: (context, box, _) {
                  final isFav = HiveService.isFavorite(amiibo);
                  return IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.pink : Colors.pink[200],
                    ),
                    onPressed: () {
                      HiveService.toggleFavorite(amiibo);
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}