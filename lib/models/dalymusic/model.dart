import 'package:zimbom/core/exports.dart';

class DailySongEntry {
  final String url;
  final String? title;
  final String? artist;
  final String? cover;
  final DateTime? time;

  DailySongEntry({required this.url, this.title, this.artist, this.cover, this.time});

  factory DailySongEntry.fromMap(Map<String, dynamic>? map) {
    if (map == null) return DailySongEntry(url: '');
    return DailySongEntry(
      url: map['url'] ?? '',
      title: map['title'],
      artist: map['artist'],
      cover: map['cover'],
      time: (map['time'] as Timestamp?)?.toDate(),
    );
  }
}

class DailySongDoc {
  final String dateId;
  final DailySongEntry? benEntry;
  final DailySongEntry? oEntry;

  DailySongDoc({required this.dateId, this.benEntry, this.oEntry});

  factory DailySongDoc.fromFirestore(String dateId, Map<String, dynamic> data) {
    return DailySongDoc(
      dateId: dateId,
      benEntry: data[ben] != null ? DailySongEntry.fromMap(data[ben]) : null,
      oEntry: data[o] != null ? DailySongEntry.fromMap(data[o]) : null,
    );
  }
}