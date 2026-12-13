// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:pdfx/pdfx.dart';
// import '../../widgets/widget_lain/shadow.dart';
// import '../../widgets/text/app_text_style.dart';
// import '../../../services/portfolio/get_portfolio_service.dart';
// import '../../../services/portfolio/portfolio_session.dart';

// class PortfolioPage extends StatefulWidget {
//   @override
//   _PortfolioState createState() => _PortfolioState();
// }

// class _PortfolioState extends State<PortfolioPage> {
//   String _title = '';
//   String _views = '';
//   String _description = '';
//   String _image = '';
//   String _pdfUrl = '';

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     final args = ModalRoute.of(context)?.settings.arguments;
//     debugPrint('PORTFOLIO PAGE ARGS TYPE: ${args.runtimeType}');
//     if (args is PortfolioItem) {
//       _title = args.jobTitle;
//       _views = '';
//       _description = args.description;
//       _image = args.fileUrl;
//       if (_looksLikePdf(_image)) _pdfUrl = _image;
//     } else if (args is Map<String, dynamic>) {
//       _title = args['title']?.toString() ?? '';
//       _views = args['views']?.toString() ?? '';
//       _description = args['description']?.toString() ?? '';
//       _image = args['image']?.toString() ?? '';
//       if (_looksLikePdf(_image)) _pdfUrl = _image;
//     }
//   }

