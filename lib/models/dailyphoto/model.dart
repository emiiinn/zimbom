import 'package:zimbom/core/exports.dart';

class DailyPhotoEntry {
  final String url;
  final DateTime? time;

  DailyPhotoEntry({required this.url, this.time});

  factory DailyPhotoEntry.fromMap(Map<String, dynamic>? map) {
    if (map == null) return DailyPhotoEntry(url: '');
    return DailyPhotoEntry(
      url: map['url'] ?? '',
      time: (map['time'] as Timestamp?)?.toDate(),
    );
  }
}

class DailyPhotoDoc {
  final String dateId;
  final DailyPhotoEntry? esmaEntry;
  final DailyPhotoEntry? eminEntry;

  DailyPhotoDoc({required this.dateId, this.esmaEntry, this.eminEntry});

  factory DailyPhotoDoc.fromFirestore(String dateId, Map<String, dynamic> data) {
    return DailyPhotoDoc(
      dateId: dateId,
      esmaEntry: data["esma"] != null ? DailyPhotoEntry.fromMap(data["esma"]) : null,
      eminEntry: data["emin"] != null ? DailyPhotoEntry.fromMap(data["emin"]) : null,
    );
  }
}