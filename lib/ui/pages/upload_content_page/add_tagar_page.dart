// import 'package:flutter/material.dart';
// import 'package:gladify/l10n/generated/app_localizations.dart';
// import 'w_a_u_c_p/input_tagar.dart';
// import '../../widgets/button/btn_title_hashtag.dart';
// import '../../widgets/text/app_text_style.dart';

// class AddTagarPage extends StatefulWidget {
//   @override
//   _TagarState createState() => _TagarState();
// }

// class _TagarState extends State<AddTagarPage> {
//   final TextEditingController _textTagarController = TextEditingController();

//   String currentKeyword = "";
//   bool isSearching = false;

//   int get tagCount {
//     return '#'.allMatches(_textTagarController.text).length;
//   }

//   final List<Map<String, dynamic>> hashtagCount = [
//     {"hastag": "#Travel_dulu", "count": "80k"},
//     {"hastag": "#TopTravel", "count": "60k"},
//     {"hastag": "#travel_keluarga", "count": "40k"},
//     {"hastag": "#keluargabahagia", "count": "20k"},
//     {"hastag": "#tiga_sekawan", "count": "10k"},
//     {"hastag": "#Tilang_jalan", "count": "5k"},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _textTagarController.addListener(() {
//       _detectCurrentKeyword();
//       setState(() {});
//     });
//   }

//   @override
//   void dispose() {
//     _textTagarController.dispose();
//     super.dispose();
//   }

//   void _detectCurrentKeyword() {
//     final text = _textTagarController.text;
//     if (text.isEmpty) {
//       currentKeyword = "";
//       isSearching = false;
//       return;
//     }
//     List<String> parts = text.split(" ");
//     String last = parts.last;
//     if (last.startsWith("#")) {
//       currentKeyword = last.replaceFirst("#", "");
//       isSearching = true;
//     } else {
//       currentKeyword = "";
//       isSearching = false;
//     }
//   }

//   void _selectHashtag(String selectedTag) {
//     final text = _textTagarController.text;
//     List<String> parts = text.split(" ");
//     if (parts.isEmpty) return;
//     String last = parts.last;
//     if (last.startsWith("#")) {
//       parts[parts.length - 1] = selectedTag;
//     } else {
//       parts.add(selectedTag);
//     }
//     String newText = parts.join(" ");
//     _textTagarController.text = newText;
//     _textTagarController.selection = TextSelection.collapsed(
//       offset: newText.length,
//     );
//     currentKeyword = "";
//     isSearching = false;
//   }

//   void _addHashtag(String selectedTag) {
//     final currentText = _textTagarController.text.trim();
//     int currentCount = '#'.allMatches(currentText).length;
//     if (currentCount >= 3) return;
//     if (currentText.contains(selectedTag)) return;
//     String newText;
//     if (currentText.isEmpty) {
//       newText = selectedTag;
//     } else {
//       newText = "$currentText $selectedTag";
//     }
//     _textTagarController.text = newText;
//     _textTagarController.selection = TextSelection.collapsed(
//       offset: newText.length,
//     );
//   }

//   void _handleTapHashtag(String tag) {
//     final text = _textTagarController.text;
//     if (text.isEmpty) {
//       _addHashtag(tag);
//       return;
//     }
//     List<String> parts = text.split(" ");
//     String last = parts.last;
//     if (last.startsWith("#")) {
//       _selectHashtag(tag);
//     } else {
//       _addHashtag(tag);
//     }
//   }

//   void _sendHashtage(){
//     final text = _textTagarController.text.trim();
//     if (text.isEmpty) {
//       Navigator.pop(context, []);
//       return;
//     }
//     List<String> hashtags = text.split(" ")
//         .where((tag) => tag.startsWith("#"))
//         .toList();
//     Navigator.pop(context, hashtags);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           AppLocalizations.of(context)!.selHT,
//           style: AppTextStyle.text17bold,
//         ),
//       ),
//       body: Column(
//         children: [
//           InputTagar(
//             controller: _textTagarController,
//             hintText: AppLocalizations.of(context)!.hashTags,
//             tagarCount: '$tagCount/3',
//             text: AppLocalizations.of(context)!.use,
//             isEmpty: _textTagarController.text.trim().isEmpty,
//             onPressed: () => _sendHashtage(),
//           ),
//           SizedBox(height: 40),
//           Text(
//             isSearching
//                 ? AppLocalizations.of(context)!.recommended
//                 : AppLocalizations.of(context)!.moPopHt,
//             style: AppTextStyle.text15bold,
//           ),
//           SizedBox(height: 20),
//           _buildHashtag()
//         ],
//       ),
//     );
//   }