//   bool _looksLikePdf(String s) {
//     final lower = s.toLowerCase();
//     return lower.endsWith('.pdf') || lower.contains('.pdf?') || lower.contains('.pdf#');
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Row(
//           children: [
//             Expanded(
//               child: Text(
//                 _title.isEmpty ? 'Portfolio' : _title,
//                 style: AppTextStyle.text17bold,
//               ),
//             ),
//             if (_views.isNotEmpty) ...[
//               const Icon(Icons.visibility_outlined),
//               const SizedBox(width: 5),
//               Text(_views, style: AppTextStyle.text15bold),
//               const SizedBox(width: 10),
//             ],
//           ],
//         ),
//       ),
//       body: SafeArea(
//         top: false,
//         bottom: false,
//         child: Stack(
//           children: [
//             Positioned.fill(child: _buildContent()),
//             Positioned(
//               bottom: 0,
//               right: 0,
//               left: 0,
//               child: SafeArea(
//                 top: false,
//                 bottom: true,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       begin: Alignment.topCenter,
//                       end: Alignment.bottomCenter,
//                       colors: [
//                         Colors.transparent,
//                         Colors.black.withOpacity(0.75),
//                       ],
//                     ),
//                   ),
//                   padding: const EdgeInsets.all(12),
//                   child: Text(
//                     _description.isEmpty ? '-' : _description,
//                     style: AppTextStyle.text15bold.copyWith(
//                       shadows: Shadows.textShadow,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildContent() {
//     if (_pdfUrl.isNotEmpty) {
//       return _PdfPortfolioView(url: _pdfUrl);
//     }
//     if (_image.isEmpty) {
//       return _placeholder(Icons.broken_image);
//     }
//     final isNetwork =
//         _image.startsWith('http://') || _image.startsWith('https://');
//     if (isNetwork) {
//       return Image.network(
//         _image,
//         width: double.infinity,
//         fit: BoxFit.cover,
//         errorBuilder: (_, __, ___) => _placeholder(Icons.broken_image),
//         loadingBuilder: (context, child, progress) {
//           if (progress == null) return child;
//           return const Center(child: CircularProgressIndicator());
//         },
//       );
//     }
//     return Image.asset(
//       _image,
//       width: double.infinity,
//       fit: BoxFit.cover,
//       errorBuilder: (_, __, ___) => _placeholder(Icons.broken_image),
//     );
//   }

//   Widget _placeholder(IconData icon) {
//     return Container(
//       color: Colors.black26,
//       alignment: Alignment.center,
//       child: Icon(icon, color: Colors.white54, size: 64),
//     );
//   }
// }

// class _PdfPortfolioView extends StatefulWidget {
//   final String url;
//   const _PdfPortfolioView({required this.url});

//   @override
//   State<_PdfPortfolioView> createState() => _PdfPortfolioViewState();
// }

// class _PdfPortfolioViewState extends State<_PdfPortfolioView> {
//   PdfControllerPinch? _controller;
//   bool _loading = true;
//   String? _error;

//   @override
//   void initState() {
//     super.initState();
//     _open();
//   }

//   Future<void> _open() async {
//     try {
//       final sw = Stopwatch()..start();
//       Uint8List bytes;
//       final cached = PortfolioSession.instance.pdfBytesOf(widget.url);
//       if (cached != null && cached.isNotEmpty) {
//         bytes = cached;
//         debugPrint(
//           '[PdfView] pakai cache: ${bytes.length} bytes '
//           'untuk ${widget.url}',
//         );
//       } else {
//         final res = await _downloadPdf(widget.url);
//         bytes = res.bodyBytes;
//         if (bytes.isEmpty) throw Exception('PDF body kosong');
//         PortfolioSession.instance.savePdfBytes(widget.url, bytes);
//         debugPrint(
//           '[PdfView] download ok: ${bytes.length} bytes, '
//           '${sw.elapsedMilliseconds} ms',
//         );
//       }
//       final doc = await PdfDocument.openData(bytes);
//       final controller = PdfControllerPinch(document: Future.value(doc));
//       if (!mounted) {
//         controller.dispose();
//         return;
//       }
//       setState(() {
//         _controller = controller;
//         _loading = false;
//         _error = null;
//       });
//     } catch (e) {
//       debugPrint('[PdfView] error: $e');
//       if (mounted) {
//         setState(() {
//           _loading = false;
//           _error = e.toString();
//         });
//       }
//     }
//   }

//   Future<http.Response> _downloadPdf(String url) async {
//     Object? lastError;
//     for (int attempt = 0; attempt <= 1; attempt++) {
//       try {
//         final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 60));
//         if (res.statusCode != 200) {
//           throw Exception('HTTP ${res.statusCode}');
//         }
//         if (res.bodyBytes.isEmpty) {
//           throw Exception('PDF body kosong');
//         }
//         return res;
//       } catch (e) {
//         lastError = e;
//         if (attempt < 1) {
//           debugPrint('[PdfView] retry #1 untuk url=$url (err=$e)');
//           await Future.delayed(const Duration(seconds: 2));
//         }
//       }
//     }
//     throw lastError ?? Exception('Download gagal');
//   }

//   @override
//   void dispose() {
//     _controller?.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_loading) {
//       return Container(
//         color: Colors.black,
//         child: const Center(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               CircularProgressIndicator(),
//               SizedBox(height: 12),
//               Text(
//                 'Memuat PDF...',
//                 style: TextStyle(color: Colors.white70),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//     if (_error != null || _controller == null) {
//       return Container(
//         color: Colors.black26,
//         alignment: Alignment.center,
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Icon(
//                 Icons.picture_as_pdf,
//                 color: Colors.white54,
//                 size: 64,
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 'Gagal memuat PDF:\n${_error ?? ''}',
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(color: Colors.white70),
//               ),
//               const SizedBox(height: 16),
//               ElevatedButton(
//                 onPressed: () {
//                   setState(() {
//                     _loading = true;
//                     _error = null;
//                     _controller?.dispose();
//                     _controller = null;
//                   });
//                   _open();
//                 },
//                 child: const Text('Coba Lagi'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return PdfViewPinch(
//       controller: _controller!,
//       backgroundDecoration: const BoxDecoration(color: Colors.black),
//     );
//   }
// }








import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pdfx/pdfx.dart';
import '../../widgets/widget_lain/shadow.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/button/btn_icon.dart';
import '../../../services/portfolio/get_portfolio_service.dart';
import '../../../services/portfolio/portfolio_session.dart';

class PortfolioPage extends StatefulWidget {
  @override
  _PortfolioState createState() => _PortfolioState();
}

class _PortfolioState extends State<PortfolioPage> {
  String _title = '';
  String _views = '';
  String _description = '';
  String _image = '';
  String _pdfUrl = '';

  // ID portfolio (kosong jika dibuka dari data dummy visitor).
  String _portfolioId = '';

  // Flag agar tombol delete tidak dobel klik.
  bool _deleting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    debugPrint('PORTFOLIO PAGE ARGS TYPE: ${args.runtimeType}');
    if (args is PortfolioItem) {
      _portfolioId = args.id;
      _title = args.jobTitle;
      _views = '';
      _description = args.description;
      _image = args.fileUrl;
      if (_looksLikePdf(_image)) _pdfUrl = _image;
    } else if (args is Map<String, dynamic>) {
      _portfolioId = args['id']?.toString() ?? '';
      _title = args['title']?.toString() ?? '';
      _views = args['views']?.toString() ?? '';
      _description = args['description']?.toString() ?? '';
      _image = args['image']?.toString() ?? '';
      if (_looksLikePdf(_image)) _pdfUrl = _image;
    }
  }

  bool _looksLikePdf(String s) {
    final lower = s.toLowerCase();
    return lower.endsWith('.pdf') ||
        lower.contains('.pdf?') ||
        lower.contains('.pdf#');
  }

  bool get _canDelete => _portfolioId.trim().isNotEmpty;

  Future<void> _onDeleteTap() async {
    if (_deleting || !_canDelete) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF181818),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Hapus Portfolio',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Kamu yakin ingin hapus portfolio "$_title" ?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Batal',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final ok = await PortfolioSession.instance.deleteItem(_portfolioId);
      if (!mounted) return;

      if (ok) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Portfolio "$_title" berhasil dihapus.'),
          ),
        );
        navigator.pop();
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Portfolio tidak ditemukan.')),
        );
        setState(() => _deleting = false);
      }
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
      setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Expanded(
              child: Text(
                _title.isEmpty ? 'Portfolio' : _title,
                style: AppTextStyle.text17bold,
              ),
            ),
            if (_views.isNotEmpty) ...[
              const Icon(Icons.visibility_outlined),
              const SizedBox(width: 5),
              Text(_views, style: AppTextStyle.text15bold),
              const SizedBox(width: 10),
            ],
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Stack(
          children: [
            Positioned.fill(child: _buildContent()),
            Positioned(
              bottom: 0,
              right: 0,
              left: 0,
              child: SafeArea(
                top: false,
                bottom: true,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.75),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // ============================
                      // KIRI: _description
                      // ============================
                      Expanded(
                        child: Text(
                          _description.isEmpty ? '-' : _description,
                          style: AppTextStyle.text15bold.copyWith(
                            shadows: Shadows.textShadow,
                          ),
                        ),
                      ),

                      // ============================
                      // KANAN: tombol delete
                      // ============================
                      if (_canDelete) ...[
                        const SizedBox(width: 12),
                        if (_deleting)
                          const SizedBox(
                            width: 25,
                            height: 25,
                            child: Padding(
                              padding: EdgeInsets.all(2),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            ),
                          )
                        else
                          BtnIcon(
                            onPressed: _onDeleteTap,
                            icon: Icons.delete_outline,
                            shadows: Shadows.iconShadow,
                            size: 25.0,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_pdfUrl.isNotEmpty) {
      return _PdfPortfolioView(url: _pdfUrl);
    }
    if (_image.isEmpty) {
      return _placeholder(Icons.broken_image);
    }
    final isNetwork =
        _image.startsWith('http://') || _image.startsWith('https://');
    if (isNetwork) {
      return Image.network(
        _image,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(Icons.broken_image),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
      );
    }
    return Image.asset(
      _image,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder(Icons.broken_image),
    );
  }

  Widget _placeholder(IconData icon) {
    return Container(
      color: Colors.black26,
      alignment: Alignment.center,
      child: Icon(icon, color: Colors.white54, size: 64),
    );
  }
}

class _PdfPortfolioView extends StatefulWidget {
  final String url;
  const _PdfPortfolioView({required this.url});

  @override
  State<_PdfPortfolioView> createState() => _PdfPortfolioViewState();
}

class _PdfPortfolioViewState extends State<_PdfPortfolioView> {
  PdfControllerPinch? _controller;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final sw = Stopwatch()..start();
      Uint8List bytes;
      final cached = PortfolioSession.instance.pdfBytesOf(widget.url);
      if (cached != null && cached.isNotEmpty) {
        bytes = cached;
        debugPrint(
          '[PdfView] pakai cache: ${bytes.length} bytes '
          'untuk ${widget.url}',
        );
      } else {
        final res = await _downloadPdf(widget.url);
        bytes = res.bodyBytes;
        if (bytes.isEmpty) throw Exception('PDF body kosong');
        PortfolioSession.instance.savePdfBytes(widget.url, bytes);
        debugPrint(
          '[PdfView] download ok: ${bytes.length} bytes, '
          '${sw.elapsedMilliseconds} ms',
        );
      }
      final doc = await PdfDocument.openData(bytes);
      final controller = PdfControllerPinch(document: Future.value(doc));
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      debugPrint('[PdfView] error: $e');
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.toString();
        });
      }
    }
  }

  Future<http.Response> _downloadPdf(String url) async {
    Object? lastError;
    for (int attempt = 0; attempt <= 1; attempt++) {
      try {
        final res = await http
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 60));
        if (res.statusCode != 200) {
          throw Exception('HTTP ${res.statusCode}');
        }
        if (res.bodyBytes.isEmpty) {
          throw Exception('PDF body kosong');
        }
        return res;
      } catch (e) {
        lastError = e;
        if (attempt < 1) {
          debugPrint('[PdfView] retry #1 untuk url=$url (err=$e)');
          await Future.delayed(const Duration(seconds: 2));
        }
      }
    }
    throw lastError ?? Exception('Download gagal');
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text(
                'Memuat PDF...',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      );
    }
    if (_error != null || _controller == null) {
      return Container(
        color: Colors.black26,
        alignment: Alignment.center,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.picture_as_pdf,
                color: Colors.white54,
                size: 64,
              ),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat PDF:\n${_error ?? ''}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _loading = true;
                    _error = null;
                    _controller?.dispose();
                    _controller = null;
                  });
                  _open();
                },
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return PdfViewPinch(
      controller: _controller!,
      backgroundDecoration: const BoxDecoration(color: Colors.black),
    );
  }
}