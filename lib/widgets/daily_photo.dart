import 'dart:typed_data';
import 'dart:ui' show ImageFilter;
import 'package:zimbom/core/exports.dart';
import 'package:zimbom/core/sd_theme.dart';
import 'package:zimbom/widgets/paper_bits.dart';
import 'package:image_picker/image_picker.dart';

// fotoğraf tarafları herkeste sabit: solda emin, sağda esma
const String _solKullanici = "emin";
const String _sagKullanici = "esma";

// fotoğraf yokken zeminin (mavi/pembe) üstünde görünen esprili not
const String _noPhotoNote = 'fotoğraf eklemedim çünkü 160 ve ilgisizim';

// boş polaroid tuşları: emin mavi, esma gül (tasarım g-emin / g-esma)
final LinearGradient _eminGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color.lerp(Sd.blue, Colors.white, .40)!, Sd.blue],
);
final LinearGradient _esmaGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color.lerp(Sd.rose, Colors.white, .40)!, Sd.rose],
);

class DailyPhoto extends StatefulWidget {
  const DailyPhoto({super.key});

  @override
  State<DailyPhoto> createState() => _DailyPhotoState();
}

class _DailyPhotoState extends State<DailyPhoto> {
  late final Stream<DailyPhotoDoc> _todayPhotoStream;

  @override
  void initState() {
    super.initState();
    _todayPhotoStream = streamTodayPhoto();
  }

  DailyPhotoEntry? _entryFor(DailyPhotoDoc? doc, String name) {
    if (name == "emin") return doc?.eminEntry;
    if (name == "esma") return doc?.esmaEntry;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PaperCard(
          tilt: 0,
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Text(
                  'GÜNE FOTOĞRAF BIRAK',
                  style: T.label.copyWith(
                    fontSize: 10.5,
                    color: Sd.terra,
                    letterSpacing: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              StreamBuilder<DailyPhotoDoc>(
                stream: _todayPhotoStream,
                builder: (context, snapshot) {
                  final doc = snapshot.data;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _PhotoPanel(
                          label: _solKullanici,
                          entry: _entryFor(doc, _solKullanici),
                          gradient: _eminGradient,
                          isMine: _solKullanici == ben,
                          heroTag: 'daily-photo-$_solKullanici',
                          tilt: -3.5,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: _PhotoPanel(
                          label: _sagKullanici,
                          entry: _entryFor(doc, _sagKullanici),
                          gradient: _esmaGradient,
                          isMine: _sagKullanici == ben,
                          heroTag: 'daily-photo-$_sagKullanici',
                          tilt: 3,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        Positioned(
          top: -9,
          left: 0,
          right: 0,
          child: Center(child: const WashiTape(width: 92, height: 20, tilt: -3)),
        ),
      ],
    );
  }
}

// fotoğrafın üstünde kime ait olduğunu gösteren küçük etiket
class _NameBadge extends StatelessWidget {
  final String label;
  const _NameBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _PhotoPanel extends StatelessWidget {
  final String label;
  final DailyPhotoEntry? entry;
  final Gradient gradient;
  final bool isMine;
  final Object heroTag;
  final double tilt;

  const _PhotoPanel({
    required this.label,
    required this.entry,
    required this.gradient,
    required this.isMine,
    required this.heroTag,
    required this.tilt,
  });

  void _openViewer(BuildContext context) {
    final hasPhoto = entry != null && entry!.url.isNotEmpty;
    // karşı taraf + fotoğraf yoksa: bir şey yapma
    if (!isMine && !hasPhoto) return;

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.transparent,
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (_, _, _) => _PhotoViewerPage(
          label: label,
          heroTag: heroTag,
          initialUrl: hasPhoto ? entry!.url : null,
          editable: isMine,
        ),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = entry != null && entry!.url.isNotEmpty;

    final photo = hasPhoto
        ? Hero(
            tag: heroTag,
            child: Image.network(
              entry!.url,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, _, _) => DecoratedBox(
                decoration: BoxDecoration(gradient: gradient),
                child: const Center(
                  child: Icon(Icons.broken_image, color: Colors.white70),
                ),
              ),
            ),
          )
        : DecoratedBox(
            decoration: BoxDecoration(gradient: gradient),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Center(
                child: Text(
                  _noPhotoNote,
                  textAlign: TextAlign.center,
                  style: T.body.copyWith(
                    color: Sd.cream,
                    fontSize: 12.5,
                    height: 1.3,
                    shadows: const [
                      Shadow(color: Color(0x59000000), blurRadius: 4, offset: Offset(0, 1)),
                    ],
                  ),
                ),
              ),
            ),
          );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openViewer(context),
      child: Polaroid(photo: photo, caption: label, tilt: tilt),
    );
  }
}

// tam ekran görüntüleyici: karartılmış + blurlu arkaplan, Hero, pinch-zoom
class _PhotoViewerPage extends StatefulWidget {
  final String label;
  final Object heroTag;
  final String? initialUrl;
  final bool editable;

  const _PhotoViewerPage({
    required this.label,
    required this.heroTag,
    required this.initialUrl,
    required this.editable,
  });

  @override
  State<_PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<_PhotoViewerPage> {
  Uint8List? _localBytes; // yeni seçilen fotoğrafı anında göstermek için
  bool _sending = false;
  String? _error;

  Future<void> _pickAndUpload() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _localBytes = bytes;
        _sending = true;
        _error = null;
      });
      await addNewDailyPhoto(file);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasNetwork =
        widget.initialUrl != null && widget.initialUrl!.isNotEmpty;
    final hasImage = _localBytes != null || hasNetwork;

    Widget imageChild;
    if (_localBytes != null) {
      imageChild = Image.memory(_localBytes!, fit: BoxFit.contain);
    } else if (hasNetwork) {
      imageChild = Image.network(
        widget.initialUrl!,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.broken_image, color: Colors.white54, size: 64),
      );
    } else {
      // boş: kendi tarafım, henüz fotoğraf yok
      imageChild = Text(
        _noPhotoNote,
        textAlign: TextAlign.center,
        style: T.body.copyWith(color: Sd.cream, fontSize: 16),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // karartılmış + hafif blurlu arkaplan; dokununca kapanır
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(color: Colors.black54),
              ),
            ),
          ),

          // ortada büyük fotoğraf (Hero + pinch-zoom)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 80),
              child: hasImage
                  ? Hero(
                      tag: widget.heroTag,
                      child: InteractiveViewer(maxScale: 4, child: imageChild),
                    )
                  : imageChild,
            ),
          ),

          // üstte ortada isim etiketi
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _NameBadge(label: widget.label),
              ),
            ),
          ),

          // sağ üstte kapat
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: Colors.black38,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
          ),

          // yükleniyor
          if (_sending)
            const Center(child: CircularProgressIndicator(color: Colors.white)),

          // hata mesajı
          if (_error != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 90,
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: T.body.copyWith(color: Sd.err),
              ),
            ),

          // altta kendi tarafım için butonlar (Sevgi Defteri butonları)
          if (widget.editable)
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SdGhostButton(
                        hasImage ? '📷 başka fotoğraf' : '📷 fotoğraf ekle',
                        onTap: _sending ? null : _pickAndUpload,
                      ),
                      const SizedBox(width: 12),
                      SdPrimaryButton(
                        'tamam',
                        onTap: _sending ? null : () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
