import 'dart:io';
import 'dart:math' as math;
import 'package:zimbom/core/exports.dart';
import 'package:zimbom/core/sd_theme.dart';
import 'package:zimbom/widgets/paper_background.dart';
import 'package:zimbom/widgets/paper_bits.dart';
import 'package:zimbom/widgets/sd_dialog.dart';
import 'package:zimbom/widgets/sd_inputs.dart';
import 'package:image_picker/image_picker.dart';

// fotoğrafsız item'larda gösterilen + dokununca ekleyen emoji
const String _noPhotoEmoji = '📷';

// tarih damgası için Türkçe ay adları (i/İ doğru olsun diye ayrı diziler)
const List<String> _aylarBuyuk = [
  'OCAK',
  'ŞUBAT',
  'MART',
  'NİSAN',
  'MAYIS',
  'HAZİRAN',
  'TEMMUZ',
  'AĞUSTOS',
  'EYLÜL',
  'EKİM',
  'KASIM',
  'ARALIK',
];
const List<String> _aylar = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

// item kartındaki gidilme tarihi damgası (Special Elite): "12 TEMMUZ 2025"
String _dateUpper(DateTime t) =>
    '${t.day} ${_aylarBuyuk[t.month - 1]} ${t.year}';
// diyalogdaki okunur tarih: "12 Temmuz 2025"
String _dateNice(DateTime t) => '${t.day} ${_aylar[t.month - 1]} ${t.year}';

// "N KAYIT" / "12 TEMMUZ 2025" damga stili (.count)
TextStyle get _stampCount =>
    T.label.copyWith(fontSize: 10, color: Sd.ink3, letterSpacing: .5);

// =====================================================================
//  1) RATE ANA SAYFA — kutular (topic) grid
// =====================================================================
class RateScreen extends StatefulWidget {
  const RateScreen({super.key});

  @override
  State<RateScreen> createState() => _RateScreenState();
}

class _RateScreenState extends State<RateScreen> {
  late final Stream<List<RateTopic>> _topicsStream;

  @override
  void initState() {
    super.initState();
    _topicsStream = streamTopics();
  }

  void _snack(String message) {
    if (!mounted) return;
    showSdSnack(context, message);
  }

  Future<void> _openNewTopicDialog() async {
    await showDialog(context: context, builder: (_) => const NewTopicDialog());
  }

  Future<void> _deleteTopic(RateTopic topic) async {
    final ok = await _confirmDialog(
      context,
      title: 'Kutu silinsin mi?',
      message: '"${topic.title}" ve içindeki her şey silinecek.',
    );
    if (!ok) return;
    try {
      await deleteTopic(topic.id);
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _openTopic(RateTopic topic) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RateTopicScreen(topic: topic)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PaperScaffold(
      title: 'puanlarımız',
      leading: const Icon(Icons.star_rounded, color: Sd.terra, size: 24),
      action: _AddButton(onTap: _openNewTopicDialog),
      body: StreamBuilder<List<RateTopic>>(
        stream: _topicsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Sd.terra),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Yüklenemedi: ${snapshot.error}', style: T.hint),
            );
          }
          final topics = snapshot.data ?? [];
          if (topics.isEmpty) {
            return const SdEmptyState(
              title: 'henüz rating yok',
              subtitle: 'ilk kutumuzu birlikte açalım 🤍',
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.65,
            ),
            itemCount: topics.length,
            itemBuilder: (context, i) {
              final topic = topics[i];
              return _TopicCard(
                topic: topic,
                tilt: i.isEven ? -0.8 : 0.8,
                accent: _accents[i % _accents.length],
                onTap: () => _openTopic(topic),
                onLongPress: () => _deleteTopic(topic),
              );
            },
          );
        },
      ),
    );
  }
}

// kutu kartlarının sol kenarındaki renk şeritleri (sırayla döner)
const List<Color> _accents = [Sd.terra, Sd.rose, Sd.blue, Sd.green];

