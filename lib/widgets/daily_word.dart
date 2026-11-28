import 'package:zimbom/core/exports.dart';
import 'package:zimbom/core/sd_theme.dart';
import 'package:zimbom/widgets/paper_bits.dart';
import 'package:zimbom/widgets/sd_dialog.dart';
import 'package:zimbom/widgets/sd_inputs.dart';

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

const List<String> _gunler = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

class DailyWord extends StatelessWidget {
  const DailyWord({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DailyWordDoc>(
      stream: streamTodayWord(),
      builder: (context, snapshot) {
        final doc = snapshot.data;
        final benWord = doc?.benEntry?.word;
        final oWord = doc?.oEntry?.word;
        final empty =
            (benWord == null || benWord.isEmpty) &&
            (oWord == null || oWord.isEmpty);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showDialog(
            context: context,
            builder: (_) => const DailyWordDialog(),
          ),
          child: PaperCard(
            tilt: -1.2,
            child: SizedBox(
              height: 140,
              child: Stack(
                children: [
                  // defter çizgileri (arka plan)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: SdRuledLinesPainter(firstLine: 44, gap: 26),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GÜNE BİR SÖZ',
                        style: T.label.copyWith(
                          fontSize: 10.5,
                          color: Sd.terra,
                          letterSpacing: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: empty
                            ? Center(
                                child: Text(
                                  'eklemek için dokun',
                                  style: T.hint,
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  _cardWordLine(o, oWord),
                                  _cardWordLine(ben, benWord),
                                ],
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // kartta: isim (terracotta) + söz (mürekkep); satır yüksekliği defter
  // çizgisiyle aynı (26) olsun diye strut ile sabitlenir → yazı çizgide durur.
  Widget _cardWordLine(String name, String? word) {
    final hasWord = word != null && word.isNotEmpty;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$name ',
            style: T.note.copyWith(
              color: Sd.terra,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: hasWord ? word : '—', style: T.note),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      strutStyle: const StrutStyle(
        fontSize: 17,
        height: 1.53,
        forceStrutHeight: true,
      ),
    );
  }
}

class DailyWordDialog extends StatefulWidget {
  const DailyWordDialog({super.key});

  @override
  State<DailyWordDialog> createState() => _DailyWordDialogState();
}

class _DailyWordDialogState extends State<DailyWordDialog> {
  final _textController = TextEditingController();

  bool sending = false;
  int currentPageIndex = 0;
  String? errorMessage;
  // bugünkü sözü alana bir kez yaz (kullanıcı yazarken tekrar ezmesin diye)
  bool _prefilled = false;

  late final Future<List<DailyWordDoc>> _historyWords;

  @override
  void initState() {
    super.initState();
    _historyWords = getAllDailyWords(); // sadece bir kere çekilir
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _addWord() async {
    setState(() {
      sending = true;
      errorMessage = null;
    });
    try {
      await addNewDailyWord(_textController.text);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  void _showHistory() => setState(() => currentPageIndex = 1);
  void _showToday() => setState(() => currentPageIndex = 0);

  @override
  Widget build(BuildContext context) {
    final isHistory = currentPageIndex == 1;
    return SdDialog(
      title: isHistory ? 'Geçmiş Sözler' : 'Bugünün Sözü',
      titleLeading: isHistory
          ? GestureDetector(
              onTap: _showToday,
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Sd.ink2,
                size: 22,
              ),
            )
          : null,
      titleTrailing: isHistory
          ? null
          : GestureDetector(
              onTap: _showHistory,
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.history_rounded, color: Sd.terra, size: 16),
                  const SizedBox(width: 3),
                  Text(
                    'geçmiş',
                    style: T.label.copyWith(
                      fontSize: 10.5,
                      color: Sd.terra,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
      actions: [SdGhostButton('kapat', onTap: () => Navigator.pop(context))],
      child: SizedBox(
        width: double.maxFinite,
        height: 360, // sabit boyut, görünüm değişince zıplama olmasın
        child: IndexedStack(
          index: currentPageIndex,
          children: [_todayPage(), _historyPage()],
        ),
      ),
    );
  }

  String _formatTarih(DateTime t) =>
      '${t.day} ${_aylar[t.month - 1]} ${t.year}, ${_gunler[t.weekday - 1]}';

  // diyalogda: İSİM (daktilo etiket) + söz (el yazısı)
  Widget _wordLine(String name, String? word) {
    final hasWord = word != null && word.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name.toUpperCase(),
            style: T.label.copyWith(
              fontSize: 9,
              color: Sd.ink3,
              letterSpacing: 1,
            ),
          ),
          Text(hasWord ? word : 'henüz söz bırakmadı', style: T.note),
        ],
      ),
    );
  }

  Widget _todayPage() {
    return SingleChildScrollView(
      child: StreamBuilder<DailyWordDoc>(
        stream: streamTodayWord(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              height: 80,
              child: Center(child: CircularProgressIndicator(color: Sd.terra)),
            );
          }
          final doc = snapshot.data;
          final benWord = doc?.benEntry?.word;
          final oWord = doc?.oEntry?.word;
          // rating'deki yorum alanı gibi: kullanıcı bugün daha önce söz
          // yazdıysa alan onunla açılsın. Yalnızca ilk gelen veride bir kez.
          if (!_prefilled) {
            _prefilled = true;
            if (benWord != null && benWord.isNotEmpty) {
              _textController.text = benWord;
              _textController.selection = TextSelection.collapsed(
                offset: benWord.length,
              );
            }
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatTarih(DateTime.now()),
                style: T.label.copyWith(
                  fontSize: 10,
                  color: Sd.ink3,
                  letterSpacing: .6,
                ),
              ),
              const SizedBox(height: 12),
              _wordLine(o, oWord),
              _wordLine(ben, benWord),
              const SizedBox(height: 6),
              _NoteField(
                controller: _textController,
                sending: sending,
                onSend: _addWord,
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
          );
        },
      ),
    );
  }

  Widget _historyPage() {
    return FutureBuilder<List<DailyWordDoc>>(
      future: _historyWords,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Sd.terra),
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: Text('Sözler yüklenemedi: ${snapshot.error}', style: T.hint),
          );
        }
        final words = snapshot.data ?? [];
        if (words.isEmpty) {
          return Center(
            child: Text('Henüz eklenmiş bir söz yok.', style: T.hint),
          );
        }
        return ListView.builder(
          padding: EdgeInsets.zero,
          itemCount: words.length,
          itemBuilder: (context, i) {
            final entry = words[i];
            final t = DateTime.tryParse(entry.dateId);
            final tarihStr = t != null ? _formatTarih(t) : entry.dateId;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tarihStr,
                    style: T.label.copyWith(
                      fontSize: 9.5,
                      color: Sd.terra,
                      letterSpacing: .6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _wordLine(o, entry.oEntry?.word),
                  _wordLine(ben, entry.benEntry?.word),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// çizgili not alanı + terracotta gönder (zarf) butonu
class _NoteField extends StatelessWidget {
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;
  const _NoteField({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Sd.card,
            border: Border.all(color: Sd.line2, width: 1.5),
            borderRadius: BorderRadius.circular(6),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: SdRuledLinesPainter()),
              ),
              TextField(
                controller: controller,
                keyboardType: TextInputType.multiline,
                minLines: 3,
                maxLines: 4,
                style: T.note,
                cursorColor: Sd.terra,
                decoration: InputDecoration(
                  hintText: 'güne bir söz bırak…',
                  hintStyle: T.note.copyWith(color: Sd.ink3),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.fromLTRB(12, 10, 54, 10),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 6,
          bottom: 6,
          child: sending
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Sd.terra,
                    ),
                  ),
                )
              : GestureDetector(
                  onTap: onSend,
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Sd.terra,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Sd.terraDeep, width: 1.2),
                    ),
                    child: const Icon(
                      Icons.mail_outline_rounded,
                      color: Sd.cream,
                      size: 18,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
