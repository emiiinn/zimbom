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

// tarih damgası için Türkçe büyük harf diziler (i/İ doğru olsun diye ayrı)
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

const List<String> _gunlerBuyuk = [
  'PAZARTESİ',
  'SALI',
  'ÇARŞAMBA',
  'PERŞEMBE',
  'CUMA',
  'CUMARTESİ',
  'PAZAR',
];

String _formatTarih(DateTime t) =>
    '${t.day} ${_aylar[t.month - 1]} ${t.year}, ${_gunler[t.weekday - 1]}';

String _formatTarihUpper(DateTime t) =>
    '${t.day} ${_aylarBuyuk[t.month - 1]} ${t.year}, ${_gunlerBuyuk[t.weekday - 1]}';

class Date extends StatelessWidget {
  const Date({super.key});

  @override
  Widget build(BuildContext context) {
    // Kutu firebase'den VERİ ÇEKMEZ; sadece dokununca dialog'u açar.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        showDialog(context: context, builder: (_) => const DatesDialog());
      },
      child: PaperCard(
        tilt: -1.5,
        child: SizedBox(
          height: 138,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const HugeIcon(
                  icon: HugeIcons.strokeRoundedBookHeart,
                  color: Sd.terra,
                  size: 30,
                ),
                const SizedBox(height: 8),
                Text(
                  'hatıra defterimiz',
                  textAlign: TextAlign.center,
                  style: T.cardTitle.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 2),
                Text('açmak için dokun', style: T.hint),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DatesDialog extends StatefulWidget {
  const DatesDialog({super.key});

  @override
  State<DatesDialog> createState() => _DatesDialogState();
}

class _DatesDialogState extends State<DatesDialog> {
  final _textController = TextEditingController();

  bool sending = false;
  int currentPageIndex = 0; // 0 = hatıra listesi, 1 = hatıra ekle
  String? errorMessage;
  DateTime? _selectedDate;

  // Hatıralar SADECE dialog açılınca bir kez çekilir (sürekli stream yok).
  late Future<List<Dates>> _datesFuture;

  @override
  void initState() {
    super.initState();
    _datesFuture = getAllDates();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _reloadDates() => setState(() => _datesFuture = getAllDates());

  void _showAdd() => setState(() => currentPageIndex = 1);
  void _showList() => setState(() {
    currentPageIndex = 0;
    errorMessage = null;
  });

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 50),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _saveDate() async {
    if (_selectedDate == null) {
      setState(() => errorMessage = 'Önce bir tarih seç.');
      return;
    }
    if (_textController.text.trim().isEmpty) {
      setState(() => errorMessage = 'Hatıra metni boş olamaz.');
      return;
    }
    setState(() {
      sending = true;
      errorMessage = null;
    });
    try {
      await addDate(_textController.text, _selectedDate!);
      if (!mounted) return;
      setState(() {
        _textController.clear();
        _selectedDate = null;
        _datesFuture = getAllDates(); // listeyi tazele
        currentPageIndex = 0; // listeye dön
        sending = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.toString().replaceFirst('Exception: ', '');
          sending = false;
        });
      }
    }
  }

  Future<void> _confirmDelete(Dates hatira) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => SdDialog(
        title: 'Hatıra silinsin mi?',
        actions: [
          SdGhostButton('vazgeç', onTap: () => Navigator.pop(context, false)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Sd.err),
            child: Text('Sil', style: T.body.copyWith(color: Sd.err)),
          ),
        ],
        child: Text(
          '"${hatira.title}" kalıcı olarak silinecek.',
          style: T.body.copyWith(color: Sd.ink2, fontSize: 15),
        ),
      ),
    );
    if (ok != true) return;
    try {
      await deleteDate(hatira.id);
      _reloadDates();
    } catch (e) {
      if (mounted) {
        setState(
          () => errorMessage = e.toString().replaceFirst('Exception: ', ''),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdd = currentPageIndex == 1;
    return SdDialog(
      title: isAdd ? 'Hatıra Ekle' : 'Hatıra Defteri',
      titleLeading: isAdd
          ? GestureDetector(
              onTap: _showList,
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Sd.ink2,
                size: 22,
              ),
            )
          : null,
      titleTrailing: isAdd
          ? null
          : GestureDetector(
              onTap: _showAdd,
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded, color: Sd.terra, size: 18),
                  const SizedBox(width: 2),
                  Text(
                    'EKLE',
                    style: T.label.copyWith(
                      fontSize: 10.5,
                      color: Sd.terra,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
      actions: isAdd
          ? const []
          : [SdGhostButton('kapat', onTap: () => Navigator.pop(context))],
      child: SizedBox(
        width: double.maxFinite,
        height: 380, // sabit boyut, sayfa değişince zıplama olmasın
        child: IndexedStack(
          index: currentPageIndex,
          children: [_listPage(), _addPage()],
        ),
      ),
    );
  }

  Widget _listPage() {
    return FutureBuilder<List<Dates>>(
      future: _datesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Sd.terra),
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Hatıralar yüklenemedi: ${snapshot.error}',
              style: T.hint,
            ),
          );
        }
        final hatiralar = snapshot.data ?? [];
        if (hatiralar.isEmpty) {
          return Center(
            child: Text(
              'Henüz bir hatıra yok.\nEklemek için + butonuna dokun.',
              textAlign: TextAlign.center,
              style: T.hint,
            ),
          );
        }
        return ListView.separated(
          padding: EdgeInsets.zero,
          itemCount: hatiralar.length,
          separatorBuilder: (_, _) => const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: SdDashedDivider(),
          ),
          itemBuilder: (context, i) {
            final h = hatiralar[i];
            // uzun basınca sil
            return GestureDetector(
              onLongPress: () => _confirmDelete(h),
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    h.date != null ? _formatTarihUpper(h.date!) : 'TARİHSİZ',
                    style: T.label.copyWith(
                      fontSize: 9.5,
                      color: Sd.terra,
                      letterSpacing: .6,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(h.title, style: T.note),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _addPage() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // tarih seçici (kağıt alan görünümlü)
          GestureDetector(
            onTap: _pickDate,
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
                  const Text('📅', style: TextStyle(fontSize: 17)),
                  const SizedBox(width: 10),
                  Text(
                    _selectedDate == null
                        ? 'tarih seç'
                        : _formatTarih(_selectedDate!),
                    style: T.body.copyWith(
                      fontSize: 16,
                      color: _selectedDate == null ? Sd.ink3 : Sd.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SdField(
            controller: _textController,
            hint: 'o tarihte ne oldu?',
            minLines: 3,
            maxLines: 6,
            lined: true,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: sending
                ? const Center(
                    child: CircularProgressIndicator(color: Sd.terra),
                  )
                : SdPrimaryButton('💾 Kaydet', onTap: _saveDate),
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
