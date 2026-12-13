// import 'package:flutter/material.dart';
// import 'dart:io';
// import 'dart:typed_data';
// import 'dart:ui' as ui;
// import 'package:gladify/l10n/generated/app_localizations.dart';
// import 'dart:convert';
// import 'package:flutter/services.dart';
// import 'package:pdf_render_maintained/pdf_render_maintained.dart';
// import 'package:file_picker/file_picker.dart';
// import 'w_a_p_p/btn_dropdown.dart';
// import '../../widgets/text/app_text_style.dart';
// import '../../widgets/box/elegant_container.dart';
// import '../../widgets/widget_lain/line_space.dart';
// import '../../widgets/button/btn_icon.dart';
// import '../../widgets/button/btn_primary.dart';
// import '../../widgets/box_input/input_description.dart';

// class AddPortfolioPage extends StatefulWidget{
//   @override
//   _AddPortfolioState createState() => _AddPortfolioState();
// }

// class _AddPortfolioState extends State<AddPortfolioPage>{
//   TextEditingController _descriptionController = TextEditingController();
//   File? selectedFile;
//   String? fileName;
//   Uint8List? pdfThumbnail;
//   bool isExpanded = false;
//   String? selectedExperience;
//   List<String> experience = [];

//   Future<void> pickDocument() async {
//     FilePickerResult? result = await FilePicker.platform.pickFiles(
//       type: FileType.custom,
//       allowedExtensions: ['pdf'],
//       allowMultiple: false,
//     );
//     if (result != null) {
//       final path = result.files.single.path!;
//       setState(() {
//         selectedFile = File(path);
//         fileName = result.files.single.name;
//         pdfThumbnail = null;
//       });
//       await generatePdfThumbnail(path);
//     }
//   }

//   Future<void> generatePdfThumbnail(String path) async {
//     final doc = await PdfDocument.openFile(path);
//     final page = await doc.getPage(1);
//     final pageImage = await page.render(
//       width: page.width.toInt(),
//       height: page.height.toInt(),
//     );
//     final img = await pageImage.createImageIfNotAvailable();
//     final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
//     setState(() {
//       pdfThumbnail = byteData!.buffer.asUint8List();
//     });
//   }

//   Future<void> loadExperienceOptions() async {
//     final String response = await rootBundle.loadString(
//       'images/experience.json',
//     );
//     final Map<String, dynamic> data = json.decode(response);
//     setState(() {
//       experience = List<String>.from(data['experiences']);
//     });
//   }

//   @override
//   void initState() {
//     super.initState();
//     loadExperienceOptions();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(AppLocalizations.of(context)!.addPort, style: AppTextStyle.text17bold),
//       ),
//       body: Container(
//         padding: EdgeInsets.symmetric(horizontal: 20),
//         width: double.infinity,
//         child: Column(
//           children: [
//             ElegantContainer(
//               children: [
//                 Row(
//                   children: [
//                     selectedFile == null
//                         ? const Icon(Icons.picture_as_pdf, color: Colors.grey)
//                         : (pdfThumbnail != null
//                             ? ClipRRect(
//                               borderRadius: BorderRadius.circular(10),
//                                 child: Image.memory(
//                                   pdfThumbnail!,
//                                   width: 50,
//                                   height: 50,
//                                   fit: BoxFit.cover,
//                                 )
//                               )
//                             : const SizedBox(
//                                 width: 50,
//                                 height: 50,
//                                 child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
//                               )),
//                     const SizedBox(width: 7),
//                     Expanded(
//                       child: Text(
//                         fileName ?? AppLocalizations.of(context)!.selDoc,
//                         style: AppTextStyle.text15
//                       )
//                     ),
//                     LineSpace(height: 25),
//                     const SizedBox(width: 10),
//                     BtnIcon(
//                       onPressed: pickDocument,
//                       icon: Icons.add,
//                       backgroundColor: Colors.pinkAccent,
//                     )
//                   ],
//                 )
//               ]
//             ),
//             const SizedBox(height: 20),
//             BtnDropDown(
//               onPressed: () => setState(() {
//                 isExpanded = !isExpanded;
//               }),
//               label: selectedExperience ?? AppLocalizations.of(context)!.exp,
//               icon: isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
//               isOpen: isExpanded,
//               items: experience,
//               onItemSelect: (item) {
//                 setState(() {
//                   selectedExperience = item;
//                   isExpanded = false;
//                 });
//               },
//               constraints: const BoxConstraints(maxHeight: 200),
//             ),
//             const SizedBox(height: 20),
//             InputDescription(
//               hintText: AppLocalizations.of(context)!.portDesc,
//               controller: _descriptionController,
//               maxLength: 500,
//               minLines: 5,
//               maxLines: 5,
//               showCounter: true,
//             ),
//             const SizedBox(height: 20),
//             BtnPrimary(
//               text: AppLocalizations.of(context)!.upload,
//               onPressed: () {}
//             )
//           ],
//         ),
//       )
//     );
//   }
// }








import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdfx/pdfx.dart';
import 'w_a_p_p/btn_dropdown.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/box/elegant_container.dart';
import '../../widgets/widget_lain/line_space.dart';
import '../../widgets/button/btn_icon.dart';
import '../../widgets/button/btn_primary.dart';
import '../../widgets/box_input/input_description.dart';
import '../../../services/upload/portfolio_notifier.dart';

class AddPortfolioPage extends StatefulWidget {
  @override
  _AddPortfolioState createState() => _AddPortfolioState();
}

class _AddPortfolioState extends State<AddPortfolioPage> {
  final TextEditingController _descriptionController = TextEditingController();
  File? selectedFile;
  String? fileName;
  Uint8List? pdfThumbnail;
  File? _thumbnailFile; // file thumbnail (png) untuk diupload

