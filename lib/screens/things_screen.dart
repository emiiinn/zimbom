import 'dart:io';
import 'dart:math' as math;
import 'package:zimbom/core/exports.dart';
import 'package:zimbom/core/sd_theme.dart';
import 'package:zimbom/widgets/paper_background.dart';
import 'package:zimbom/widgets/paper_bits.dart';
import 'package:zimbom/widgets/sd_dialog.dart';
import 'package:zimbom/widgets/sd_inputs.dart';
import 'package:image_picker/image_picker.dart';

// "N ÖĞE · N TAMAM" damga stili (.count)
TextStyle get _stampCount =>
    T.label.copyWith(fontSize: 10, color: Sd.ink3, letterSpacing: .5);

// =====================================================================
//  1) LİSTELER SAYFASI (bottom-nav sekmesi) — polaroid grid
// =====================================================================
class ThingsScreen extends StatefulWidget {
  const ThingsScreen({super.key});

  @override
  State<ThingsScreen> createState() => _ThingsScreenState();
}

class _ThingsScreenState extends State<ThingsScreen> {
  late final Stream<List<ThingsList>> _listsStream;

  @override
  void initState() {
    super.initState();
    _listsStream = streamLists();
  }

  void _snack(String message) {
    if (!mounted) return;
    showSdSnack(context, message);
  }

  Future<void> _openNewListDialog() async {
    await showDialog(context: context, builder: (_) => const NewListDialog());
  }

  Future<void> _deleteList(ThingsList list) async {
    final ok = await _confirmDialog(
      context,
      title: 'Liste silinsin mi?',
      message: '"${list.title}" ve içindeki her şey kalıcı olarak silinecek.',
    );
    if (!ok) return;
    try {
      await deleteList(list.id);
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _openList(ThingsList list) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ThingsDetailScreen(list: list)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PaperScaffold(
      title: 'listelerimiz',
      leading: const Icon(Icons.favorite_rounded, color: Sd.terra, size: 24),
      action: _AddButton(onTap: _openNewListDialog),
      body: StreamBuilder<List<ThingsList>>(
        stream: _listsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Sd.terra),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Listeler yüklenemedi: ${snapshot.error}',
                style: T.hint,
              ),
            );
          }
          final lists = snapshot.data ?? [];
          if (lists.isEmpty) {
            return const SdEmptyState(
              title: 'henüz listemiz yok',
              subtitle: 'birlikte bir tane oluşturalım 🤍',
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 14,
              childAspectRatio: 0.70,
            ),
            itemCount: lists.length,
            itemBuilder: (context, i) {
              final list = lists[i];
              return _ListCard(
                list: list,
                tilt: i.isEven ? -1 : 1,
                onTap: () => _openList(list),
                onLongPress: () => _deleteList(list),
              );
            },
          );
        },
      ),
    );
  }
}

// liste kartı: klipsli kağıt kart — kare kapak + Caveat başlık + "N ÖĞE · N TAMAM"
class _ListCard extends StatelessWidget {
  final ThingsList list;
  final double tilt;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _ListCard({
    required this.list,
    required this.tilt,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final countStr =
        '${list.itemCount} ÖĞE'
        '${list.doneCount > 0 ? '  ·  ${list.doneCount} TAMAM' : ''}';
    return Transform.rotate(
      angle: tilt * math.pi / 180,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // kart — üstte klipse yer bırakır
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Container(
                padding: const EdgeInsets.fromLTRB(9, 9, 9, 0),
                decoration: BoxDecoration(
                  color: Sd.paper2,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Sd.edge),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x4D4A3F35),
                      blurRadius: 14,
                      spreadRadius: -4,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: AspectRatio(aspectRatio: 1, child: _cover()),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 2,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                list.title,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: T.cardTitle.copyWith(
                                  fontSize: 17,
                                  height: 1.05,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              countStr,
                              textAlign: TextAlign.center,
                              style: _stampCount,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(child: _PaperClip()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cover() {
    if (list.photoUrl == null) return _coverFill();
    return Image.network(
      list.photoUrl!,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _coverFill(),
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : _coverFill(),
    );
  }

  Widget _coverFill() => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Sd.paper2, Sd.kraft],
      ),
    ),
  );
}

// kartı panoya tutturan terracotta klips — kartın üst kenarına biner
class _PaperClip extends StatelessWidget {
  const _PaperClip();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // üst dar tırnak
      Container(
        width: 24,
        height: 11,
        decoration: BoxDecoration(
          color: Sd.terra,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          border: Border.all(color: Sd.terraDeep, width: 1),
        ),
      ),
      // geniş gövde + ortasında vida
      Container(
        width: 50,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Sd.terra,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Sd.terraDeep, width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x594A3F35),
              blurRadius: 6,
              spreadRadius: -2,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Container(
          width: 7,
          height: 7,
          decoration: const BoxDecoration(
            color: Sd.cream,
            shape: BoxShape.circle,
          ),
        ),
      ),
    ],
  );
}

