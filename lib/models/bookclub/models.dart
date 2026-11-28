import 'package:zimbom/core/exports.dart';

class BookPageEntry {
  final int page;
  final DateTime? time;

  BookPageEntry({required this.page, this.time});

  factory BookPageEntry.fromMap(Map<String, dynamic>? map) {
    if (map == null) return BookPageEntry(page: 0);
    return BookPageEntry(
      page: (map['page'] as num?)?.toInt() ?? 0,
      time: (map['time'] as Timestamp?)?.toDate(),
    );
  }
}

class BookDayProgress {
  final BookPageEntry? benEntry;
  final BookPageEntry? oEntry;

  BookDayProgress({this.benEntry, this.oEntry});

  factory BookDayProgress.fromMap(Map<String, dynamic>? map) {
    if (map == null) return BookDayProgress();
    return BookDayProgress(
      benEntry: map[ben] != null ? BookPageEntry.fromMap(map[ben]) : null,
      oEntry: map[o] != null ? BookPageEntry.fromMap(map[o]) : null,
    );
  }
}

class Book {
  final String title;
  final int totalPages;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final Map<String, BookDayProgress> progress;

  Book({
    required this.title,
    required this.totalPages,
    this.startedAt,
    this.finishedAt,
    required this.progress,
  });

  factory Book.fromFirestore(Map<String, dynamic> data) {
    final rawProgress = (data['progress'] as Map<String, dynamic>?) ?? {};
    final progress = <String, BookDayProgress>{};
    rawProgress.forEach((dateId, value) {
      progress[dateId] = BookDayProgress.fromMap(value as Map<String, dynamic>?);
    });

    return Book(
      title: data['title'] ?? '',
      totalPages: (data['totalPages'] as num?)?.toInt() ?? 0,
      startedAt: (data['startedAt'] as Timestamp?)?.toDate(),
      finishedAt: (data['finishedAt'] as Timestamp?)?.toDate(),
      progress: progress,
    );
  }
}