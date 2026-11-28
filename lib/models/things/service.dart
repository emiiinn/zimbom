import 'package:zimbom/core/exports.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

CollectionReference<Map<String, dynamic>> get _listsRef =>
    FirebaseFirestore.instance.collection('our_lists');

// ---- kapak fotoğrafı yardımcıları ----

String _photoContentType(String extension) {
  if (extension == 'png') return 'image/png';
  if (extension == 'heic' || extension == 'heif') return 'image/heic';
  return 'image/jpeg';
}

// kapak fotoğrafını sabit yola yükler (aynı liste için hep üstüne yazar),
// indirme URL'ini döndürür
Future<String> _uploadListPhoto(String listId, XFile file) async {
  final extension = file.name.contains('.')
      ? file.name.split('.').last.toLowerCase()
      : 'jpg';
  final ref = FirebaseStorage.instance.ref('list_photos/$listId');
  final bytes = await file.readAsBytes();
  await ref.putData(
    bytes,
    SettableMetadata(contentType: _photoContentType(extension)),
  );
  return await ref.getDownloadURL();
}

// ---- listeler ----

Stream<List<ThingsList>> streamLists() {
  return _listsRef.orderBy('createdAt', descending: true).snapshots().map(
        (snap) => snap.docs
            .map((doc) => ThingsList.fromFirestore(doc.id, doc.data()))
            .toList(),
      );
}

Future<void> addList(String title, {XFile? photo}) async {
  final trimmedTitle = title.trim();
  if (trimmedTitle.isEmpty) {
    throw ArgumentError('Liste adı boş olamaz.');
  }
  try {
    final listRef = _listsRef.doc(); // ID'yi baştan üret (fotoğraf yolu için)
    String? photoUrl;
    if (photo != null) {
      photoUrl = await _uploadListPhoto(listRef.id, photo);
    }
    await listRef.set({
      'title': trimmedTitle,
      'createdBy': ben,
      'createdAt': FieldValue.serverTimestamp(),
      'itemCount': 0,
      'doneCount': 0,
      'photoUrl': photoUrl,
    });
  } on FirebaseException catch (e) {
    throw Exception('Liste oluşturulamadı: ${e.message}');
  }
}

// listenin kapak fotoğrafını değiştirir, yeni URL'i döndürür
Future<String> changeListPhoto(String listId, XFile photo) async {
  try {
    final url = await _uploadListPhoto(listId, photo);
    await _listsRef.doc(listId).update({'photoUrl': url});
    return url;
  } on FirebaseException catch (e) {
    throw Exception('Fotoğraf güncellenemedi: ${e.message}');
  }
}

Future<void> deleteList(String listId) async {
  try {
    final listRef = _listsRef.doc(listId);
    final itemsSnap = await listRef.collection('items').get();
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in itemsSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(listRef);
    await batch.commit();

    // kapak fotoğrafını da temizle (yoksa görmezden gel)
    try {
      await FirebaseStorage.instance.ref('list_photos/$listId').delete();
    } on FirebaseException {
      // fotoğraf yoktu ya da zaten silinmiş; sorun değil
    }
  } on FirebaseException catch (e) {
    throw Exception('Liste silinemedi: ${e.message}');
  }
}

// ---- öğeler ----

Stream<List<ThingItem>> streamItems(String listId) {
  return _listsRef
      .doc(listId)
      .collection('items')
      .orderBy('createdAt')
      .snapshots()
      .map(
        (snap) => snap.docs
            .map((doc) => ThingItem.fromFirestore(doc.id, doc.data()))
            .toList(),
      );
}

Future<void> addItem(String listId, String content) async {
  final trimmedContent = content.trim();
  if (trimmedContent.isEmpty) {
    throw ArgumentError('İçerik boş olamaz.');
  }
  final listRef = _listsRef.doc(listId);
  final batch = FirebaseFirestore.instance.batch();
  batch.set(listRef.collection('items').doc(), {
    'content': trimmedContent,
    'addedBy': ben,
    'createdAt': FieldValue.serverTimestamp(),
    'isDone': false,
  });
  batch.update(listRef, {'itemCount': FieldValue.increment(1)});
  try {
    await batch.commit();
  } on FirebaseException catch (e) {
    throw Exception('Eklenemedi: ${e.message}');
  }
}

Future<void> markItemDone(String listId, String itemId) async {
  final listRef = _listsRef.doc(listId);
  final batch = FirebaseFirestore.instance.batch();
  batch.update(listRef.collection('items').doc(itemId), {'isDone': true});
  batch.update(listRef, {'doneCount': FieldValue.increment(1)});
  try {
    await batch.commit();
  } on FirebaseException catch (e) {
    throw Exception('İşaretlenemedi: ${e.message}');
  }
}

// gittiklerimiz -> gidecekler (geri al)
Future<void> unmarkItemDone(String listId, String itemId) async {
  final listRef = _listsRef.doc(listId);
  final batch = FirebaseFirestore.instance.batch();
  batch.update(listRef.collection('items').doc(itemId), {'isDone': false});
  batch.update(listRef, {'doneCount': FieldValue.increment(-1)});
  try {
    await batch.commit();
  } on FirebaseException catch (e) {
    throw Exception('Geri alınamadı: ${e.message}');
  }
}

Future<void> deleteItem(String listId, ThingItem item) async {
  final listRef = _listsRef.doc(listId);
  final batch = FirebaseFirestore.instance.batch();
  batch.delete(listRef.collection('items').doc(item.id));
  batch.update(listRef, {
    'itemCount': FieldValue.increment(-1),
    if (item.isDone) 'doneCount': FieldValue.increment(-1),
  });
  try {
    await batch.commit();
  } on FirebaseException catch (e) {
    throw Exception('Silinemedi: ${e.message}');
  }
}
