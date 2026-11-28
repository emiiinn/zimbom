// ============================== widgets/sd_dialog.dart
// Bantlı kağıt diyalog + açma yardımcısı.
import 'package:flutter/material.dart';
import '../core/sd_theme.dart';
import 'paper_bits.dart';

class SdDialog extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget> actions;
  final Widget? titleLeading;  // başlığın solu (geri oku)
  final Widget? titleTrailing; // başlığın sağı (geçmiş / ekle / tamam)
  const SdDialog({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.titleLeading,
    this.titleTrailing,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      // klavye açılınca diyalog yukarı kaysın, alan içeriği ezmesin
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Material(
              color: Colors.transparent,
              child: Stack(clipBehavior: Clip.none, children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                  decoration: BoxDecoration(
                    color: Sd.card,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Sd.edge),
                    boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 30, offset: Offset(0, 14))],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (titleLeading != null) ...[titleLeading!, const SizedBox(width: 6)],
                          Expanded(child: Text(title, style: T.dialogTitle)),
                          ?titleTrailing,
                        ],
                      ),
                      const SizedBox(height: 10),
                      child,
                      if (actions.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                          for (final a in actions) Padding(padding: const EdgeInsets.only(left: 10), child: a),
                        ]),
                      ],
                    ],
                  ),
                ),
                const Positioned(top: -8, left: 26, child: WashiTape(width: 70, height: 18, tilt: -5)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

Future<R?> showSdDialog<R>(BuildContext context, Widget dialog) => showGeneralDialog<R>(
  context: context,
  barrierDismissible: true,
  barrierLabel: 'kapat',
  barrierColor: const Color(0x66000000),
  pageBuilder: (_, _, _) => dialog,
);

// Krem "kağıt tost" snackbar — tüm uygulamada tek kaynak.
// Krem zemin + terracotta kenar & yazı, hafif yüzen kağıt hissi.
void showSdSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: T.body.copyWith(color: Sd.terraDeep)),
        backgroundColor: Sd.cream,
        behavior: SnackBarBehavior.floating,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: Sd.terra, width: 1.5),
        ),
      ),
    );
}
