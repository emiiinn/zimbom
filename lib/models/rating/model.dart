import 'package:zimbom/core/exports.dart';

// bir kişinin bir yere verdiği puan + yorum (gömülü map)
class RateEntry {
  final int? star;
  final String? review;

  RateEntry({this.star, this.review});

  factory RateEntry.fromMap(Map<String, dynamic>? map) {
    if (map == null) return RateEntry();
    return RateEntry(
      star: (map['star'] as num?)?.toInt(),
      review: map['review'],
    );
  }

  // hiç puan da yorum da yoksa "henüz değerlendirmedi"
  bool get isEmpty =>
      star == null && (review == null || review!.isEmpty);
}

// puanlanan bir yer (tiramisu için gidilen bir mekan) = senin "item"ın
class RatePlace {
  final String id;
  final String title;
  final String addedBy;
  final DateTime? createdAt; // eklenme zamanı (sıralama için)
  final DateTime? visitedAt; // gidilme tarihi (kullanıcı seçer)
  final String? photoUrl; // opsiyonel fotoğraf (Storage indirme URL'i)
  final RateEntry? esmaEntry;
  final RateEntry? eminEntry;

  RatePlace({
    required this.id,
    required this.title,
    required this.addedBy,
    this.createdAt,
    this.visitedAt,
    this.photoUrl,
    this.esmaEntry,
    this.eminEntry,
  });

  factory RatePlace.fromFirestore(String id, Map<String, dynamic> data) {
    return RatePlace(
      id: id,
      title: data['title'] ?? '',
      addedBy: data['addedBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      visitedAt: (data['visitedAt'] as Timestamp?)?.toDate(),
      photoUrl: data['photoUrl'],
      esmaEntry: data['esma'] != null
          ? RateEntry.fromMap(data['esma'] as Map<String, dynamic>?)
          : null,
      eminEntry: data['emin'] != null
          ? RateEntry.fromMap(data['emin'] as Map<String, dynamic>?)
          : null,
    );
  }

  // iki yıldızın ortalaması; kimse vermediyse null
  double? get averageStar {
    final a = esmaEntry?.star;
    final b = eminEntry?.star;
    if (a == null && b == null) return null;
    if (a != null && b != null) return (a + b) / 2;
    return (a ?? b)!.toDouble();
  }
}

// üst kutu (örn. tiramisu) = RateScreen'deki kapak
class RateTopic {
  final String id;
  final String title;
  final String createdBy;
  final DateTime? createdAt;
  final int placeCount;

  RateTopic({
    required this.id,
    required this.title,
    required this.createdBy,
    this.createdAt,
    this.placeCount = 0,
  });

  factory RateTopic.fromFirestore(String id, Map<String, dynamic> data) {
    return RateTopic(
      id: id,
      title: data['title'] ?? '',
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      placeCount: (data['placeCount'] as num?)?.toInt() ?? 0,
    );
  }
}