// kutu kartı: sol kenarda renk şeridi + başlık + kayıt sayısı (puan gösterilmez)
class _TopicCard extends StatelessWidget {
  final RateTopic topic;
  final double tilt;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _TopicCard({
    required this.topic,
    required this.tilt,
    required this.accent,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tilt * math.pi / 180,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
              decoration: BoxDecoration(
                color: Sd.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Sd.edge),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x384A3F35),
                    blurRadius: 12,
                    spreadRadius: -4,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topic.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: T.cardTitle.copyWith(fontSize: 17, height: 1.05),
                  ),
                  const SizedBox(height: 5),
                  Text('${topic.placeCount} KAYIT', style: _stampCount),
                ],
              ),
            ),
            // sol kenara yapışık renk şeridi (kutu ayracı)
            Positioned(
              left: -3,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 13,
                  height: 36,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
//  2) KUTU DETAY — item (place) listesi
// =====================================================================
class RateTopicScreen extends StatefulWidget {
  final RateTopic topic;
  const RateTopicScreen({super.key, required this.topic});

  @override
  State<RateTopicScreen> createState() => _RateTopicScreenState();
}

class _RateTopicScreenState extends State<RateTopicScreen> {
  late final Stream<List<RatePlace>> _placesStream;

  @override
  void initState() {
    super.initState();
    _placesStream = streamPlaces(widget.topic.id);
  }

  void _snack(String message) {
    if (!mounted) return;
    showSdSnack(context, message);
  }

  Future<void> _openNewPlaceDialog() async {
    await showDialog(
      context: context,
      builder: (_) => NewPlaceDialog(topicId: widget.topic.id),
    );
  }

  Future<void> _openPlace(RatePlace place) async {
    await showDialog(
      context: context,
      builder: (_) => RatePlaceDialog(topicId: widget.topic.id, place: place),
    );
  }

  Future<void> _deletePlace(RatePlace place) async {
    final ok = await _confirmDialog(
      context,
      title: 'Silinsin mi?',
      message: '"${place.title}" ve puanları silinecek.',
    );
    if (!ok) return;
    try {
      await deletePlace(widget.topic.id, place.id);
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Sd.paper,
      floatingActionButton: _SdFab(
        label: 'item ekle',
        onTap: _openNewPlaceDialog,
      ),
      body: PaperBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // detay app bar: geri + Caveat başlık
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 8, 14, 8),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      behavior: HitTestBehavior.opaque,
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: Sd.ink,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        widget.topic.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.screenTitle.copyWith(fontSize: 26),
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SdDashedDivider(
                  color: Sd.line2,
                  dash: 5,
                  gap: 4,
                  thickness: 1.4,
                ),
              ),
              Expanded(
                child: StreamBuilder<List<RatePlace>>(
                  stream: _placesStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Sd.terra),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Yüklenemedi: ${snapshot.error}',
                          style: T.hint,
                        ),
                      );
                    }
                    final places = snapshot.data ?? [];
                    if (places.isEmpty) {
                      return const SdEmptyState(
                        title: 'henüz bir şey eklemedik',
                        subtitle: 'ilk item\'ı ekleyelim',
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                      itemCount: places.length,
                      itemBuilder: (context, i) =>
                          _placeCard(places[i], i.isEven ? -0.7 : 0.7),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeCard(RatePlace place, double tilt) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: () => _openPlace(place),
        onLongPress: () => _deletePlace(place),
        child: PaperCard(
          tilt: tilt,
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _placeThumb(place), // sol: foto ya da emoji
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            place.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: T.cardTitle.copyWith(fontSize: 17),
                          ),
                        ),
                        // ORTALAMA yalnızca item'da, washi etikette
                        if (place.averageStar != null) ...[
                          const SizedBox(width: 6),
                          _avgBadge(place.averageStar!),
                        ],
                      ],
                    ),
                    if (place.visitedAt != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          _dateUpper(place.visitedAt!),
                          style: _stampCount,
                        ),
                      ),
                    const SizedBox(height: 9),
                    const SdDashedDivider(color: Sd.line, dash: 4, gap: 4),
                    const SizedBox(height: 8),
                    _personLine('esma', place.esmaEntry),
                    const SizedBox(height: 5),
                    _personLine('emin', place.eminEntry),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // sol thumbnail: 58×58 kare foto; yoksa 📷 (dokunuş kartı açar)
  Widget _placeThumb(RatePlace place) {
    const double s = 58;
    final hasPhoto = place.photoUrl != null && place.photoUrl!.isNotEmpty;
    return Container(
      width: s,
      height: s,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Sd.paper2,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: Sd.edge),
      ),
      child: hasPhoto
          ? Image.network(
              place.photoUrl!,
              fit: BoxFit.cover,
              loadingBuilder: (c, w, p) => p == null
                  ? w
                  : const Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Sd.terra,
                        ),
                      ),
                    ),
              errorBuilder: (_, _, _) => const Center(
                child: Text(_noPhotoEmoji, style: TextStyle(fontSize: 22)),
              ),
            )
          : const Center(
              child: Text(_noPhotoEmoji, style: TextStyle(fontSize: 24)),
            ),
    );
  }

  // washi ortalama etiketi (.avg) — sarı bant, terra-deep yazı, hafif dönük
  Widget _avgBadge(double avg) {
    return Transform.rotate(
      angle: -2 * math.pi / 180,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Sd.tape,
          border: Border.all(color: const Color(0x61966E28)),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: Sd.terra, size: 12),
            const SizedBox(width: 3),
            Text(
              avg.toStringAsFixed(1),
              style: T.body.copyWith(fontSize: 12.5, color: Sd.terraDeep),
            ),
          ],
        ),
      ),
    );
  }

  // item kartındaki kişi satırı (.pline): kim · ★N · el yazısı yorum
  Widget _personLine(String name, RateEntry? entry) {
    final star = entry?.star;
    final review = entry?.review;
    final hasReview = review != null && review.isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 40,
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              name.toUpperCase(),
              style: T.label.copyWith(
                fontSize: 9,
                color: Sd.ink3,
                letterSpacing: .5,
              ),
            ),
          ),
        ),
        if (star != null)
          _scoreCompact(star)
        else
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Text(
              '— henüz puan vermedi 🥺',
              style: T.body.copyWith(fontSize: 13.5, color: Sd.ink3),
            ),
          ),
        if (hasReview) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              review,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.note.copyWith(fontSize: 15, color: Sd.ink2),
            ),
          ),
        ],
      ],
    );
  }
}