  bool isExpanded = false;
  String? selectedExperience;
  List<String> experience = [];
  bool _isUploading = false;

  Future<void> pickDocument() async {
    if (_isUploading) return;
    FilePickerResult? result;
    try {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );
    } catch (e) {
      debugPrint('PICK DOCUMENT ERROR: $e');
      if (mounted) _showSnackBar('Gagal membuka file picker.');
      return;
    }
    if (result == null) return;
    final picked = result.files.single;
    final path = picked.path;
    if (path == null || path.isEmpty) {
      if (mounted) _showSnackBar('File tidak valid.');
      return;
    }
    if (!mounted) return;
    setState(() {
      selectedFile = File(path);
      fileName = picked.name;
      pdfThumbnail = null;
      _thumbnailFile = null;
    });
    // Generate thumbnail di background.
    await _generateThumbnail(File(path));
  }

  Future<void> _generateThumbnail(File pdfFile) async {
    PdfDocument? document;
    PdfPage? page;
    try {
      document = await PdfDocument.openFile(pdfFile.path);
      if (document.pagesCount == 0) {
        throw Exception('PDF kosong.');
      }
      page = await document.getPage(1);
      const targetWidth = 400.0;
      final aspect = page.height / page.width;
      final renderHeight = (targetWidth * aspect).roundToDouble();
      final pageImage = await page.render(
        width: targetWidth,
        height: renderHeight,
        format: PdfPageImageFormat.png,
        backgroundColor: '#FFFFFF',
      );
      if (pageImage == null) {
        throw Exception('Render thumbnail gagal.');
      }
      final bytes = pageImage.bytes;

      // Simpan ke file sementara untuk diupload sebagai PHOTO.
      final tmpDir = Directory.systemTemp;
      final thumbFile = File(
        '${tmpDir.path}/portfolio_thumb_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await thumbFile.writeAsBytes(bytes, flush: true);

      if (!mounted) return;
      setState(() {
        pdfThumbnail = bytes;
        _thumbnailFile = thumbFile;
      });
    } catch (e) {
      debugPrint('GENERATE THUMBNAIL ERROR: $e');
      // Biarkan tanpa thumbnail (opsional).
    } finally {
      await page?.close();
      await document?.close();
    }
  }

  Future<void> loadExperienceOptions() async {
    final String response =
        await rootBundle.loadString('images/experience.json');
    final Map<String, dynamic> data = json.decode(response);
    setState(() {
      experience = List<String>.from(data['experiences']);
    });
  }

  @override
  void initState() {
    super.initState();
    loadExperienceOptions();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleUpload() async {
    if (_isUploading) return;
    final l10n = AppLocalizations.of(context)!;
    if (selectedFile == null) {
      _showSnackBar(l10n.selDoc);
      return;
    }
    final jobTitle = (selectedExperience ?? '').trim();
    if (jobTitle.isEmpty) {
      _showSnackBar(l10n.exp);
      return;
    }
    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      _showSnackBar(l10n.portDesc);
      return;
    }
    if (jobTitle.length > 100) {
      _showSnackBar('Job title maksimal 100 karakter.');
      return;
    }
    if (description.length > 500) {
      _showSnackBar('Deskripsi maksimal 500 karakter.');
      return;
    }

    final fileToUpload = selectedFile!;
    final thumbToUpload = _thumbnailFile;

    setState(() => _isUploading = true);

    unawaited(
      PortfolioNotifier.startPortfolioUpload(
        file: fileToUpload,
        jobTitle: jobTitle,
        description: description,
        thumbnailFile: thumbToUpload,
        onComplete: (success, data, error) {
          debugPrint(
            'PORTFOLIO UPLOAD COMPLETE: success=$success, '
            'error=$error, data=$data',
          );
        },
      ),
    );

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addPort, style: AppTextStyle.text17bold),
      ),
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 20),
        width: double.infinity,
        child: Column(
          children: [
            ElegantContainer(
              children: [
                Row(
                  children: [
                    // Kotak thumbnail: pakai thumbnail PDF jika tersedia.
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: pdfThumbnail != null
                          ? Image.memory(
                              pdfThumbnail!,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                            )
                          : Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              color: Colors.black26,
                              child: Icon(
                                Icons.picture_as_pdf,
                                color: selectedFile == null
                                    ? Colors.grey
                                    : Colors.redAccent,
                              ),
                            ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        fileName ?? l10n.selDoc,
                        style: AppTextStyle.text15,
                      ),
                    ),
                    LineSpace(height: 25),
                    const SizedBox(width: 10),
                    BtnIcon(
                      onPressed: _isUploading ? () {} : pickDocument,
                      icon: Icons.add,
                      backgroundColor: Colors.pinkAccent,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            BtnDropDown(
              onPressed: _isUploading
                  ? () {}
                  : () => setState(() {
                        isExpanded = !isExpanded;
                      }),
              label: selectedExperience ?? l10n.exp,
              icon: isExpanded
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down,
              isOpen: isExpanded,
              items: experience,
              onItemSelect: (item) {
                setState(() {
                  selectedExperience = item;
                  isExpanded = false;
                });
              },
              constraints: const BoxConstraints(maxHeight: 200),
            ),
            const SizedBox(height: 20),
            InputDescription(
              hintText: l10n.portDesc,
              controller: _descriptionController,
              maxLength: 500,
              minLines: 5,
              maxLines: 5,
              showCounter: true,
            ),
            const SizedBox(height: 20),
            BtnPrimary(
              text: l10n.upload,
              onPressed: _handleUpload,
            ),
          ],
        ),
      ),
    );
  }
}