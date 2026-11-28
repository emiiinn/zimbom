import 'dart:ui' show ImageFilter;
import 'package:zimbom/core/exports.dart';
import 'package:zimbom/core/sd_theme.dart';

// ilişki manifestosu görselinin yolu (yerel asset)
const String _manifestoAsset = 'assets/manifesto.jpg';

// --- sayfanın en altına konacak bölüm: yazı + linkli buton ---
class ManifestoSection extends StatelessWidget {
  const ManifestoSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Column(
        children: [
          Text(
            "emin esma'yı seviyo",
            textAlign: TextAlign.center,
            style: T.hint.copyWith(color: Sd.ink3),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => _openManifesto(context),
            behavior: HitTestBehavior.opaque,
            child: Text(
              'manifesto 101',
              style: T.body.copyWith(
                color: Sd.terra,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: Sd.terra,
                decorationThickness: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// alttan yukarı kayarak açılan tam ekran görüntüleyici
void _openManifesto(BuildContext context) {
  Navigator.of(context).push(
    PageRouteBuilder(
      opaque: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => const _ManifestoViewerPage(),
      // alttan yukarı kayma animasyonu
      transitionsBuilder: (_, anim, _, child) {
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1), // ekranın altından başla
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    ),
  );
}

class _ManifestoViewerPage extends StatelessWidget {
  const _ManifestoViewerPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // karartılmış + blurlu arkaplan; boş yere dokununca kapanır
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(color: Colors.black54),
              ),
            ),
          ),

          // başlık (kalpler) + büyük görsel
          SafeArea(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 16, bottom: 8),
                  child: _HeartsTitle(),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: InteractiveViewer(
                      maxScale: 4,
                      child: Image.asset(
                        _manifestoAsset,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Center(
                          child: Icon(
                            Icons.broken_image,
                            color: Colors.white54,
                            size: 64,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // sağ üstte kapat butonu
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
        ],
      ),
    );
  }
}

// başlık: bir sıra kalp (ortadan kenarlara küçülen), sıcak palet
class _HeartsTitle extends StatelessWidget {
  const _HeartsTitle();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.favorite_rounded, color: Sd.rose, size: 18),
        SizedBox(width: 6),
        Icon(Icons.favorite_rounded, color: Sd.terra, size: 26),
        SizedBox(width: 6),
        Icon(Icons.favorite_rounded, color: Sd.terra, size: 34),
        SizedBox(width: 6),
        Icon(Icons.favorite_rounded, color: Sd.terra, size: 26),
        SizedBox(width: 6),
        Icon(Icons.favorite_rounded, color: Sd.rose, size: 18),
      ],
    );
  }
}
