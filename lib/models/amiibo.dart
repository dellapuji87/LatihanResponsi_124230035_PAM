class Amiibo {
  final String head;
  final String tail;
  final String name;
  final String amiiboSeries;
  final String character;
  final String gameSeries;
  final String image;
  final String type;
  final Map<String, String?> release; // String? untuk handle null di region

  Amiibo({
    required this.head,
    required this.tail,
    required this.name,
    required this.amiiboSeries,
    required this.character,
    required this.gameSeries,
    required this.image,
    required this.type,
    required this.release,
  });

  factory Amiibo.fromJson(Map<String, dynamic> json) {
    // Null-safe casting untuk semua field
    final head = json['head'] as String? ?? '';
    final tail = json['tail'] as String? ?? '';
    final name = json['name'] as String? ?? 'Unknown';
    final amiiboSeries = json['amiiboSeries'] as String? ?? 'Unknown';
    final character = json['character'] as String? ?? 'Unknown';
    final gameSeries = json['gameSeries'] as String? ?? 'Unknown';
    final image = json['image'] as String? ?? '';
    final type = json['type'] as String? ?? 'Unknown';

    // Handle release: selalu Map, tapi value bisa null
    Map<String, dynamic>? releaseRaw = json['release'] as Map<String, dynamic>?;
    Map<String, String?> release = {};
    if (releaseRaw != null) {
      releaseRaw.forEach((key, value) {
        release[key] = value?.toString(); // Null tetap null, string jadi string
      });
    }
    // Default kalau release kosong (jarang banget)
    if (release.isEmpty) {
      release = {'au': null, 'eu': null, 'jp': null, 'na': null};
    }

    return Amiibo(
      head: head,
      tail: tail,
      name: name,
      amiiboSeries: amiiboSeries,
      character: character,
      gameSeries: gameSeries,
      image: image,
      type: type,
      release: release,
    );
  }

  String get key => head + tail;

  // Untuk Hive: convert null ke string kosong biar aman
  Map<String, dynamic> toJson() => {
        'head': head,
        'tail': tail,
        'name': name,
        'amiiboSeries': amiiboSeries,
        'character': character,
        'gameSeries': gameSeries,
        'image': image,
        'type': type,
        'release': release.map((key, value) => MapEntry(key, value ?? '')), // Null jadi ''
      };
}