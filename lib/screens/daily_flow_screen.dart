import 'dart:async';
import 'package:zimbom/core/exports.dart';
import 'package:zimbom/core/sd_theme.dart';
import 'package:zimbom/widgets/paper_background.dart';
import 'package:zimbom/widgets/sd_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

class DailyFlowScreen extends StatefulWidget {
  const DailyFlowScreen({super.key});

  @override
  State<DailyFlowScreen> createState() => _DailyFlowScreenState();
}

class _DailyFlowScreenState extends State<DailyFlowScreen> {
  StreamSubscription? _shareSub;

  @override
  void initState() {
    super.initState();
    // paylaşım menüsünden gelen medya: resim -> fotoğraf, link/metin -> şarkı
    _shareSub = ReceiveSharingIntent.instance.getMediaStream().listen(
      _handleSharedMedia,
    );
    ReceiveSharingIntent.instance.getInitialMedia().then((value) {
      _handleSharedMedia(value);
      ReceiveSharingIntent.instance.reset();
    });
  }

  @override
  void dispose() {
    _shareSub?.cancel();
    super.dispose();
  }

  void _handleSharedMedia(List<SharedMediaFile> files) {
    if (files.isEmpty) return;
    final file = files.first;

    if (file.type == SharedMediaType.image) {
      _addPhoto(XFile(file.path));
    } else {
      final url = _extractUrl(file.path);
      if (url != null) _addSong(url);
    }
  }

  void _addPhoto(XFile file) {
    addNewDailyPhoto(file)
        .then((_) {
          _showSnack('Fotoğraf eklendi');
        })
        .catchError((e) {
          _showSnack('Fotoğraf eklenemedi: $e');
        });
  }

  void _addSong(String url) {
    addNewDailySong(url)
        .then((_) {
          _showSnack('Şarkı eklendi');
        })
        .catchError((e) {
          _showSnack('Şarkı eklenemedi: $e');
        });
  }

  void _showSnack(String message) {
    if (!mounted) return;
    showSdSnack(context, message);
  }

  String? _extractUrl(String text) {
    final match = RegExp(r'https?://\S+').firstMatch(text);
    return match?.group(0);
  }

  @override
  Widget build(BuildContext context) {
    return PaperScaffold(
      title: 'Günün Akışı',
      leading: const Icon(Icons.favorite_rounded, color: Sd.terra, size: 24),
      action: const _TodayStamp(),
      // manifesto scroll'un SON elemanı — web sitesi footer'ı gibi, en alta
      // kaydırınca gelir (sabit/pinned değil).
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          children: [
            const DailyPhoto(),
            const SizedBox(height: 24),
            // kartların sabit yüksekliği var (DailyMusic PageView içerir);
            // bu yüzden IntrinsicHeight değil, düz Row kullanılıyor.
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: DailyWord()),
                SizedBox(width: 16),
                Expanded(child: DailyMusic()),
              ],
            ),
            const SizedBox(height: 24),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: BookClub()),
                SizedBox(width: 16),
                Expanded(child: Date()),
              ],
            ),
            const SizedBox(height: 30),
            // spacer(),
            const ManifestoSection(),
          ],
        ),
      ),
    );
  }
}

// app-bar sağındaki bugünün tarihi damgası (Special Elite)
class _TodayStamp extends StatelessWidget {
  const _TodayStamp();

  static const _gun = ['PZT', 'SAL', 'ÇAR', 'PER', 'CUM', 'CMT', 'PAZ'];
  static const _ay = [
    'OCA',
    'ŞUB',
    'MAR',
    'NİS',
    'MAY',
    'HAZ',
    'TEM',
    'AĞU',
    'EYL',
    'EKİ',
    'KAS',
    'ARA',
  ];

  @override
  Widget build(BuildContext context) {
    final n = DateTime.now();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        '${_gun[n.weekday - 1]} · ${n.day} ${_ay[n.month - 1]}',
        textAlign: TextAlign.right,
        style: T.label.copyWith(
          fontSize: 10.5,
          color: Sd.ink3,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