//   Widget _buildHashtag() {
//     List<Map<String, dynamic>> filteredList;
//     if (isSearching) {
//       filteredList = hashtagCount.where((item) {
//         final tag = item["hastag"].toLowerCase();
//         return tag.startsWith("#${currentKeyword.toLowerCase()}");
//       }).toList();
//     } else {
//       filteredList = hashtagCount;
//     }

//     return Expanded(
//       child: ListView.builder(
//         itemCount: filteredList.length,
//         itemBuilder: (context, index) {
//           final item = filteredList[index];
//           return Container(
//             margin: EdgeInsets.symmetric(horizontal: 20),
//             child: BtnTitleHashtag(
//               onPressed: () {
//                 _handleTapHashtag(item["hastag"]);
//               },
//               child: Row(
//                 children: [
//                   Text(item["hastag"], style: AppTextStyle.text15),
//                   Spacer(),
//                   Text(item["count"], style: AppTextStyle.text15gray),
//                   SizedBox(width: 5),
//                   Text(
//                     AppLocalizations.of(context)!.used,
//                     style: AppTextStyle.text15gray,
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }









import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'w_a_u_c_p/input_tagar.dart';
import '../../widgets/button/btn_title_hashtag.dart';
import '../../widgets/text/app_text_style.dart';
import '../../../services/hashtags/hashtags_service.dart';

class AddTagarPage extends StatefulWidget {
  final List<HashtagItem>? initialHashtags;
  const AddTagarPage({super.key, this.initialHashtags});

  @override
  State<AddTagarPage> createState() => _TagarState();
}

class _TagarState extends State<AddTagarPage> {
  final TextEditingController _textTagarController = TextEditingController();
  final HashtagsService _hashtagsService = HashtagsService();
  List<HashtagItem> _allHashtags = [];
  List<HashtagItem>? _searchResults;
  Timer? _debounce;
  int _searchRequestId = 0;
  String currentKeyword = "";
  bool isSearching = false;
  bool _isLoading = true;
  bool _isSearchLoading = false;
  int get tagCount => '#'.allMatches(_textTagarController.text).length;

  @override
  void initState() {
    super.initState();
    _textTagarController.addListener(_onTextChanged);
    if (widget.initialHashtags != null) {
      _allHashtags = widget.initialHashtags!;
      _isLoading = false;
    } else {
      _loadPopularHashtags();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _textTagarController.removeListener(_onTextChanged);
    _textTagarController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    _detectCurrentKeyword();
    _scheduleSearch();
    setState(() {});
  }

  Future<void> _loadPopularHashtags() async {
    final result = await _hashtagsService.fetchHashtags(limit: 20);
    if (!mounted) return;
    setState(() {
      _allHashtags = result;
      _isLoading = false;
    });
  }

  void _detectCurrentKeyword() {
    final text = _textTagarController.text;
    if (text.isEmpty) {
      currentKeyword = "";
      isSearching = false;
      _searchResults = null;
      return;
    }
    final parts = text.split(" ");
    final last = parts.last;
    if (last.startsWith("#")) {
      currentKeyword = last.replaceFirst("#", "");
      isSearching = true;
    } else {
      currentKeyword = "";
      isSearching = false;
      _searchResults = null;
    }
  }

  void _scheduleSearch() {
    _debounce?.cancel();
    if (!isSearching || currentKeyword.isEmpty) {
      if (_searchResults != null) {
        _searchResults = null;
        if (mounted) setState(() {});
      }
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _performSearch(currentKeyword);
    });
  }