// =====================================================================
//  3) DIALOGLAR
// =====================================================================
class NewTopicDialog extends StatefulWidget {
  const NewTopicDialog({super.key});

  @override
  State<NewTopicDialog> createState() => _NewTopicDialogState();
}

class _NewTopicDialogState extends State<NewTopicDialog> {
  final _controller = TextEditingController();
  bool sending = false;
  String? errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      sending = true;
      errorMessage = null;
    });
    try {
      await addTopic(_controller.text);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e
              .toString()
              .replaceFirst('Exception: ', '')
              .replaceFirst('Invalid argument(s): ', '');
        });
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SdDialog(
      title: 'Yeni kutu',
      actions: [
        SdGhostButton(
          'vazgeç',
          onTap: sending ? null : () => Navigator.pop(context),
        ),
        sending
            ? const _BusyButton()
            : SdPrimaryButton('oluştur', onTap: _save),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('NE PUANLAYACAĞIZ?', style: T.label),
          const SizedBox(height: 5),
          _DialogField(
            controller: _controller,
            hint: 'tiramisu',
            autofocus: true,
            onSubmitted: () => sending ? null : _save(),
          ),
          if (errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(errorMessage!, style: T.body.copyWith(color: Sd.err)),
            ),
        ],
      ),
    );
  }
}

