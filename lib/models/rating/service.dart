import 'package:zimbom/core/exports.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

CollectionReference<Map<String, dynamic>> get _topicsRef =>
    FirebaseFirestore.instance.collection('rate_topics');

// ---- fotoğraf yardımcıları ----

String _photoContentType(String ext) {
  if (ext == 'png') return 'image/png';
  if (ext == 'heic' || ext == 'heif') return 'image/heic';
  return 'image/jpeg';
}

// item fotoğrafını sabit yola yükler (aynı item için hep üstüne yazar), URL döndürür
Future<String> _uploadPlacePhoto(String placeId, XFile file) async {
  final ext = file.name.contains('.')
      ? file.name.split('.').last.toLowerCase()
      : 'jpg';
  final ref = FirebaseStorage.instance.ref('rate_item_photos/$placeId');
  final bytes = await file.readAsBytes();
  await ref.putData(
    bytes,
    SettableMetadata(contentType: _photoContentType(ext)),
  );
  return await ref.getDownloadURL();
}

// ---- kutular (topic) ----

Stream<List<RateTopic>> streamTopics() {
  return _topicsRef.orderBy('createdAt', descending: true).snapshots().map(
        (snap) => snap.docs
            .map((doc) => RateTopic.fromFirestore(doc.id, doc.data()))
            .toList(),
      );
}

Future<void> addTopic(String title) async {
  final trimmed = title.trim();
  if (trimmed.isEmpty) throw ArgumentError('Başlık boş olamaz.');
  try {
    await _topicsRef.add({
      'title': trimmed,
      'createdBy': ben,
      'createdAt': FieldValue.serverTimestamp(),
      'placeCount': 0,
    });
  } on FirebaseException catch (e) {
    throw Exception('Kutu oluşturulamadı: ${e.message}');
  }
}

Future<void> deleteTopic(String topicId) async {
  try {
    final topicRef = _topicsRef.doc(topicId);
    final placesSnap = await topicRef.collection('places').get();
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in placesSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(topicRef);
    await batch.commit();

    // içindeki item'ların fotoğraflarını da temizle (yetim kalmasın)
    for (final doc in placesSnap.docs) {
      final photoUrl = doc.data()['photoUrl'];
      if (photoUrl == null || (photoUrl as String).isEmpty) continue;
      try {
        await FirebaseStorage.instance
            .ref('rate_item_photos/${doc.id}')
            .delete();
      } on FirebaseException {
        // fotoğraf yoktu ya da zaten silinmiş; sorun değil
      }
    }
  } on FirebaseException catch (e) {
    throw Exception('Kutu silinemedi: ${e.message}');
  }
}

// ---- yerler (place) ----

Stream<List<RatePlace>> streamPlaces(String topicId) {
  return _topicsRef
      .doc(topicId)
      .collection('places')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snap) => snap.docs
            .map((doc) => RatePlace.fromFirestore(doc.id, doc.data()))
            .toList(),
      );
}

Future<void> addPlace(
  String topicId,
  String title,
  DateTime visitedAt, {
  XFile? photo,
}) async {
  final trimmed = title.trim();
  if (trimmed.isEmpty) throw ArgumentError('Item adı boş olamaz.');
  final topicRef = _topicsRef.doc(topicId);
  final placeRef = topicRef.collection('places').doc(); // id'yi baştan üret

  String? photoUrl;
  if (photo != null) {
    photoUrl = await _uploadPlacePhoto(placeRef.id, photo);
  }

  final batch = FirebaseFirestore.instance.batch();
  batch.set(placeRef, {
    'title': trimmed,
    'addedBy': ben,
    'createdAt': FieldValue.serverTimestamp(),
    'visitedAt': Timestamp.fromDate(visitedAt),
    'photoUrl': photoUrl, // null olabilir (opsiyonel)
  });
  batch.update(topicRef, {'placeCount': FieldValue.increment(1)});
  try {
    await batch.commit();
  } on FirebaseException catch (e) {
    throw Exception('Item eklenemedi: ${e.message}');
  }
}

// sonradan / fotoğrafsız item'a fotoğraf ekler-değiştirir, yeni URL döndürür
Future<String> setPlacePhoto(
  String topicId,
  String placeId,
  XFile photo,
) async {
  try {
    final url = await _uploadPlacePhoto(placeId, photo);
    await _topicsRef.doc(topicId).collection('places').doc(placeId).update({
      'photoUrl': url,
    });
    return url;
  } on FirebaseException catch (e) {
    throw Exception('Fotoğraf yüklenemedi: ${e.message}');
  }
}

Future<void> deletePlace(String topicId, String placeId) async {
  final topicRef = _topicsRef.doc(topicId);
  final batch = FirebaseFirestore.instance.batch();
  batch.delete(topicRef.collection('places').doc(placeId));
  batch.update(topicRef, {'placeCount': FieldValue.increment(-1)});
  try {
    await batch.commit();
    // fotoğrafı da temizle (yoksa görmezden gel)
    try {
      await FirebaseStorage.instance.ref('rate_item_photos/$placeId').delete();
    } on FirebaseException {
      // fotoğraf yoktu; sorun değil
    }
  } on FirebaseException catch (e) {
    throw Exception('Item silinemedi: ${e.message}');
  }
}

// kendi puanımı/yorumumu yazar (ben = esma ya da emin, consts'tan)
Future<void> setMyRating(
  String topicId,
  String placeId, {
  int? star,
  String? review,
}) async {
  try {
    await _topicsRef.doc(topicId).collection('places').doc(placeId).update({
      '$ben.star': star,
      '$ben.review': review,
    });
  } on FirebaseException catch (e) {
    throw Exception('Puan kaydedilemedi: ${e.message}');
  }
}