  Future<void> _performSearch(String keyword) async {
    final requestId = ++_searchRequestId;
    if (mounted) {
      setState(() {
        _isSearchLoading = true;
      });
    }
    final results = await _hashtagsService.fetchHashtags(
      q: keyword,
      limit: 20,
    );
    if (requestId != _searchRequestId) return;
    if (!mounted) return;
    setState(() {
      _searchResults = results;
      _isSearchLoading = false;
    });
  }

  void _selectHashtag(String selectedTag) {
    final text = _textTagarController.text;
    final parts = text.split(" ");
    if (parts.isEmpty) return;
    final last = parts.last;
    if (last.startsWith("#")) {
      parts[parts.length - 1] = selectedTag;
    } else {
      parts.add(selectedTag);
    }
    final newText = parts.join(" ");
    _textTagarController.text = newText;
    _textTagarController.selection = TextSelection.collapsed(offset: newText.length);
    currentKeyword = "";
    isSearching = false;
  }

  void _addHashtag(String selectedTag) {
    final currentText = _textTagarController.text.trim();
    final currentCount = '#'.allMatches(currentText).length;
    if (currentCount >= 3) return;
    if (currentText.contains(selectedTag)) return;
    final String newText;
    if (currentText.isEmpty) {
      newText = selectedTag;
    } else {
      newText = "$currentText $selectedTag";
    }
    _textTagarController.text = newText;
    _textTagarController.selection = TextSelection.collapsed(offset: newText.length);
  }

  void _handleTapHashtag(String tag) {
    final text = _textTagarController.text;
    if (text.isEmpty) {
      _addHashtag(tag);
      return;
    }
    final parts = text.split(" ");
    final last = parts.last;
    if (last.startsWith("#")) {
      _selectHashtag(tag);
    } else {
      _addHashtag(tag);
    }
  }

  void _sendHashtage() {
    final text = _textTagarController.text.trim();
    if (text.isEmpty) {
      Navigator.pop(context, <String>[]);
      return;
    }
    final hashtags = text.split(" ").where((tag) => tag.startsWith("#")).toList();
    Navigator.pop(context, hashtags);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.selHT, style: AppTextStyle.text17bold),
      ),
      body: Column(
        children: [
          InputTagar(
            controller: _textTagarController,
            hintText: AppLocalizations.of(context)!.hashTags,
            tagarCount: '$tagCount/3',
            text: AppLocalizations.of(context)!.use,
            isEmpty: _textTagarController.text.trim().isEmpty,
            onPressed: _sendHashtage,
          ),
          const SizedBox(height: 40),
          Text(
            isSearching
                ? AppLocalizations.of(context)!.recommended
                : AppLocalizations.of(context)!.moPopHt,
            style: AppTextStyle.text15bold,
          ),
          const SizedBox(height: 20),
          _buildHashtag(),
        ],
      ),
    );
  }

  List<HashtagItem> _filteredList() {
    if (!isSearching) return _allHashtags;
    final keywordLower = currentKeyword.toLowerCase();
    final source = _searchResults;
    if (source != null && source.isNotEmpty) {
      return source.where((item) => item.tag.toLowerCase().startsWith(keywordLower)).toList();
    }
    return _allHashtags.where((item) => item.tag.toLowerCase().startsWith(keywordLower)).toList();
  }

  Widget _buildHashtag() {
    if (_isLoading) {
      return const Expanded(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final filteredList = _filteredList();
    if (filteredList.isEmpty) {
      return Expanded(
        child: Center(
          child: Text('Tidak ada tagar yang mirip', style: AppTextStyle.text15gray),
        ),
      );
    }

    return Expanded(
      child: ListView.builder(
        itemCount: filteredList.length,
        itemBuilder: (context, index) {
          final item = filteredList[index];
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: BtnTitleHashtag(
              onPressed: () => _handleTapHashtag(item.displayTag),
              child: Row(
                children: [
                  Text(item.displayTag, style: AppTextStyle.text15),
                  const Spacer(),
                  Text(item.formattedUsage, style: AppTextStyle.text15gray),
                  const SizedBox(width: 5),
                  Text(AppLocalizations.of(context)!.used, style: AppTextStyle.text15gray),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}