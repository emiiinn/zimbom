import 'package:zimbom/core/exports.dart';
import 'package:zimbom/core/sd_theme.dart';
import 'package:zimbom/widgets/paper_bits.dart';
import 'package:zimbom/widgets/sd_dialog.dart';
import 'package:zimbom/widgets/sd_inputs.dart';

const List<String> _ayKisa = [
  'Oca',
  'Şub',
  'Mar',
  'Nis',
  'May',
  'Haz',
  'Tem',
  'Ağu',
  'Eyl',
  'Eki',
  'Kas',
  'Ara',
];

String _kisaTarih(DateTime t) => '${t.day} ${_ayKisa[t.month - 1]} ${t.year}';

int? _latestBookPage(Book book, {required bool isBen}) {
  final dateIds = book.progress.keys.toList()..sort((a, b) => b.compareTo(a));
  for (final dateId in dateIds) {
    final entry = isBen
        ? book.progress[dateId]!.benEntry
        : book.progress[dateId]!.oEntry;
    if (entry != null) return entry.page;
  }
  return null;
}

class BookClub extends StatefulWidget {
  const BookClub({super.key});

  @override
  State<BookClub> createState() => _BookClubState();
}

class _BookClubState extends State<BookClub> {
  late Stream<Book?> _activeBookStream;

  @override
  void initState() {
    super.initState();
    _activeBookStream = streamActiveBook();
  }

