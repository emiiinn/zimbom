import 'package:zimbom/core/exports.dart';

// word ekleme fonksyonu
String createDateId(DateTime tarih) {
  return '${tarih.year}-${tarih.month.toString().padLeft(2, '0')}-${tarih.day.toString().padLeft(2, '0')}';
}

Future<void> addNewDailyWord(String word) async {
  final trimmedWord = word.trim();

  final dateId = createDateId(DateTime.now());

  try {
    await FirebaseFirestore.instance.collection('words').doc(dateId).set({
      user: {'word': trimmedWord, 'time': FieldValue.serverTimestamp()},
    }, SetOptions(merge: true));
  } on FirebaseException catch (e) {
    throw Exception('Söz kaydedilemedi: ${e.message}');
  } catch (e) {
    throw Exception('Beklenmeyen bir hata oluştu: $e');
  }
}
