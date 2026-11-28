import 'package:zimbom/core/exports.dart';

// get all words  getAllDailyWords yazılmalı

Future<List<DailyWordDoc>> getAllDailyWords() async {
  final querySnapshot = await FirebaseFirestore.instance
      .collection('words')
      .limit(10)
      .get();

  return querySnapshot.docs
      .map((doc) => DailyWordDoc.fromFirestore(doc.id, doc.data()))
      .toList();
}

// get todays words

class DailyWordEntry {
  final String word;
  final DateTime? time;

  DailyWordEntry({required this.word, this.time});

  factory DailyWordEntry.fromMap(Map<String, dynamic>? map) {
    if (map == null) return DailyWordEntry(word: '');
    return DailyWordEntry(
      word: map['word'] ?? '',
      time: (map['time'] as Timestamp?)?.toDate(),
    );
  }
}

class DailyWordDoc {
  final String dateId;
  final DailyWordEntry? benEntry;
  final DailyWordEntry? oEntry;

  DailyWordDoc({required this.dateId, this.benEntry, this.oEntry});

  factory DailyWordDoc.fromFirestore(String dateId, Map<String, dynamic> data) {
    return DailyWordDoc(
      dateId: dateId,
      benEntry: data[ben] != null ? DailyWordEntry.fromMap(data[ben]) : null,
      oEntry: data[o] != null ? DailyWordEntry.fromMap(data[o]) : null,
    );
  }
}
/*
{
  "benEntry": { "word": "...", "time": <Timestamp> },
  "oEntry":   { "word": "...", "time": <Timestamp> }
} böyle bi yapı dönüyor
*/

// herhangi bir değişiklik olduğunda veriyi çeker
Stream<DailyWordDoc> streamTodayWord() {
  final dateId = createDateId(DateTime.now());
  return FirebaseFirestore.instance
      .collection('words')
      .doc(dateId)
      .snapshots()
      .map((snap) => DailyWordDoc.fromFirestore(dateId, snap.data() ?? {}));
}
