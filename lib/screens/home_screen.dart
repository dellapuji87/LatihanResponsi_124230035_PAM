import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../models/amiibo.dart';
import '../service/api_service.dart';
import '../widgets/amiibo_card.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Amiibo>> _amiiboFuture;
  List<Amiibo> _allAmiibo = [];
  List<Amiibo> _filtered = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amiiboFuture = ApiService.getAllAmiibo();
    _amiiboFuture.then((list) {
      _allAmiibo = list;
      _filtered = list;
    });
    _searchController.addListener(_filter);
  }

  void _filter() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filtered = _allAmiibo
          .where(
            (a) =>
                a.name.toLowerCase().contains(query) ||
                a.gameSeries.toLowerCase().contains(query),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nintendo Amiibo List"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search Amiibo...",
                prefixIcon: const Icon(Icons.search, color: Colors.pink),
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.pink, width: 2.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.pink, width: 3),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // List + Refresh + Loading
          Expanded(
            child: RefreshIndicator(
              color: Colors.pink,
              onRefresh: () async {
                setState(() {
                  _amiiboFuture = ApiService.getAllAmiibo();
                });
              },
              child: FutureBuilder<List<Amiibo>>(
                future: _amiiboFuture,
                builder: (context, snapshot) {
                  // LOADING BULAT MUTER (PERTAMA KALI & REFRESH)
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Colors.pink,
                        strokeWidth: 5,
                      ),
                    );
                  }

                  // ERROR
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        "Error: ${snapshot.error}",
                        style: const TextStyle(color: Colors.pink),
                      ),
                    );
                  }

                  // DATA SUDAH ADA
                  if (snapshot.hasData) {
                    // Update data pertama kali
                    if (_allAmiibo.isEmpty) {
                      _allAmiibo = snapshot.data!;
                      _filtered = snapshot.data!;
                    }

                    if (_filtered.isEmpty) {
                      return const Center(
                        child: Text(
                          "No results",
                          style: TextStyle(fontSize: 18, color: Colors.pink),
                        ),
                      );
                    }

                    return AnimationLimiter(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _filtered.length,
                        itemBuilder: (context, index) {
                          final amiibo = _filtered[index];
                          return AnimationConfiguration.staggeredList(
                            position: index,
                            duration: const Duration(milliseconds: 375),
                            child: SlideAnimation(
                              verticalOffset: 50,
                              child: FadeInAnimation(
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: AmiiboCard(
                                    amiibo: amiibo,
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              DetailScreen(amiibo: amiibo),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }

                  // Fallback (nggak akan sampai sini)
                  return const SizedBox();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Skeleton tetap ada (tapi jarang dipakai karena sudah pakai loading bulat)
class CardSkeleton extends StatelessWidget {
  const CardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(radius: 40, backgroundColor: Colors.pinkAccent),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 10,
                    width: 150,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: Colors.pinkAccent),
                    ),
                  ),
                  SizedBox(height: 8),
                  SizedBox(
                    height: 10,
                    width: 100,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: Colors.pinkAccent),
                    ),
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



/*import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../models/amiibo.dart';
import '../service/api_service.dart';
import '../service/hive_service.dart';
import 'detail_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Amiibo>> _amiiboFuture;
  List<Amiibo> _allAmiibo = [];
  List<Amiibo> _filtered = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amiiboFuture = ApiService.getAllAmiibo();
    _amiiboFuture.then((list) {
      _allAmiibo = list;
      _filtered = list;
    });
    _searchController.addListener(_filter);
  }

  void _filter() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filtered = _allAmiibo
          .where((a) =>
              a.name.toLowerCase().contains(query) ||
              a.gameSeries.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nintendo Amiibo"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search Amiibo...",
                prefixIcon: const Icon(Icons.search, color: Colors.pink),
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.pink, width: 2.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.pink, width: 3),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // GRID VIEW + Refresh + Loading
          Expanded(
            child: RefreshIndicator(
              color: Colors.pink,
              onRefresh: () async {
                setState(() {
                  _amiiboFuture = ApiService.getAllAmiibo();
                });
              },
              child: FutureBuilder<List<Amiibo>>(
                future: _amiiboFuture,
                builder: (context, snapshot) {
                  // LOADING BULAT
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Colors.pink,
                        strokeWidth: 5,
                      ),
                    );
                  }

                  // ERROR
                  if (snapshot.hasError) {
                    return Center(
                      child: Text("Error: ${snapshot.error}",
                          style: const TextStyle(color: Colors.pink)),
                    );
                  }

                  // DATA READY
                  if (snapshot.hasData) {
                    if (_allAmiibo.isEmpty) {
                      _allAmiibo = snapshot.data!;
                      _filtered = snapshot.data!;
                    }

                    if (_filtered.isEmpty) {
                      return const Center(
                        child: Text(
                          "No Amiibo found",
                          style: TextStyle(fontSize: 18, color: Colors.pink),
                        ),
                      );
                    }

                    return AnimationLimiter(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: _filtered.length,
                        itemBuilder: (context, index) {
                          final amiibo = _filtered[index];

                          return AnimationConfiguration.staggeredGrid(
                            position: index,
                            duration: const Duration(milliseconds: 375),
                            columnCount: 2,
                            child: ScaleAnimation(
                              child: FadeInAnimation(
                                child: _buildAmiiboCard(amiibo),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }

                  return const SizedBox();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // CARD VERTIKAL: gambar di atas, nama + icon love di bawah
  Widget _buildAmiiboCard(Amiibo amiibo) {
    return ValueListenableBuilder(
      valueListenable: Hive.box('favorites').listenable(),
      builder: (context, box, _) {
        final isFavorite = HiveService.isFavorite(amiibo);

        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DetailScreen(amiibo: amiibo)),
            );
          },
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // GAMBAR DI ATAS
                Expanded(
                  flex: 4,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.network(
                      amiibo.image,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.pink[50],
                          child: const Center(
                            child: CircularProgressIndicator(color: Colors.pink),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // NAMA + ICON LOVE DI BAWAH
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            amiibo.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.pink,
                            size: 26,
                          ),
                          onPressed: () {
                            HiveService.toggleFavorite(amiibo);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}*/