class NewPlaceDialog extends StatefulWidget {
  final String topicId;
  const NewPlaceDialog({super.key, required this.topicId});

  @override
  State<NewPlaceDialog> createState() => _NewPlaceDialogState();
}

class _NewPlaceDialogState extends State<NewPlaceDialog> {
  final _controller = TextEditingController();
  DateTime? _visitedAt;
  XFile? _photo;
  bool sending = false;
  String? errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // galeriden foto seç (opsiyonel) — hata olursa çökmeden mesaj göster
  Future<void> _pickPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) setState(() => _photo = picked);
    } catch (e) {
      if (mounted) setState(() => errorMessage = 'Fotoğraf seçilemedi: $e');
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitedAt ?? now,
      firstDate: DateTime(2000),
      lastDate: now,
      helpText: 'gidilme tarihi',
    );
    if (picked != null) setState(() => _visitedAt = picked);
  }

  Future<void> _save() async {
    if (_visitedAt == null) {
      setState(() => errorMessage = 'Gidilme tarihini seç.');
      return;
    }
    setState(() {
      sending = true;
      errorMessage = null;
    });
    try {
      await addPlace(
        widget.topicId,
        _controller.text,
        _visitedAt!,
        photo: _photo,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e
              .toString()
              .replaceFirst('Exception: ', '')
              .replaceFirst('Invalid argument(s): ', '');
        });
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SdDialog(
      title: 'Yeni item',
      actions: [
        SdGhostButton(
          'vazgeç',
          onTap: sending ? null : () => Navigator.pop(context),
        ),
        sending ? const _BusyButton() : SdPrimaryButton('ekle', onTap: _save),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('İTEMİN ADI', style: T.label),
          const SizedBox(height: 5),
          _DialogField(
            controller: _controller,
            hint: 'Moc Kafe',
            autofocus: true,
          ),
          const SizedBox(height: 12),
          // gidilme tarihi (kağıt alan görünümlü)
          _PaperPickRow(
            emoji: '📅',
            label: _visitedAt == null
                ? 'gidilme tarihi seç'
                : _dateNice(_visitedAt!),
            placeholder: _visitedAt == null,
            onTap: sending ? null : _pickDate,
          ),
          const SizedBox(height: 10),
          // opsiyonel fotoğraf
          if (_photo == null)
            _PaperPickRow(
              emoji: '📷',
              label: 'fotoğraf ekle (opsiyonel)',
              placeholder: true,
              onTap: sending ? null : _pickPhoto,
            )
          else
            Stack(
              alignment: Alignment.topRight,
              children: [
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Sd.edge),
                    image: DecorationImage(
                      image: FileImage(File(_photo!.path)),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.black45,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      iconSize: 16,
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: sending
                          ? null
                          : () => setState(() => _photo = null),
                    ),
                  ),
                ),
              ],
            ),
          if (errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(errorMessage!, style: T.body.copyWith(color: Sd.err)),
            ),
        ],
      ),
    );
  }
}

// bir item'ın büyük dialogu: iki puan gösterilir + kendi puanını gir
class RatePlaceDialog extends StatefulWidget {
  final String topicId;
  final RatePlace place;
  const RatePlaceDialog({
    super.key,
    required this.topicId,
    required this.place,
  });

  @override
  State<RatePlaceDialog> createState() => _RatePlaceDialogState();
}

class _RatePlaceDialogState extends State<RatePlaceDialog> {
  late int _myStar; // 0 = seçilmemiş
  late final TextEditingController _reviewCtrl;
  String? _photoUrl;
  bool _photoBusy = false;
  bool sending = false;
  String? errorMessage;

  RateEntry? get _myEntry =>
      ben == 'esma' ? widget.place.esmaEntry : widget.place.eminEntry;

