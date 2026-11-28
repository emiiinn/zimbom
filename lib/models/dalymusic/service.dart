import 'package:zimbom/core/exports.dart';
import 'package:http/http.dart' as http;

Future<Map<String, String?>> _sarkiMetadataCek(String url) async {
  final Uri oembedUri;
  if (url.contains('spotify.com')) {
    oembedUri = Uri.parse('https://open.spotify.com/oembed?url=$url');
  } else if (url.contains('youtube.com') || url.contains('youtu.be')) {
    oembedUri = Uri.parse(
      'https://www.youtube.com/oembed?url=$url&format=json',
    );
  } else {
    throw Exception(
      'Desteklenmeyen link. Spotify ya da YouTube linki giriniz.',
    );
  }

  final response = await http.get(oembedUri);
  if (response.statusCode != 200) {
    throw Exception('Şarkı bilgisi alınamadı.');
  }

  final data = jsonDecode(response.body);
  return {
    'title': data['title'],
    'artist': data['author_name'],
    'cover': data['thumbnail_url'],
  };
}

Future<void> addNewDailySong(String url) async {
  final trimmedUrl = url.trim();
  if (trimmedUrl.isEmpty) {
    throw ArgumentError('Link boş olamaz.');
  }

  final dateId = createDateId(DateTime.now());
  final metadata = await _sarkiMetadataCek(trimmedUrl);

  try {
    await FirebaseFirestore.instance.collection('songs').doc(dateId).set({
      ben: {
        'url': trimmedUrl,
        'title': metadata['title'],
        'artist': metadata['artist'],
        'cover': metadata['cover'],
        'time': FieldValue.serverTimestamp(),
      },
    }, SetOptions(merge: true));
  } on FirebaseException catch (e) {
    throw Exception('Şarkı kaydedilemedi: ${e.message}');
  }
}

Stream<DailySongDoc> streamTodaySong() {
  final dateId = createDateId(DateTime.now());
  return FirebaseFirestore.instance
      .collection('songs')
      .doc(dateId)
      .snapshots()
      .map((snap) => DailySongDoc.fromFirestore(dateId, snap.data() ?? {}));
}
