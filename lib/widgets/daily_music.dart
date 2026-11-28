import 'dart:async';
import 'package:zimbom/core/exports.dart';
import 'package:zimbom/core/sd_theme.dart';
import 'package:zimbom/widgets/paper_bits.dart';
import 'package:zimbom/widgets/sd_dialog.dart';
import 'package:zimbom/widgets/sd_inputs.dart';
import 'package:url_launcher/url_launcher.dart';

class DailyMusic extends StatefulWidget {
  const DailyMusic({super.key});

  @override
  State<DailyMusic> createState() => _DailyMusicState();
}

class _DailyMusicState extends State<DailyMusic> {
  final _pageController = PageController();
  late final Stream<DailySongDoc> _todaySongStream;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _todaySongStream = streamTodaySong();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_pageController.hasClients) return;
      final current = _pageController.page?.round() ?? 0;
      _pageController.animateToPage(
        current == 0 ? 1 : 0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _openAddDialog() {
    showDialog(context: context, builder: (_) => const DailySongDialog());
  }

  Future<void> _openUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      tilt: 1.2,
      child: SizedBox(
        height: 140,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BUGÜNÜN ŞARKISI',
              style: T.label.copyWith(
                fontSize: 10.5,
                color: Sd.terra,
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<DailySongDoc>(
                stream: _todaySongStream,
                builder: (context, snapshot) {
                  final doc = snapshot.data;
                  return PageView(
                    controller: _pageController,
                    children: [
                      _SongPage(
                        label: o,
                        entry: doc?.oEntry,
                        onTap: () => _openUrl(doc?.oEntry?.url),
                      ),
                      _SongPage(
                        label: ben,
                        entry: doc?.benEntry,
                        onTap: _openAddDialog,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SongPage extends StatelessWidget {
  final String label;
  final DailySongEntry? entry;
  final VoidCallback onTap;

  const _SongPage({
    required this.label,
    required this.entry,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasSong = entry != null && entry!.url.isNotEmpty;
    final cover = entry?.cover;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // kime ait olduğu — şarkı olsun olmasın HER ZAMAN görünür, başlıktan ayrı satır
          Text(
            '${label.toUpperCase()} ÇALDI',
            style: T.label.copyWith(
              fontSize: 8.5,
              color: Sd.ink3,
              letterSpacing: 1,
            ),
          ),
          Expanded(
            child: !hasSong
                ? Center(
                    child: Text(
                      'henüz şarkı eklenmedi',
                      textAlign: TextAlign.center,
                      style: T.hint,
                    ),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _Cassette(cover: cover),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          entry!.title ?? '—',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: T.cardTitle.copyWith(
                            fontSize: 18,
                            height: 1.05,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// kaset motifi (kapak görseli varsa onu, yoksa çizili kaset)
class _Cassette extends StatelessWidget {
  final String? cover;
  const _Cassette({this.cover});

  @override
  Widget build(BuildContext context) {
    if (cover != null && cover!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.network(
          cover!,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _tape(),
        ),
      );
    }
    return _tape();
  }

  Widget _tape() => Container(
    width: 52,
    height: 52,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Sd.ink,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Container(
      height: 17,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Sd.line,
        borderRadius: BorderRadius.circular(2),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [_Reel(), SizedBox(width: 11), _Reel()],
      ),
    ),
  );
}

class _Reel extends StatelessWidget {
  const _Reel();
  @override
  Widget build(BuildContext context) => Container(
    width: 5,
    height: 5,
    decoration: const BoxDecoration(color: Sd.ink, shape: BoxShape.circle),
  );
}

class DailySongDialog extends StatefulWidget {
  const DailySongDialog({super.key});

  @override
  State<DailySongDialog> createState() => _DailySongDialogState();
}

class _DailySongDialogState extends State<DailySongDialog> {
  final _urlController = TextEditingController();
  bool sending = false;
  String? errorMessage;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _addSong() async {
    setState(() {
      sending = true;
      errorMessage = null;
    });
    try {
      await addNewDailySong(_urlController.text);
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
      title: 'Şarkı ekle',
      actions: [
        SdGhostButton(
          'vazgeç',
          onTap: sending ? null : () => Navigator.pop(context),
        ),
        SdPrimaryButton('ekle', onTap: sending ? null : _addSong),
      ],
      child: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SPOTİFY YA DA YOUTUBE LİNKİ',
              style: T.label.copyWith(
                fontSize: 9,
                color: Sd.ink3,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            SdField(controller: _urlController, hint: 'bir şarkı yapıştır…'),
            if (sending)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: CircularProgressIndicator(color: Sd.terra),
              ),
            if (errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  errorMessage!,
                  style: T.body.copyWith(color: Sd.err),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