  @override
  void initState() {
    super.initState();
    _myStar = _myEntry?.star ?? 0;
    _reviewCtrl = TextEditingController(text: _myEntry?.review ?? '');
    _photoUrl = widget.place.photoUrl;
  }

  // foto ekle/değiştir
  Future<void> _pickAndSetPhoto() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return;
      setState(() => _photoBusy = true);
      final url = await setPlacePhoto(widget.topicId, widget.place.id, file);
      if (mounted) {
        setState(() {
          _photoUrl = url;
          _photoBusy = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _photoBusy = false;
          errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      sending = true;
      errorMessage = null;
    });
    try {
      final review = _reviewCtrl.text.trim();
      await setMyRating(
        widget.topicId,
        widget.place.id,
        star: _myStar == 0 ? null : _myStar,
        review: review.isEmpty ? null : review,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(
          () => errorMessage = e.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SdDialog(
      title: widget.place.title,
      actions: [
        SdGhostButton(
          'vazgeç',
          onTap: sending ? null : () => Navigator.pop(context),
        ),
        sending ? const _BusyButton() : SdPrimaryButton('kaydet', onTap: _save),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _dialogPhoto(),
          const SizedBox(height: 12),
          _personSection('esma', widget.place.esmaEntry),
          const SizedBox(height: 10),
          const SdDashedDivider(color: Sd.line),
          const SizedBox(height: 10),
          _personSection('emin', widget.place.eminEntry),
          const SizedBox(height: 12),
          const SdDashedDivider(color: Sd.line),
          const SizedBox(height: 10),
          Text(
            'SENİN PUANIN',
            style: T.label.copyWith(
              color: Sd.terra,
              fontSize: 9.5,
              letterSpacing: .5,
            ),
          ),
          const SizedBox(height: 8),
          StarSelector(
            value: _myStar,
            onChanged: (v) => setState(() => _myStar = v),
          ),
          const SizedBox(height: 10),
          _DialogField(
            controller: _reviewCtrl,
            hint: 'yorumun…',
            minLines: 2,
            maxLines: 4,
          ),
          if (errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(errorMessage!, style: T.body.copyWith(color: Sd.err)),
            ),
        ],
      ),
    );
  }

  // diyalogdaki kişi bölümü: kim · ★N/10 · "el yazısı yorum"
  Widget _personSection(String name, RateEntry? entry) {
    final empty = entry == null || entry.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name.toUpperCase(),
          style: T.label.copyWith(fontSize: 9.5, letterSpacing: .5),
        ),
        const SizedBox(height: 4),
        if (empty)
          Text(
            'henüz puan vermedi 🥺',
            style: T.body.copyWith(color: Sd.ink3, fontSize: 14),
          )
        else ...[
          if (entry.star != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: Sd.terra, size: 15),
                const SizedBox(width: 3),
                Text(
                  '${entry.star}/10',
                  style: T.body.copyWith(fontSize: 14, color: Sd.terra),
                ),
              ],
            ),
          if (entry.review != null && entry.review!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '"${entry.review}"',
                style: T.note.copyWith(fontSize: 16, color: Sd.ink2),
              ),
            ),
        ],
      ],
    );
  }

  // üstte foto: yoksa 📷+"fotoğraf ekle", varsa foto+kamera rozeti (dokun→değiştir)
  Widget _dialogPhoto() {
    final hasPhoto = _photoUrl != null && _photoUrl!.isNotEmpty;
    return GestureDetector(
      onTap: _photoBusy ? null : _pickAndSetPhoto,
      child: Container(
        height: 150,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Sd.paper2,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Sd.edge),
        ),
        child: _photoBusy
            ? const Center(child: CircularProgressIndicator(color: Sd.terra))
            : hasPhoto
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    _photoUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Center(
                      child: Text(
                        _noPhotoEmoji,
                        style: TextStyle(fontSize: 40),
                      ),
                    ),
                  ),
                  const Positioned(
                    right: 6,
                    bottom: 6,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.black45,
                      child: Icon(
                        Icons.photo_camera,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              )
            : Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(_noPhotoEmoji, style: TextStyle(fontSize: 42)),
                    const SizedBox(height: 4),
                    Text(
                      'fotoğraf ekle',
                      style: T.body.copyWith(color: Sd.ink2),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

// =====================================================================
//  4) ORTAK GÖRÜNÜM PARÇALARI
// =====================================================================
// terracotta app-bar ekle butonu (.add) — 34×34, ofset gölge
class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Sd.terra,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: Sd.terraDeep, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x598A3325),
              offset: Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Sd.cream, size: 20),
      ),
    );
  }
}