// =====================================================================
//  2) LİSTE DETAY SAYFASI — gelecek | geçmiş ayraçları
// =====================================================================
class ThingsDetailScreen extends StatefulWidget {
  final ThingsList list;
  const ThingsDetailScreen({super.key, required this.list});

  @override
  State<ThingsDetailScreen> createState() => _ThingsDetailScreenState();
}

class _ThingsDetailScreenState extends State<ThingsDetailScreen> {
  // 0 = geçmiş (sol), 1 = gelecek (sağ)  — açılışta gelecek görünür
  int _tab = 1;
  late final Stream<List<ThingItem>> _itemsStream;
  // kapak fotoğrafı; değiştirilince canlı güncellensin diye local state
  late String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _itemsStream = streamItems(widget.list.id);
    _photoUrl = widget.list.photoUrl;
  }

  Future<void> _changePhoto() async {
    final newUrl = await showDialog<String>(
      context: context,
      builder: (_) =>
          ChangePhotoDialog(listId: widget.list.id, currentUrl: _photoUrl),
    );
    if (newUrl != null && mounted) setState(() => _photoUrl = newUrl);
  }

  void _snack(String message) {
    if (!mounted) return;
    showSdSnack(context, message);
  }

  Future<void> _openNewItemDialog() async {
    await showDialog(
      context: context,
      builder: (_) => NewItemDialog(listId: widget.list.id),
    );
    // eklenen öğe gelecek'te belirsin diye o sekmeye (sağ) geç
    if (mounted) setState(() => _tab = 1);
  }

  Future<void> _markDone(ThingItem item) async {
    try {
      await markItemDone(widget.list.id, item.id);
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _deleteItem(ThingItem item) async {
    final ok = await _confirmDialog(
      context,
      title: 'Silinsin mi?',
      message: '"${item.content}" listeden kaldırılacak.',
    );
    if (!ok) return;
    try {
      await deleteItem(widget.list.id, item);
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _unmark(ThingItem item) async {
    try {
      await unmarkItemDone(widget.list.id, item.id);
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // satıra uzun basınca: işaretle/geri al + sil seçenekleri
  Future<void> _itemActions(ThingItem item) async {
    await showDialog(
      context: context,
      builder: (dialogCtx) => SdDialog(
        title: 'öğe seçenekleri',
        actions: [
          SdGhostButton('vazgeç', onTap: () => Navigator.pop(dialogCtx)),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '"${item.content}"',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _stampCount.copyWith(color: Sd.terra),
            ),
            const SizedBox(height: 10),
            if (!item.isDone)
              _ActionRow(
                icon: Icons.check_circle_outline_rounded,
                color: Sd.green,
                label: 'yapıldı 😎',
                onTap: () {
                  Navigator.pop(dialogCtx);
                  _markDone(item);
                },
              )
            else
              _ActionRow(
                icon: Icons.undo_rounded,
                color: Sd.ink2,
                label: 'ups henüz yapılmamış 😮',
                onTap: () {
                  Navigator.pop(dialogCtx);
                  _unmark(item);
                },
              ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: SdDashedDivider(color: Sd.line),
            ),
            _ActionRow(
              icon: Icons.delete_outline_rounded,
              color: Sd.err,
              label: 'sil',
              labelColor: Sd.err,
              onTap: () {
                Navigator.pop(dialogCtx);
                _deleteItem(item);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Sd.paper,
      floatingActionButton: _SdFab(label: 'ekle', onTap: _openNewItemDialog),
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
                        widget.list.title,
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
                child: StreamBuilder<List<ThingItem>>(
                  stream: _itemsStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Sd.terra),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Öğeler yüklenemedi: ${snapshot.error}',
                          style: T.hint,
                        ),
                      );
                    }
                    final items = snapshot.data ?? [];
                    final gelecek = items.where((i) => !i.isDone).toList();
                    final gecmis = items.where((i) => i.isDone).toList();

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                          child: SegmentTabs(
                            tabs: [
                              'geçmiş (${gecmis.length})',
                              'gelecek (${gelecek.length})',
                            ],
                            index: _tab,
                            onChanged: (v) => setState(() => _tab = v),
                          ),
                        ),
                        _coverPhoto(),
                        Expanded(
                          child: IndexedStack(
                            index: _tab,
                            children: [
                              _gecmisList(gecmis),
                              _gelecekList(gelecek),
                            ],
                          ),
                        ),
                      ],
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

  // kapak: yoksa ekleme daveti (dokun); varsa bantlı polaroid (uzun bas → değiştir)
  Widget _coverPhoto() {
    if (_photoUrl == null) {
      return GestureDetector(
        onTap: _changePhoto,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 46,
          margin: const EdgeInsets.fromLTRB(16, 10, 16, 2),
          decoration: BoxDecoration(
            color: Sd.kraft,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Sd.line2),
          ),
          child: Center(child: Text('kapak eklemek için dokun', style: T.hint)),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: GestureDetector(
        onLongPress: _changePhoto,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: Sd.edge),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x734A3F35),
                    blurRadius: 12,
                    spreadRadius: -5,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(1),
                child: Image.network(
                  _photoUrl!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      Container(height: 150, color: Sd.paper2),
                ),
              ),
            ),
            const Positioned(
              top: -8,
              child: WashiTape(width: 70, height: 18, tilt: -5),
            ),
          ],
        ),
      ),
    );
  }

  // gelecek: içi boş kalp madde imi + metin; kesikli ayraç
  Widget _gelecekList(List<ThingItem> items) {
    if (items.isEmpty) {
      return const SdEmptyState(
        title: 'buraya yeni hayaller ekleyelim',
        subtitle: 'ilk hayali sen ekle ✨',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SdDashedDivider(color: Sd.line),
      itemBuilder: (context, i) => _itemRow(items[i], filled: false),
    );
  }

  // geçmiş (.visited): DOLU kalp + tam renkli metin (üstü çizili DEĞİL), tarih yok
  Widget _gecmisList(List<ThingItem> items) {
    if (items.isEmpty) {
      return const SdEmptyState(
        title: 'henüz tamamladığımız yok',
        subtitle: 'ama olacak 🤍',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SdDashedDivider(color: Sd.line),
          _itemRow(items[i], filled: true),
        ],
        const SizedBox(height: 24),
        Center(
          child: Text(
            'birlikte ${items.length} tanesini tamamladık 🤍',
            textAlign: TextAlign.center,
            style: T.note.copyWith(fontSize: 18, color: Sd.ink2),
          ),
        ),
      ],
    );
  }

  Widget _itemRow(ThingItem item, {required bool filled}) {
    return GestureDetector(
      onLongPress: () => _itemActions(item),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Icon(
              filled ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: Sd.terra,
              size: 18,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.content,
                style: T.body.copyWith(fontSize: 15.5, color: Sd.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
//  3) DIALOGLAR
// =====================================================================
class NewListDialog extends StatefulWidget {
  const NewListDialog({super.key});

  @override
  State<NewListDialog> createState() => _NewListDialogState();
}

class _NewListDialogState extends State<NewListDialog> {
  final _controller = TextEditingController();
  final _picker = ImagePicker();
  XFile? _photo;
  bool sending = false;
  String? errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _photo = picked);
  }

  Future<void> _save() async {
    setState(() {
      sending = true;
      errorMessage = null;
    });
    try {
      await addList(_controller.text, photo: _photo);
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
      title: 'Yeni liste',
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
          // kapak seçici
          GestureDetector(
            onTap: sending ? null : _pickPhoto,
            child: Container(
              height: 108,
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Sd.kraft,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Sd.line2, width: 1.5),
                image: _photo != null
                    ? DecorationImage(
                        image: FileImage(File(_photo!.path)),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: _photo == null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('📷', style: TextStyle(fontSize: 24)),
                          const SizedBox(height: 4),
                          Text('kapak ekle', style: T.hint),
                        ],
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Text('LİSTE ADI', style: T.label),
          const SizedBox(height: 5),
          _DialogField(
            controller: _controller,
            hint: 'yeni listemizin adı ne olsun?',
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

class NewItemDialog extends StatefulWidget {
  final String listId;
  const NewItemDialog({super.key, required this.listId});

  @override
  State<NewItemDialog> createState() => _NewItemDialogState();
}

class _NewItemDialogState extends State<NewItemDialog> {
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
      await addItem(widget.listId, _controller.text);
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
      title: 'Yeni öğe',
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
          Text('NE EKLEYELİM?', style: T.label),
          const SizedBox(height: 5),
          _DialogField(
            controller: _controller,
            hint: 'Kapadokya…',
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

class ChangePhotoDialog extends StatefulWidget {
  final String listId;
  final String? currentUrl;
  const ChangePhotoDialog({super.key, required this.listId, this.currentUrl});

  @override
  State<ChangePhotoDialog> createState() => _ChangePhotoDialogState();
}

class _ChangePhotoDialogState extends State<ChangePhotoDialog> {
  final _picker = ImagePicker();
  XFile? _photo;
  bool sending = false;
  String? errorMessage;

  Future<void> _pickPhoto() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _photo = picked);
  }

  Future<void> _save() async {
    if (_photo == null) return;
    setState(() {
      sending = true;
      errorMessage = null;
    });
    try {
      final url = await changeListPhoto(widget.listId, _photo!);
      if (mounted) Navigator.pop(context, url);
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

  @override
  Widget build(BuildContext context) {
    final hasPreview = _photo != null || widget.currentUrl != null;
    return SdDialog(
      title: 'Kapak fotoğrafı',
      actions: [
        SdGhostButton(
          'vazgeç',
          onTap: sending ? null : () => Navigator.pop(context),
        ),
        sending
            ? const _BusyButton()
            : SdPrimaryButton('kaydet', onTap: _photo == null ? null : _save),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: sending ? null : _pickPhoto,
            child: Container(
              height: 150,
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Sd.kraft,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Sd.line2, width: 1.5),
                image: _photo != null
                    ? DecorationImage(
                        image: FileImage(File(_photo!.path)),
                        fit: BoxFit.cover,
                      )
                    : (widget.currentUrl != null
                          ? DecorationImage(
                              image: NetworkImage(widget.currentUrl!),
                              fit: BoxFit.cover,
                            )
                          : null),
              ),
              child: hasPreview
                  ? null
                  : Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('📷', style: TextStyle(fontSize: 24)),
                          const SizedBox(height: 4),
                          Text('kapak ekle', style: T.hint),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text('değiştirmek için dokun', style: T.hint),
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

// eğik terracotta FAB (.fab) — "＋ ekle"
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

// öğe aksiyon diyaloğundaki tıklanır satır
class _ActionRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final Color? labelColor;
  final VoidCallback onTap;
  const _ActionRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: T.body.copyWith(
                fontSize: 15.5,
                color: labelColor ?? Sd.ink,
              ),
            ),
          ],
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
  const _DialogField({
    required this.controller,
    required this.hint,
    this.autofocus = false,
    this.onSubmitted,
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
        cursorColor: Sd.terra,
        style: T.body.copyWith(fontSize: 16),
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
