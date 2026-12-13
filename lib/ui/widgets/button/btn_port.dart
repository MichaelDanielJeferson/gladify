import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:pdfx/pdfx.dart';
import 'btn_elevated.dart';
import 'btn_icon.dart';
import '../text/app_text_style.dart';
import '../text/text_ellipsis.dart';
import '../../../services/portfolio/portfolio_session.dart';

class BtnPort extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final void Function(int index)? onPortTap;
  final VoidCallback? onAddTap;
  final bool showAddButton;
  final String? emptyText;

  const BtnPort({
    super.key,
    required this.items,
    this.onPortTap,
    this.onAddTap,
    this.showAddButton = false,
    this.emptyText,
  });

  /// Ambil jumlah views dari beberapa kemungkinan key. Fallback ke '0'
  /// kalau kosong / bukan angka.
  static String _formatViews(Map<String, dynamic> item) {
    dynamic raw = item['views'];
    if (raw == null) raw = item['countViewPortfolio'];
    if (raw == null) raw = item['count_view_portfolio'];
    if (raw == null) raw = item['countView'];

    int value;
    if (raw is int) {
      value = raw;
    } else if (raw is num) {
      value = raw.toInt();
    } else {
      value = int.tryParse(raw?.toString().trim() ?? '') ?? 0;
    }
    if (value < 0) value = 0;

    // Format ringkas: 1.2K, 3.4M.
    if (value >= 1000000) {
      final v = value / 1000000;
      return '${v.toStringAsFixed(v >= 10 ? 0 : 1)}M';
    }
    if (value >= 1000) {
      final v = value / 1000;
      return '${v.toStringAsFixed(v >= 10 ? 0 : 1)}K';
    }
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty = items.isEmpty;

    // Grid / empty state di belakang, tombol + di atas (selalu muncul).
    return Stack(
      children: [
        if (isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
            child: Center(
              child: Text(
                emptyText ??
                    'Belum ada portfolio.\nTekan tombol + untuk menambah.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            itemCount: items.length,
            padding: const EdgeInsets.only(
              left: 10,
              right: 10,
              top: 10,
              bottom: 90, // ruang untuk FAB +
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 1,
              mainAxisSpacing: 12,
              childAspectRatio: 3.0,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              final title = item['title']?.toString() ?? '';
              final description = item['description']?.toString() ?? '';
              final thumbnail = item['thumbnail']?.toString() ?? '';
              final fileUrl = item['image']?.toString() ?? '';
              // Prioritaskan thumbnail, fallback ke fileUrl (PDF).
              final displaySource =
                  thumbnail.isNotEmpty ? thumbnail : fileUrl;
              final viewsText = _formatViews(item);

              return BtnElevated(
                padding: const EdgeInsets.all(12),
                borderRadius: BorderRadius.circular(16),
                onPressed: () => onPortTap?.call(index),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: PortSourceImage(
                            source: displaySource,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Container(
                          width: 100,
                          height: 100,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            AppLocalizations.of(context)!.sedet,
                            style: AppTextStyle.text12bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  style: AppTextStyle.text15bold,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(
                                Icons.visibility_outlined,
                                size: 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                viewsText,
                                style: AppTextStyle.text12bold,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          EllipsisTextWidget(
                            text: description,
                            maxLines: 4,
                            fontSize: 12,
                            width: double.infinity,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

        // FAB + selalu muncul (selama showAddButton = true).
        if (showAddButton && onAddTap != null)
          Positioned(
            bottom: 24,
            right: 16,
            child: BtnIcon(
              onPressed: onAddTap!,
              icon: Icons.add,
              backgroundColor: Colors.pinkAccent,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
      ],
    );
  }
}

class PortSourceImage extends StatelessWidget {
  final String source;
  final double width;
  final double height;
  final BoxFit fit;

  const PortSourceImage({
    super.key,
    required this.source,
    this.width = 100,
    this.height = 100,
    this.fit = BoxFit.cover,
  });

  bool get _isNetwork =>
      source.startsWith('http://') || source.startsWith('https://');

  bool get _isPdf {
    final lower = source.toLowerCase();
    return lower.endsWith('.pdf') ||
        lower.contains('.pdf?') ||
        lower.contains('.pdf#');
  }

  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) {
      return _placeholder(Icons.broken_image);
    }

    // Kalau thumbnail berupa gambar (JPG/PNG/WebP) → Image.network biasa.
    if (_isNetwork && !_isPdf) {
      return Image.network(
        source,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _placeholder(Icons.broken_image),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return SizedBox(
            width: width,
            height: height,
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
      );
    }

    // Fallback: file PDF lama / tanpa thumbnail → render pakai pdfx.
    if (_isPdf) {
      return PdfThumbnail(
        url: source,
        width: width,
        height: height,
        fit: fit,
      );
    }

    return Image.asset(
      source,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => _placeholder(Icons.broken_image),
    );
  }

  Widget _placeholder(IconData icon) {
    return Container(
      width: width,
      height: height,
      color: Colors.black26,
      alignment: Alignment.center,
      child: Icon(icon, color: Colors.white54, size: 32),
    );
  }
}

class PdfThumbnail extends StatefulWidget {
  final String url;
  final double width;
  final double height;
  final BoxFit fit;

  const PdfThumbnail({
    super.key,
    required this.url,
    this.width = 100,
    this.height = 100,
    this.fit = BoxFit.cover,
  });

  @override
  State<PdfThumbnail> createState() => _PdfThumbnailState();
}

class _PdfThumbnailState extends State<PdfThumbnail> {
  static final Map<String, Uint8List> _cache = {};
  static final _Sema _sema = _Sema(2);
  static const int _thumbPx = 200;
  static const Duration _downloadTimeout = Duration(seconds: 60);
  Uint8List? _bytes;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant PdfThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _bytes = null;
      _error = false;
      _loading = true;
      _load();
    }
  }

  Future<void> _load() async {
    final url = widget.url;
    if (url.isEmpty) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = true;
        });
      }
      return;
    }
    final cached = _cache[url];
    if (cached != null) {
      if (mounted) {
        setState(() {
          _bytes = cached;
          _loading = false;
          _error = false;
        });
      }
      return;
    }
    await _sema.acquire();
    try {
      final cachedNow = _cache[url];
      if (cachedNow != null) {
        if (mounted) {
          setState(() {
            _bytes = cachedNow;
            _loading = false;
            _error = false;
          });
        }
        return;
      }
      final sw = Stopwatch()..start();
      final response = await _downloadPdf(url);
      final body = response.bodyBytes;
      if (body.isEmpty) {
        throw Exception('PDF body kosong');
      }
      debugPrint(
        '[PdfThumb] download ok: ${body.length} bytes, '
        '${sw.elapsedMilliseconds} ms, url=$url',
      );
      PortfolioSession.instance.savePdfBytes(url, body);
      final document = await PdfDocument.openData(body);
      try {
        if (document.pagesCount == 0) {
          throw Exception('PDF kosong');
        }
        final page = await document.getPage(1);
        try {
          final aspect = page.height / page.width;
          final renderHeight = (_thumbPx * aspect).round();
          final pageImage = await page.render(
            width: _thumbPx.toDouble(),
            height: renderHeight.toDouble(),
            format: PdfPageImageFormat.png,
            backgroundColor: '#FFFFFF',
          );
          if (pageImage == null) {
            throw Exception('Render PDF gagal');
          }
          final data = pageImage.bytes;
          _cache[url] = data;
          debugPrint(
            '[PdfThumb] render ok: ${data.length} bytes, '
            '${sw.elapsedMilliseconds} ms, url=$url',
          );
          if (mounted) {
            setState(() {
              _bytes = data;
              _loading = false;
              _error = false;
            });
          }
        } finally {
          await page.close();
        }
      } finally {
        await document.close();
      }
    } catch (e) {
      debugPrint('PdfThumbnail error: $e (url=${widget.url})');
      if (mounted) {
        setState(() {
          _loading = false;
          _error = true;
        });
      }
    } finally {
      _sema.release();
    }
  }

  Future<http.Response> _downloadPdf(String url, {int retries = 1}) async {
    Object? lastError;
    for (int attempt = 0; attempt <= retries; attempt++) {
      try {
        final res =
            await http.get(Uri.parse(url)).timeout(_downloadTimeout);
        if (res.statusCode != 200) {
          throw Exception('HTTP ${res.statusCode}');
        }
        if (res.bodyBytes.isEmpty) {
          throw Exception('PDF body kosong');
        }
        return res;
      } catch (e) {
        lastError = e;
        if (attempt < retries) {
          debugPrint(
            '[PdfThumb] retry #${attempt + 1} untuk url=$url (err=$e)',
          );
          await Future.delayed(const Duration(seconds: 2));
        }
      }
    }
    throw lastError ?? Exception('Download gagal');
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (_error || _bytes == null) {
      return Container(
        width: widget.width,
        height: widget.height,
        color: Colors.black26,
        alignment: Alignment.center,
        child: const Icon(
          Icons.picture_as_pdf,
          color: Colors.white54,
          size: 32,
        ),
      );
    }

    return Image.memory(
      _bytes!,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      gaplessPlayback: true,
    );
  }
}

class _Sema {
  final int max;
  int _count = 0;
  final List<Completer<void>> _waiters = [];
  _Sema(this.max);

  Future<void> acquire() async {
    if (_count < max) {
      _count++;
      return;
    }
    final c = Completer<void>();
    _waiters.add(c);
    await c.future;
  }

  void release() {
    if (_waiters.isNotEmpty) {
      _waiters.removeAt(0).complete();
    } else if (_count > 0) {
      _count--;
    }
  }
}