// eğik terracotta FAB (.fab) — "＋ item ekle"
class _SdFab extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _SdFab({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -1.5 * math.pi / 180,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Sd.terra,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Sd.terraDeep, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x668A3325),
                offset: Offset(3, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_rounded, color: Sd.cream, size: 18),
              const SizedBox(width: 6),
              Text(label, style: T.body.copyWith(color: Sd.cream)),
            ],
          ),
        ),
      ),
    );
  }
}

// diyalog metin alanı (.field) — autofocus + enter-ile-kaydet destekli
class _DialogField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool autofocus;
  final VoidCallback? onSubmitted;
  final int minLines;
  final int maxLines;
  const _DialogField({
    required this.controller,
    required this.hint,
    this.autofocus = false,
    this.onSubmitted,
    this.minLines = 1,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Sd.card,
        border: Border.all(color: Sd.line2, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        minLines: minLines,
        maxLines: maxLines,
        cursorColor: Sd.terra,
        style: T.body.copyWith(fontSize: 16),
        keyboardType: maxLines > 1
            ? TextInputType.multiline
            : TextInputType.text,
        onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: T.body.copyWith(fontSize: 16, color: Sd.ink3),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
        ),
      ),
    );
  }
}

// kağıt alan görünümlü seçim satırı (tarih / foto) — emoji + etiket
class _PaperPickRow extends StatelessWidget {
  final String emoji;
  final String label;
  final bool placeholder;
  final VoidCallback? onTap;
  const _PaperPickRow({
    required this.emoji,
    required this.label,
    required this.placeholder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Sd.card,
          border: Border.all(color: Sd.line2, width: 1.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 17)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: T.body.copyWith(
                  fontSize: 15,
                  color: placeholder ? Sd.ink3 : Sd.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// kaydet/oluştur butonunun "gönderiliyor" hâli
class _BusyButton extends StatelessWidget {
  const _BusyButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      decoration: BoxDecoration(
        color: Sd.terra,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: Sd.terraDeep, width: 1.5),
      ),
      child: const SizedBox(
        height: 16,
        width: 16,
        child: CircularProgressIndicator(strokeWidth: 2, color: Sd.cream),
      ),
    );
  }
}

// item kartındaki kompakt puan: ★N (terracotta)
Widget _scoreCompact(int star) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.star_rounded, color: Sd.terra, size: 13),
      const SizedBox(width: 2),
      Text('$star', style: T.body.copyWith(fontSize: 13.5, color: Sd.terra)),
    ],
  );
}

// silme onayı — SdDialog + "Sil" = err kırmızı metin buton
Future<bool> _confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Sil',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => SdDialog(
      title: title,
      actions: [
        SdGhostButton('vazgeç', onTap: () => Navigator.pop(context, false)),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: Sd.err),
          child: Text(confirmLabel, style: T.body.copyWith(color: Sd.err)),
        ),
      ],
      child: Text(
        message,
        style: T.body.copyWith(color: Sd.ink2, fontSize: 15),
      ),
    ),
  );
  return result ?? false;
}