  Future<void> _openDialog(bool hasBook, Book? book) async {
    await showDialog(
      context: context,
      builder: (_) => hasBook
          ? BookProgressDialog(book: book!)
          : const NewBookDialog(), // buna ekleyeceğim geçmiş kitapları
    );
    if (mounted) {
      setState(() {
        _activeBookStream = streamActiveBook();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      tilt: 1,
      child: SizedBox(
        height: 138,
        child: StreamBuilder<Book?>(
          stream: _activeBookStream,
          builder: (context, snapshot) {
            final book = snapshot.data;
            final hasBook = book != null;
            final oPage = hasBook ? _latestBookPage(book, isBen: false) : null;
            final benPage = hasBook ? _latestBookPage(book, isBen: true) : null;

            return GestureDetector(
              onTap: () => _openDialog(hasBook, book),
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MAİ LİTTLE DİPPER ',
                    style: T.label.copyWith(
                      fontSize: 10.5,
                      color: Sd.terra,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!hasBook)
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              'biz kültürsüz bi çiftiz...',
                              textAlign: TextAlign.center,
                              style: T.hint,
                            ),
                          ),
                          /* const SizedBox(width: 6),
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedSmile,
                            color: Sd.ink2,
                            size: 16,
                          ),*/
                        ],
                      ),
                    )
                  else ...[
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.cardTitle.copyWith(fontSize: 19),
                    ),
                    // her iki okuyucu için ayrı ilerleme çubuğu (o & ben)
                    _personBar(o, oPage, book.totalPages),
                    _personBar(ben, benPage, book.totalPages),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // kişi başına ilerleme: isim + sayfa + kalın terracotta çubuk
  Widget _personBar(String name, int? page, int total) {
    final ratio = (total > 0 && page != null && page > 0)
        ? (page / total).clamp(0.0, 1.0).toDouble()
        : 0.0;
    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name.toUpperCase(),
                style: T.label.copyWith(
                  fontSize: 9,
                  color: Sd.ink2,
                  letterSpacing: .8,
                ),
              ),
              Text(
                page == null ? '—' : '$page',
                style: T.label.copyWith(
                  fontSize: 10,
                  color: Sd.terra,
                  letterSpacing: .5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Container(
            height: 10,
            decoration: BoxDecoration(
              color: Sd.kraft,
              border: Border.all(color: Sd.line2),
              borderRadius: BorderRadius.circular(5),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: ratio,
              child: Container(
                decoration: BoxDecoration(
                  color: Sd.terra,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // aktif kitap yokken "geçmiş kitaplar" butonu
}

class NewBookDialog extends StatefulWidget {
  const NewBookDialog({super.key});

  @override
  State<NewBookDialog> createState() => _NewBookDialogState();
}

class _NewBookDialogState extends State<NewBookDialog> {
  final _titleController = TextEditingController();
  final _totalPagesController = TextEditingController();
  bool sending = false;
  String? errorMessage;

  @override
  void dispose() {
    _titleController.dispose();
    _totalPagesController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      sending = true;
      errorMessage = null;
    });
    try {
      await startNewBook(
        _titleController.text,
        int.tryParse(_totalPagesController.text) ?? 0,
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

  // aktif kitap olmasa da geçmişte okunanları göster
  Future<void> _openHistory() async {
    await showDialog(
      context: context,
      builder: (_) => const BooksHistoryDialog(),
    );
  }

  Widget _historyButton() => GestureDetector(
    onTap: _openHistory,
    behavior: HitTestBehavior.opaque,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const HugeIcon(
          icon: HugeIcons.strokeRoundedBookCheck,
          color: Sd.terra,
          size: 16,
        ),
        const SizedBox(width: 3),
        Text(
          'okuduğumuz kitaplar',
          style: T.label.copyWith(
            fontSize: 10.5,
            color: Sd.terra,
            letterSpacing: 1,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SdDialog(
      title: 'Yeni kitap',
      titleTrailing: _historyButton(),
      actions: [
        SdGhostButton(
          'vazgeç',
          onTap: sending ? null : () => Navigator.pop(context),
        ),
        SdPrimaryButton('başla', onTap: sending ? null : _start),
      ],
      child: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'KİTAP ADI',
              style: T.label.copyWith(
                fontSize: 9,
                color: Sd.ink3,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 5),
            SdField(
              controller: _titleController,
              hint: 'hangi kitabı okuyoruz?',
            ),
            const SizedBox(height: 12),
            Text(
              'TOPLAM SAYFA',
              style: T.label.copyWith(
                fontSize: 9,
                color: Sd.ink3,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 5),
            SdField(
              controller: _totalPagesController,
              hint: 'çok uzun olmasın...',
              keyboardType: TextInputType.number,
            ),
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

class BookProgressDialog extends StatefulWidget {
  final Book book;

  const BookProgressDialog({super.key, required this.book});

  @override
  State<BookProgressDialog> createState() => _BookProgressDialogState();
}

class _BookProgressDialogState extends State<BookProgressDialog> {
  final _pageController = TextEditingController();
  int currentPageIndex = 0;
  bool sending = false;
  bool finishing = false;
  String? errorMessage;

  late final Stream<Book?> _bookStream;
  late final Future<List<Book>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _bookStream = streamActiveBook();
    _historyFuture = getAllBooks();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showHistory() => setState(() => currentPageIndex = 1);
  void _showActive() => setState(() => currentPageIndex = 0);

  Future<void> _saveProgress() async {
    final page = int.tryParse(_pageController.text);
    if (page == null) return;

    setState(() {
      sending = true;
      errorMessage = null;
    });
    try {
      await updateMyProgress(widget.book.title, page);
      _pageController.clear();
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

  Future<void> _finish() async {
    setState(() => finishing = true);
    try {
      await finishActiveBook(widget.book.title);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(
          () => errorMessage = e.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => finishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHistory = currentPageIndex == 1;
    return SdDialog(
      title: isHistory ? 'Okuduğumuz Kitaplar' : widget.book.title,
      titleLeading: isHistory
          ? GestureDetector(
              onTap: _showActive,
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
              child: const Icon(
                Icons.library_books_outlined,
                color: Sd.terra,
                size: 20,
              ),
            ),
      actions: isHistory
          ? [SdGhostButton('Tamam', onTap: () => Navigator.pop(context))]
          : [
              TextButton.icon(
                onPressed: finishing ? null : _finish,
                icon: finishing
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Sd.err,
                        ),
                      )
                    : const Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: Sd.err,
                      ),
                label: Text(
                  'kitabı bitir',
                  style: T.body.copyWith(color: Sd.err),
                ),
                style: TextButton.styleFrom(foregroundColor: Sd.err),
              ),
              SdGhostButton('Tamam', onTap: () => Navigator.pop(context)),
            ],
      child: SizedBox(
        width: double.maxFinite,
        height: 300,
        child: IndexedStack(
          index: currentPageIndex,
          children: [_activePage(), _historyPage()],
        ),
      ),
    );
  }

  Widget _progressRow(String name, int? page) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name.toUpperCase(),
            style: T.label.copyWith(
              fontSize: 10,
              color: Sd.ink2,
              letterSpacing: .8,
            ),
          ),
          page == null
              ? Text(
                  'cehalet mutluluktur',
                  style: T.body.copyWith(color: Sd.ink3),
                )
              : Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$page. ',
                        style: T.cardTitle.copyWith(
                          color: Sd.terra,
                          fontSize: 19,
                        ),
                      ),
                      TextSpan(
                        text: 'sayfa',
                        style: T.body.copyWith(color: Sd.ink2),
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _activePage() {
    return SingleChildScrollView(
      child: StreamBuilder<Book?>(
        stream: _bookStream,
        builder: (context, snapshot) {
          final book = snapshot.data ?? widget.book;
          final oPage = _latestBookPage(book, isBen: false);
          final benPage = _latestBookPage(book, isBen: true);

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.startedAt != null
                    ? '${book.totalPages} SAYFA · BAŞLAMA ${_kisaTarih(book.startedAt!)}'
                    : '${book.totalPages} SAYFA',
                style: T.label.copyWith(
                  fontSize: 9.5,
                  color: Sd.ink3,
                  letterSpacing: .6,
                ),
              ),
              const SizedBox(height: 12),
              const SdDashedDivider(),
              _progressRow(o, oPage),
              _progressRow(ben, benPage),
              const SdDashedDivider(),
              const SizedBox(height: 14),
              Row(
                children: [
                  SizedBox(
                    width: 72,
                    child: SdField(
                      controller: _pageController,
                      hint: '${benPage ?? 0}',
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SdPrimaryButton(
                      'Güncelle',
                      onTap: sending ? null : _saveProgress,
                    ),
                  ),
                ],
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

  Widget _historyPage() => BookHistoryList(future: _historyFuture);
}

// Okunan kitaplar listesi — hem aktif kitap diyaloğu hem "geçmiş" diyaloğu kullanır.
class BookHistoryList extends StatelessWidget {
  final Future<List<Book>> future;
  const BookHistoryList({super.key, required this.future});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Book>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Sd.terra),
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Kitaplar yüklenemedi: ${snapshot.error}',
              style: T.hint,
            ),
          );
        }
        final books = snapshot.data ?? [];
        if (books.isEmpty) {
          return Center(child: Text('Henüz kitap eklenmemiş.', style: T.hint));
        }
        return ListView.separated(
          padding: EdgeInsets.zero,
          itemCount: books.length,
          separatorBuilder: (_, _) => const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: SdDashedDivider(),
          ),
          itemBuilder: (context, i) {
            final b = books[i];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.title, style: T.cardTitle.copyWith(fontSize: 19)),
                  const SizedBox(height: 2),
                  Text(
                    '${b.totalPages} SAYFA',
                    style: T.label.copyWith(
                      fontSize: 9,
                      color: Sd.ink3,
                      letterSpacing: .8,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// Aktif kitap yokken geçmiş kitapları göstermek için diyalog.
class BooksHistoryDialog extends StatefulWidget {
  const BooksHistoryDialog({super.key});

  @override
  State<BooksHistoryDialog> createState() => _BooksHistoryDialogState();
}

class _BooksHistoryDialogState extends State<BooksHistoryDialog> {
  late final Future<List<Book>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = getAllBooks();
  }

  @override
  Widget build(BuildContext context) {
    return SdDialog(
      title: 'Okuduğumuz Kitaplar',
      actions: [SdGhostButton('kapat', onTap: () => Navigator.pop(context))],
      child: SizedBox(
        width: double.maxFinite,
        height: 320,
        child: BookHistoryList(future: _historyFuture),
      ),
    );
  }
}
