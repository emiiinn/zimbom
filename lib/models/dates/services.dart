import 'package:zimbom/core/exports.dart';

// hatıra defteri (dates) koleksiyonu
CollectionReference<Map<String, dynamic>> get _datesRef =>
    FirebaseFirestore.instance.collection('dates');

// Tüm hatıraları tarihe göre (yeniden eskiye) SADECE BİR KERE çeker.
Future<List<Dates>> getAllDates() async {
  final snapshot = await _datesRef.orderBy('date', descending: false).get();
  return snapshot.docs
      .map((doc) => Dates.fromFirestore(doc.id, doc.data()))
      .toList();
}

// Yeni hatıra ekler: tarih + o tarihte olan şey (metin).
Future<void> addDate(String title, DateTime date) async {
  final trimmedTitle = title.trim();
  if (trimmedTitle.isEmpty) {
    throw Exception('Hatıra metni boş olamaz.');
  }
  try {
    await _datesRef.add({
      'title': trimmedTitle,
      'date': Timestamp.fromDate(date),
      'createdBy': ben,
      'createdAt': FieldValue.serverTimestamp(),
    });
  } on FirebaseException catch (e) {
    throw Exception('Hatıra kaydedilemedi: ${e.message}');
  }
}

// Bir hatırayı siler (listede uzun basınca çağrılır).
Future<void> deleteDate(String id) async {
  try {
    await _datesRef.doc(id).delete();
  } on FirebaseException catch (e) {
    throw Exception('Hatıra silinemedi: ${e.message}');
  }
}
