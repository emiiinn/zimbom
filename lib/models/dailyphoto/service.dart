import 'package:zimbom/core/exports.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

String _phototype(String extension) {
  if (extension == 'png') return 'image/png';
  if (extension == 'heic' || extension == 'heif') return 'image/heic';
  return 'image/jpeg';
}

Future<void> addNewDailyPhoto(XFile file) async {
  final dateId = createDateId(DateTime.now());
  final extension = file.name.contains('.')
      ? file.name.split('.').last.toLowerCase()
      : 'jpg';

  // aynı gün için hep aynı yola yazılır, üstüne kaydeder; storage'da çöp dosya birikmez
  final storageRef = FirebaseStorage.instance.ref('photos/$dateId/$ben.$extension');

  try {
    final bytes = await file.readAsBytes();
    await storageRef.putData(bytes, SettableMetadata(contentType: _phototype(extension)));
    final url = await storageRef.getDownloadURL();

    await FirebaseFirestore.instance.collection('photos').doc(dateId).set({
      ben: {'url': url, 'time': FieldValue.serverTimestamp()},
    }, SetOptions(merge: true));
  } on FirebaseException catch (e) {
    throw Exception('Fotoğraf kaydedilemedi: ${e.message}');
  } catch (e) {
    throw Exception('Beklenmeyen bir hata oluştu: $e');
  }
}

Stream<DailyPhotoDoc> streamTodayPhoto() {
  final dateId = createDateId(DateTime.now());
  return FirebaseFirestore.instance
      .collection('photos')
      .doc(dateId)
      .snapshots()
      .map((snap) => DailyPhotoDoc.fromFirestore(dateId, snap.data() ?? {}));
}