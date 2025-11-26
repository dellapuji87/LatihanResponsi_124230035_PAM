import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/amiibo.dart';
import '../service/hive_service.dart';
import '../widgets/amiibo_card.dart';
import 'detail_screen.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Favorites")),
      body: ValueListenableBuilder(
        valueListenable: Hive.box('favorites').listenable(),
        builder: (context, box, _) {
          final favorites = HiveService.getFavorites();

          if (favorites.isEmpty) {
            return const Center(
              child: Text(
                "No favorites yet 💔",
                style: TextStyle(fontSize: 20, color: Colors.pink),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final amiibo = favorites[index];
              return Dismissible(
                key: Key(amiibo.key),
                direction: DismissDirection.horizontal,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                secondaryBackground: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) {
                  HiveService.removeFavorite(amiibo.key);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("${amiibo.name} removed from favorites")),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AmiiboCard(
                    amiibo: amiibo,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => DetailScreen(amiibo: amiibo)),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}