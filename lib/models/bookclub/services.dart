import 'package:zimbom/core/exports.dart';

String _bookDocId(String title) => title.trim();

Stream<Book?> streamActiveBook() {
  return FirebaseFirestore.instance
      .collection('book_meta')
      .doc('active')
      .snapshots()
      .asyncExpand((metaSnap) {
        final title = metaSnap.data()?['activeTitle'] as String?;
        if (title == null || title.isEmpty) {
          return Stream.value(null);
        }
        return FirebaseFirestore.instance
            .collection('bookclub')
            .doc(_bookDocId(title))
            .snapshots()
            .map(
              (snap) => snap.exists ? Book.fromFirestore(snap.data()!) : null,
            );
      });
}

Future<void> startNewBook(String title, int totalPages) async {
  final trimmedTitle = title.trim();
  if (trimmedTitle.isEmpty) {
    throw ArgumentError('Kitap adı boş olamaz.');
  }

  try {
    await FirebaseFirestore.instance
        .collection('bookclub')
        .doc(_bookDocId(trimmedTitle))
        .set({
          'title': trimmedTitle,
          'totalPages': totalPages,
          'startedAt': FieldValue.serverTimestamp(),
          'finishedAt': null,
        }, SetOptions(merge: true));

    await FirebaseFirestore.instance.collection('book_meta').doc('active').set({
      'activeTitle': trimmedTitle,
    });
  } on FirebaseException catch (e) {
    throw Exception('Kitap kaydedilemedi: ${e.message}');
  }
}

Future<void> updateMyProgress(String bookTitle, int page) async {
  final dateId = createDateId(DateTime.now());
  try {
    await FirebaseFirestore.instance
        .collection('bookclub')
        .doc(_bookDocId(bookTitle))
        .update({
          'progress.$dateId.$ben.page': page,
          'progress.$dateId.$ben.time': FieldValue.serverTimestamp(),
        });
  } on FirebaseException catch (e) {
    throw Exception('İlerleme kaydedilemedi: ${e.message}');
  }
}

Future<void> finishActiveBook(String bookTitle) async {
  try {
    await FirebaseFirestore.instance
        .collection('bookclub')
        .doc(_bookDocId(bookTitle))
        .update({'finishedAt': FieldValue.serverTimestamp()});
    await FirebaseFirestore.instance
        .collection('book_meta')
        .doc('active')
        .delete();
  } on FirebaseException catch (e) {
    throw Exception('İşlem başarısız: ${e.message}');
  }
}

Future<List<Book>> getAllBooks() async {
  final querySnapshot = await FirebaseFirestore.instance
      .collection('bookclub')
      .get();
  return querySnapshot.docs
      .map((doc) => Book.fromFirestore(doc.data()))
      .toList();
}
