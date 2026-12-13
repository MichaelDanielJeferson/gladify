// import 'dart:ui';
// import 'package:gladify/l10n/generated/app_localizations.dart';
// import 'package:flutter/material.dart';
// import '../../../services/comments/comments_service.dart';
// import '../../../services/comments/comments_session.dart';
// import '../../../services/comments/replies_service.dart';
// import '../../../services/user_config/sessions_service.dart';
// import '../text/app_text_style.dart';
// import 'widget_profile.dart';
// import '../button/btn_icon.dart';
// import '../button/btn_replay_like.dart';
// import '../box_input/custom_chat_comment.dart';
// import '../widget_lain/animation.dart';

// class CommentSheet extends StatelessWidget {
//   final String videoId;
//   final int initialCommentCount;
//   final String imageUrl;
//   final String userName;
//   final String comentar;
//   final VoidCallback onPressed;
//   final IconData icon;
//   final Function(int index)? onReplayButton;
//   final Function(int index, bool isLiked)? onLikeButton;
//   final ValueChanged<int>? onCommentCountChanged;

//   const CommentSheet({
//     super.key,
//     required this.videoId,
//     required this.initialCommentCount,
//     required this.imageUrl,
//     required this.userName,
//     required this.comentar,
//     required this.onPressed,
//     required this.icon,
//     this.onReplayButton,
//     this.onLikeButton,
//     this.onCommentCountChanged,
//   });

//   static Future<void> show(
//     BuildContext context, {
//     required String videoId,
//     required int initialCommentCount,
//     required String imageUrl,
//     required String userName,
//     required String comentar,
//     required VoidCallback onPressed,
//     required IconData icon,
//     Function(int index)? onReplayButton,
//     Function(int index, bool isLiked)? onLikeButton,
//     ValueChanged<int>? onCommentCountChanged,
//   }) {
//     return showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) => CommentSheet(
//         videoId: videoId,
//         initialCommentCount: initialCommentCount,
//         imageUrl: imageUrl,
//         userName: userName,
//         comentar: comentar,
//         onPressed: onPressed,
//         icon: icon,
//         onReplayButton: onReplayButton,
//         onLikeButton: onLikeButton,
//         onCommentCountChanged: onCommentCountChanged,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return _CommentSheetBody(
//       videoId: videoId,
//       initialCommentCount: initialCommentCount,
//       imageUrl: imageUrl,
//       userName: userName,
//       comentar: comentar,
//       onPressed: onPressed,
//       icon: icon,
//       onReplayButton: onReplayButton,
//       onLikeButton: onLikeButton,
//       onCommentCountChanged: onCommentCountChanged,
//     );
//   }
// }

// class _CommentSheetBody extends StatefulWidget {
//   final String videoId;
//   final int initialCommentCount;
//   final String imageUrl;
//   final String userName;
//   final String comentar;
//   final VoidCallback onPressed;
//   final IconData icon;
//   final Function(int index)? onReplayButton;
//   final Function(int index, bool isLiked)? onLikeButton;
//   final ValueChanged<int>? onCommentCountChanged;

//   const _CommentSheetBody({
//     required this.videoId,
//     required this.initialCommentCount,
//     required this.imageUrl,
//     required this.userName,
//     required this.comentar,
//     required this.onPressed,
//     required this.icon,
//     this.onReplayButton,
//     this.onLikeButton,
//     this.onCommentCountChanged,
//   });

//   @override
//   State<_CommentSheetBody> createState() => _CommentSheetState();
// }

// class _CommentSheetState extends State<_CommentSheetBody> {
//   final CommentsService _commentsService = CommentsService();
//   final RepliesService _repliesService = RepliesService();
//   final SessionService _sessionService = SessionService();
//   final TextEditingController commentController = TextEditingController();
//   final FocusNode commentFocusNode = FocusNode();
//   final List<CommentModel> comments = [];
//   final Map<String, List<CommentModel>> repliesByComment = {};
//   final Map<String, bool> loadingReplies = {};
//   final Set<String> loadedReplies = {};
//   final Set<String> likedIds = {};
//   final Map<String, int> likeCountOverrides = {};
//   final Set<String> likedReplyIds = {};
//   final Map<String, int> replyLikeCountOverrides = {};
//   final Set<String> expandedIds = {};
//   String? replyToCommentId;
//   String? replyToUsername;
//   int currentPage = 1;
//   int totalPages = 1;
//   bool isLoading = false;
//   bool isLoadingMore = false;
//   bool isSending = false;
//   String? error;

//   // Satu-satunya sumber angka header.
//   // Inisialisasi dari commentCount pemanggil.
//   // Hanya naik +1 saat user kirim komentar/reply dari sheet ini.
//   late int _commentCount;

//   @override
//   void initState() {
//     super.initState();
//     _commentCount = widget.initialCommentCount;
//     commentFocusNode.addListener(() {
//       if (!commentFocusNode.hasFocus) {
//         setState(() {
//           replyToCommentId = null;
//           replyToUsername = null;
//         });
//       }
//     });
//     _loadComments();
//   }

//   @override
//   void dispose() {
//     commentController.dispose();
//     commentFocusNode.dispose();
//     super.dispose();
//   }

//   Future<void> _loadComments({bool refresh = false}) async {
//     if (isLoading || isLoadingMore) return;
//     if (!refresh && currentPage > totalPages && currentPage > 1) return;

//     if (!refresh &&
//         currentPage == 1 &&
//         CommentsSession.instance.isCached(widget.videoId)) {
//       final cached = CommentsSession.instance.get(widget.videoId)!;
//       setState(() {
//         comments
//           ..clear()
//           ..addAll(cached.comments);
//         currentPage = cached.page;
//         totalPages = cached.totalPages;
//         isLoading = false;
//         error = null;
//       });
//       return;
//     }

//     setState(() {
//       if (refresh) {
//         currentPage = 1;
//         totalPages = 1;
//         comments.clear();
//         repliesByComment.clear();
//         loadedReplies.clear();
//       }
//       isLoading = true;
//       error = null;
//     });

//     try {
//       final loggedIn = await _sessionService.isLoggedIn();
//       if (!loggedIn) throw CommentsLoginRequiredException();
//       final result = await _commentsService.getComments(
//         videoId: widget.videoId,
//         page: currentPage,
//         limit: 20,
//         forceRefresh: refresh,
//       );
//       if (!mounted) return;
//       setState(() {
//         comments.addAll(result.comments);
//         currentPage = result.meta.page;
//         totalPages = result.meta.totalPages;
//         isLoading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         isLoading = false;
//         error = e.toString();
//       });
//     }
//   }

//   Future<void> _loadReplies(String commentId, {bool force = false}) async {
//     if (loadingReplies[commentId] == true) return;
//     if (!force && loadedReplies.contains(commentId)) return;
//     if (!force) {
//       final cached = CommentsSession.instance.getReplies(commentId);
//       if (cached != null) {
//         setState(() {
//           repliesByComment[commentId] = cached;
//           loadedReplies.add(commentId);
//         });
//         return;
//       }
//     }

//     setState(() => loadingReplies[commentId] = true);
//     try {
//       final result = await _repliesService.getReplies(
//         commentId: commentId,
//         page: 1,
//         limit: 20,
//       );
//       if (!mounted) return;
//       setState(() {
//         repliesByComment[commentId] = result.replies;
//         loadedReplies.add(commentId);
//         loadingReplies[commentId] = false;
//       });
//       CommentsSession.instance.saveReplies(
//         commentId: commentId,
//         replies: result.replies,
//       );
//     } catch (e) {
//       if (!mounted) return;
//       setState(() => loadingReplies[commentId] = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.toString())),
//       );
//     }
//   }

//   void focusCommentInput() {
//     Future.delayed(const Duration(milliseconds: 200), () {
//       if (!mounted) return;
//       FocusScope.of(context).requestFocus(commentFocusNode);
//     });
//   }

//   Future<void> sendComment() async {
//     final text = commentController.text.trim();
//     if (text.isEmpty || isSending) return;
//     final targetCommentId = replyToCommentId;
//     setState(() => isSending = true);
//     try {
//       if (targetCommentId != null) {
//         final newReply = await _repliesService.postReply(
//           commentId: targetCommentId,
//           text: text,
//         );
//         if (!mounted) return;
//         setState(() {
//           repliesByComment
//               .putIfAbsent(targetCommentId, () => <CommentModel>[])
//               .add(newReply);
//           loadedReplies.add(targetCommentId);
//           expandedIds.add(targetCommentId);
//           isSending = false;
//           replyToCommentId = null;
//           replyToUsername = null;
//           _commentCount++;
//         });
//         CommentsSession.instance.insertReply(
//           commentId: targetCommentId,
//           reply: newReply,
//         );
//         widget.onCommentCountChanged?.call(1);
//       } else {
//         final newComment = await _commentsService.postComment(
//           videoId: widget.videoId,
//           text: text,
//         );
//         if (!mounted) return;
//         setState(() {
//           comments.insert(0, newComment);
//           isSending = false;
//           _commentCount++;
//         });
//         widget.onCommentCountChanged?.call(1);
//       }
//       commentController.clear();
//       commentFocusNode.unfocus();
//     } catch (e) {
//       if (!mounted) return;
//       setState(() => isSending = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.toString())),
//       );
//     }
//   }

//   void _toggleLike(CommentModel c, int index) {
//     setState(() {
//       final liked = likedIds.contains(c.id);
//       if (liked) {
//         likedIds.remove(c.id);
//         likeCountOverrides[c.id] =
//             ((likeCountOverrides[c.id] ?? c.likeCount) - 1).clamp(0, 1 << 31);
//       } else {
//         likedIds.add(c.id);
//         likeCountOverrides[c.id] = (likeCountOverrides[c.id] ?? c.likeCount) + 1;
//       }
//     });
//     widget.onLikeButton?.call(index, likedIds.contains(c.id));
//   }

//   int _likeCountOf(CommentModel c) => likeCountOverrides[c.id] ?? c.likeCount;
//   bool _isLiked(CommentModel c) => likedIds.contains(c.id);

//   void _toggleReplyLike(CommentModel r) {
//     setState(() {
//       final liked = likedReplyIds.contains(r.id);
//       if (liked) {
//         likedReplyIds.remove(r.id);
//         replyLikeCountOverrides[r.id] =
//             ((replyLikeCountOverrides[r.id] ?? r.likeCount) - 1)
//                 .clamp(0, 1 << 31);
//       } else {
//         likedReplyIds.add(r.id);
//         replyLikeCountOverrides[r.id] =
//             (replyLikeCountOverrides[r.id] ?? r.likeCount) + 1;
//       }
//     });
//   }

//   int _replyLikeCountOf(CommentModel r) =>
//       replyLikeCountOverrides[r.id] ?? r.likeCount;
//   bool _isReplyLiked(CommentModel r) => likedReplyIds.contains(r.id);

//   @override
//   Widget build(BuildContext context) {
//     return DraggableScrollableSheet(
//       expand: false,
//       initialChildSize: 0.6,
//       maxChildSize: 0.9,
//       minChildSize: 0.4,
//       builder: (context, scrollController) {
//         return ClipRRect(
//           borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//           child: BackdropFilter(
//             filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
//             child: Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.3),
//                 borderRadius:
//                     const BorderRadius.vertical(top: Radius.circular(20)),
//               ),
//               child: Column(
//                 children: [
//                   Container(
//                     width: 40,
//                     height: 4,
//                     margin: const EdgeInsets.only(bottom: 15),
//                     decoration: BoxDecoration(
//                       color: Colors.grey,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                   ),
//                   Text(
//                     "$_commentCount ${AppLocalizations.of(context)!.comm}",
//                     style: AppTextStyle.text14,
//                   ),
//                   const SizedBox(height: 5),
//                   Expanded(child: _buildList(scrollController)),
//                   _buildInput(),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildList(ScrollController scrollController) {
//     if (isLoading && comments.isEmpty) {
//       return const Center(
//         child: CircularProgressIndicator(color: Colors.white),
//       );
//     }
//     if (error != null && comments.isEmpty) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Icon(Icons.error_outline, color: Colors.white, size: 40),
//               const SizedBox(height: 12),
//               Text(
//                 error!,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(color: Colors.white),
//               ),
//               const SizedBox(height: 12),
//               ElevatedButton(
//                 onPressed: () => _loadComments(refresh: true),
//                 child: const Text('Coba Lagi'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//     if (comments.isEmpty) {
//       return const Center(
//         child: Text(
//           'Belum ada komentar. Jadilah yang pertama!',
//           style: TextStyle(color: Colors.white70),
//         ),
//       );
//     }

//     return NotificationListener<ScrollNotification>(
//       onNotification: (notif) {
//         if (notif.metrics.pixels >= notif.metrics.maxScrollExtent - 200 &&
//             !isLoadingMore &&
//             currentPage < totalPages) {
//           isLoadingMore = true;
//           _loadComments().whenComplete(() {
//             if (mounted) setState(() => isLoadingMore = false);
//           });
//         }
//         return false;
//       },
//       child: ListView.builder(
//         controller: scrollController,
//         itemCount: comments.length + (isLoadingMore ? 1 : 0),
//         itemBuilder: (context, index) {
//           if (index >= comments.length) {
//             return const Padding(
//               padding: EdgeInsets.all(12),
//               child: Center(
//                 child: CircularProgressIndicator(color: Colors.white),
//               ),
//             );
//           }
//           final c = comments[index];
//           return _buildCommentItem(c, index);
//         },
//       ),
//     );
//   }

//   Widget _buildCommentItem(CommentModel c, int index) {
//     final isExpanded = expandedIds.contains(c.id);
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               WidgetProfile(imageUrl: c.author.photoUrl, size: 38),
//               const SizedBox(width: 10),
//               Flexible(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(c.author.username, style: AppTextStyle.text12bold),
//                     const SizedBox(height: 4),
//                     Text(c.text, style: AppTextStyle.text15),
//                     const SizedBox(height: 6),
//                     BtnReplayLike(
//                       isLiked: _isLiked(c),
//                       likeCount: _likeCountOf(c),
//                       icon: Icons.keyboard_arrow_down,
//                       onLeastPressed: () {
//                         final willExpand = !isExpanded;
//                         setState(() {
//                           if (willExpand) {
//                             expandedIds.add(c.id);
//                           } else {
//                             expandedIds.remove(c.id);
//                           }
//                         });
//                         if (willExpand) _loadReplies(c.id);
//                       },
//                       onReplyButton: () {
//                         setState(() {
//                           replyToCommentId = c.id;
//                           replyToUsername = c.author.username;
//                           expandedIds.add(c.id);
//                         });
//                         _loadReplies(c.id);
//                         commentFocusNode.unfocus();
//                         focusCommentInput();
//                         widget.onReplayButton?.call(index);
//                       },
//                       onLikeButton: () => _toggleLike(c, index),
//                     ),
//                     _buildRepliesSection(c, index),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildRepliesSection(CommentModel c, int index) {
//     final isExpanded = expandedIds.contains(c.id);
//     final isLoadingReply = loadingReplies[c.id] == true;
//     final replies = repliesByComment[c.id] ?? const <CommentModel>[];
//     return animatedItem(
//       isOpen: isExpanded,
//       child: Container(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: isExpanded
//             ? Column(
//                 children: [
//                   if (isLoadingReply)
//                     const Padding(
//                       padding: EdgeInsets.symmetric(vertical: 10),
//                       child: Center(
//                         child: SizedBox(
//                           width: 20,
//                           height: 20,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     )
//                   else if (replies.isEmpty)
//                     Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 10),
//                       child: Text(
//                         'Belum ada balasan.',
//                         style: AppTextStyle.text12bold,
//                       ),
//                     )
//                   else
//                     for (final reply in replies)
//                       Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 8),
//                         child: Row(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             WidgetProfile(
//                               imageUrl: reply.author.photoUrl,
//                               size: 30,
//                             ),
//                             const SizedBox(width: 8),
//                             Flexible(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     reply.author.username,
//                                     style: AppTextStyle.text12bold,
//                                   ),
//                                   const SizedBox(height: 2),
//                                   Text(
//                                     reply.text,
//                                     style: AppTextStyle.text14,
//                                   ),
//                                   const SizedBox(height: 4),
//                                   GestureDetector(
//                                     onTap: () => _toggleReplyLike(reply),
//                                     child: Row(
//                                       mainAxisSize: MainAxisSize.min,
//                                       children: [
//                                         Icon(
//                                           _isReplyLiked(reply)
//                                               ? Icons.favorite
//                                               : Icons.favorite_border,
//                                           size: 14,
//                                           color: _isReplyLiked(reply)
//                                               ? Colors.pinkAccent
//                                               : Colors.white70,
//                                         ),
//                                         const SizedBox(width: 4),
//                                         Text(
//                                           '${_replyLikeCountOf(reply)}',
//                                           style: AppTextStyle.text12bold,
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                 ],
//               )
//             : const SizedBox.shrink(),
//       ),
//     );
//   }

//   Widget _buildInput() {
//     return AnimatedPadding(
//       duration: const Duration(milliseconds: 250),
//       curve: Curves.easeOut,
//       padding: EdgeInsets.only(
//         bottom: MediaQuery.of(context).viewInsets.bottom,
//       ),
//       child: SafeArea(
//         top: false,
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             Expanded(
//               child: ChatComment(
//                 controller: commentController,
//                 focusNode: commentFocusNode,
//               ),
//             ),
//             ValueListenableBuilder<TextEditingValue>(
//               valueListenable: commentController,
//               builder: (context, value, child) {
//                 if (value.text.trim().isEmpty) {
//                   return const SizedBox();
//                 }
//                 return Row(
//                   children: [
//                     const SizedBox(width: 8),
//                     BtnIcon(
//                       onPressed: isSending ? () {} : sendComment,
//                       icon: widget.icon,
//                       backgroundColor: Colors.pinkAccent,
//                       padding: const EdgeInsets.all(7),
//                     ),
//                   ],
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }







import 'dart:ui';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import '../../../services/comments/comments_service.dart';
import '../../../services/comments/comments_session.dart';
import '../../../services/comments/like_or_unlike_service.dart';
import '../../../services/comments/replies_service.dart';
import '../../../services/user_config/sessions_service.dart';
import '../text/app_text_style.dart';
import 'widget_profile.dart';
import '../button/btn_icon.dart';
import '../button/btn_replay_like.dart';
import '../box_input/custom_chat_comment.dart';
import '../widget_lain/animation.dart';

class CommentSheet extends StatelessWidget {
  final String videoId;
  final int initialCommentCount;
  final String imageUrl;
  final String userName;
  final String comentar;
  final VoidCallback onPressed;
  final IconData icon;
  final Function(int index)? onReplayButton;
  final Function(int index, bool isLiked)? onLikeButton;
  final ValueChanged<int>? onCommentCountChanged;

  const CommentSheet({
    super.key,
    required this.videoId,
    required this.initialCommentCount,
    required this.imageUrl,
    required this.userName,
    required this.comentar,
    required this.onPressed,
    required this.icon,
    this.onReplayButton,
    this.onLikeButton,
    this.onCommentCountChanged,
  });

  static Future<void> show(
    BuildContext context, {
    required String videoId,
    required int initialCommentCount,
    required String imageUrl,
    required String userName,
    required String comentar,
    required VoidCallback onPressed,
    required IconData icon,
    Function(int index)? onReplayButton,
    Function(int index, bool isLiked)? onLikeButton,
    ValueChanged<int>? onCommentCountChanged,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CommentSheet(
        videoId: videoId,
        initialCommentCount: initialCommentCount,
        imageUrl: imageUrl,
        userName: userName,
        comentar: comentar,
        onPressed: onPressed,
        icon: icon,
        onReplayButton: onReplayButton,
        onLikeButton: onLikeButton,
        onCommentCountChanged: onCommentCountChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _CommentSheetBody(
      videoId: videoId,
      initialCommentCount: initialCommentCount,
      imageUrl: imageUrl,
      userName: userName,
      comentar: comentar,
      onPressed: onPressed,
      icon: icon,
      onReplayButton: onReplayButton,
      onLikeButton: onLikeButton,
      onCommentCountChanged: onCommentCountChanged,
    );
  }
}

class _CommentSheetBody extends StatefulWidget {
  final String videoId;
  final int initialCommentCount;
  final String imageUrl;
  final String userName;
  final String comentar;
  final VoidCallback onPressed;
  final IconData icon;
  final Function(int index)? onReplayButton;
  final Function(int index, bool isLiked)? onLikeButton;
  final ValueChanged<int>? onCommentCountChanged;

  const _CommentSheetBody({
    required this.videoId,
    required this.initialCommentCount,
    required this.imageUrl,
    required this.userName,
    required this.comentar,
    required this.onPressed,
    required this.icon,
    this.onReplayButton,
    this.onLikeButton,
    this.onCommentCountChanged,
  });

  @override
  State<_CommentSheetBody> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<_CommentSheetBody> {
  final CommentsService _commentsService = CommentsService();
  final RepliesService _repliesService = RepliesService();
  final LikeOrUnlikeService _likeService = LikeOrUnlikeService();
  final SessionService _sessionService = SessionService();
  final TextEditingController commentController = TextEditingController();
  final FocusNode commentFocusNode = FocusNode();
  final List<CommentModel> comments = [];
  final Map<String, List<CommentModel>> repliesByComment = {};
  final Map<String, bool> loadingReplies = {};
  final Set<String> loadedReplies = {};

  // State like KHUSUS KOMENTAR (reply tidak lagi punya like).
  final Set<String> likedIds = {};
  final Map<String, int> likeCountOverrides = {};

  /// Mencegah spam tap like pada komentar yang sama.
  final Set<String> _pendingLike = {};

  final Set<String> expandedIds = {};
  String? replyToCommentId;
  String? replyToUsername;
  int currentPage = 1;
  int totalPages = 1;
  bool isLoading = false;
  bool isLoadingMore = false;
  bool isSending = false;
  String? error;

  late int _commentCount;

  @override
  void initState() {
    super.initState();
    _commentCount = widget.initialCommentCount;
    commentFocusNode.addListener(() {
      if (!commentFocusNode.hasFocus) {
        setState(() {
          replyToCommentId = null;
          replyToUsername = null;
        });
      }
    });
    _loadComments();
  }

  @override
  void dispose() {
    commentController.dispose();
    commentFocusNode.dispose();
    super.dispose();
  }

  /// Menyinkronkan state like lokal dari data server.
  /// `isLike` dari server jadi sumber kebenaran awal.
  void _syncLikeStateFromServer(List<CommentModel> serverComments) {
    for (final c in serverComments) {
      if (c.isLike) {
        likedIds.add(c.id);
      } else {
        likedIds.remove(c.id);
      }
      likeCountOverrides[c.id] = c.likeCount;
    }
  }

  Future<void> _loadComments({bool refresh = false}) async {
    if (isLoading || isLoadingMore) return;
    if (!refresh && currentPage > totalPages && currentPage > 1) return;

    if (!refresh &&
        currentPage == 1 &&
        CommentsSession.instance.isCached(widget.videoId)) {
      final cached = CommentsSession.instance.get(widget.videoId)!;
      setState(() {
        comments
          ..clear()
          ..addAll(cached.comments);
        _syncLikeStateFromServer(cached.comments);
        currentPage = cached.page;
        totalPages = cached.totalPages;
        isLoading = false;
        error = null;
      });
      return;
    }

    setState(() {
      if (refresh) {
        currentPage = 1;
        totalPages = 1;
        comments.clear();
        repliesByComment.clear();
        loadedReplies.clear();
        likedIds.clear();
        likeCountOverrides.clear();
      }
      isLoading = true;
      error = null;
    });

    try {
      final loggedIn = await _sessionService.isLoggedIn();
      if (!loggedIn) throw CommentsLoginRequiredException();
      final result = await _commentsService.getComments(
        videoId: widget.videoId,
        page: currentPage,
        limit: 20,
        forceRefresh: refresh,
      );
      if (!mounted) return;
      setState(() {
        comments.addAll(result.comments);
        _syncLikeStateFromServer(result.comments);
        currentPage = result.meta.page;
        totalPages = result.meta.totalPages;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        error = e.toString();
      });
    }
  }

  Future<void> _loadReplies(String commentId, {bool force = false}) async {
    if (loadingReplies[commentId] == true) return;
    if (!force && loadedReplies.contains(commentId)) return;
    if (!force) {
      final cached = CommentsSession.instance.getReplies(commentId);
      if (cached != null) {
        setState(() {
          repliesByComment[commentId] = cached;
          loadedReplies.add(commentId);
        });
        return;
      }
    }

    setState(() => loadingReplies[commentId] = true);
    try {
      final result = await _repliesService.getReplies(
        commentId: commentId,
        page: 1,
        limit: 20,
      );
      if (!mounted) return;
      setState(() {
        repliesByComment[commentId] = result.replies;
        loadedReplies.add(commentId);
        loadingReplies[commentId] = false;
      });
      CommentsSession.instance.saveReplies(
        commentId: commentId,
        replies: result.replies,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => loadingReplies[commentId] = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void focusCommentInput() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      FocusScope.of(context).requestFocus(commentFocusNode);
    });
  }

  Future<void> sendComment() async {
    final text = commentController.text.trim();
    if (text.isEmpty || isSending) return;
    final targetCommentId = replyToCommentId;
    setState(() => isSending = true);
    try {
      if (targetCommentId != null) {
        final newReply = await _repliesService.postReply(
          commentId: targetCommentId,
          text: text,
        );
        if (!mounted) return;
        setState(() {
          repliesByComment
              .putIfAbsent(targetCommentId, () => <CommentModel>[])
              .add(newReply);
          loadedReplies.add(targetCommentId);
          expandedIds.add(targetCommentId);
          isSending = false;
          replyToCommentId = null;
          replyToUsername = null;
          _commentCount++;
        });
        CommentsSession.instance.insertReply(
          commentId: targetCommentId,
          reply: newReply,
        );
        widget.onCommentCountChanged?.call(1);
      } else {
        final newComment = await _commentsService.postComment(
          videoId: widget.videoId,
          text: text,
        );
        if (!mounted) return;
        setState(() {
          comments.insert(0, newComment);
          if (newComment.isLike) likedIds.add(newComment.id);
          likeCountOverrides[newComment.id] = newComment.likeCount;
          isSending = false;
          _commentCount++;
        });
        widget.onCommentCountChanged?.call(1);
      }
      commentController.clear();
      commentFocusNode.unfocus();
    } catch (e) {
      if (!mounted) return;
      setState(() => isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  // ============================================================
  // LIKE / UNLIKE KOMENTAR (server + optimistic + rollback)
  // ============================================================
  Future<void> _toggleLike(CommentModel c, int index) async {
    if (_pendingLike.contains(c.id)) return;
    if (c.id.trim().isEmpty) return;

    final oldIsLike = likedIds.contains(c.id);
    final oldCount = likeCountOverrides[c.id] ?? c.likeCount;

    // Optimistic UI
    _pendingLike.add(c.id);
    setState(() {
      if (oldIsLike) {
        likedIds.remove(c.id);
        likeCountOverrides[c.id] = (oldCount > 0 ? oldCount - 1 : 0);
      } else {
        likedIds.add(c.id);
        likeCountOverrides[c.id] = oldCount + 1;
      }
    });
    widget.onLikeButton?.call(index, !oldIsLike);

    try {
      final result = await _likeService.toggleLike(
        commentId: c.id,
        currentIsLike: oldIsLike,
      );
      if (!mounted) return;

      // Sinkron dengan hasil server (sumber kebenaran final)
      setState(() {
        if (result.isLike) {
          likedIds.add(c.id);
        } else {
          likedIds.remove(c.id);
        }
        likeCountOverrides[c.id] = result.likeCount;
      });

      // Update cache
      CommentsSession.instance.updateLikeCount(
        videoId: widget.videoId,
        commentId: c.id,
        newLikeCount: result.likeCount,
        newIsLike: result.isLike,
      );

      // Update model lokal agar rebuild berikutnya konsisten
      final idx = comments.indexWhere((x) => x.id == c.id);
      if (idx != -1) {
        comments[idx] = comments[idx].copyWith(
          isLike: result.isLike,
          likeCount: result.likeCount,
        );
      }
    } catch (e) {
      if (!mounted) return;

      // Rollback
      setState(() {
        if (oldIsLike) {
          likedIds.add(c.id);
        } else {
          likedIds.remove(c.id);
        }
        likeCountOverrides[c.id] = oldCount;
      });
      widget.onLikeButton?.call(index, oldIsLike);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      _pendingLike.remove(c.id);
    }
  }

  int _likeCountOf(CommentModel c) => likeCountOverrides[c.id] ?? c.likeCount;
  bool _isLiked(CommentModel c) => likedIds.contains(c.id);

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Text(
                    "$_commentCount ${AppLocalizations.of(context)!.comm}",
                    style: AppTextStyle.text14,
                  ),
                  const SizedBox(height: 5),
                  Expanded(child: _buildList(scrollController)),
                  _buildInput(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildList(ScrollController scrollController) {
    if (isLoading && comments.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (error != null && comments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 40),
              const SizedBox(height: 12),
              Text(
                error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _loadComments(refresh: true),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (comments.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada komentar. Jadilah yang pertama!',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notif) {
        if (notif.metrics.pixels >= notif.metrics.maxScrollExtent - 200 &&
            !isLoadingMore &&
            currentPage < totalPages) {
          isLoadingMore = true;
          _loadComments().whenComplete(() {
            if (mounted) setState(() => isLoadingMore = false);
          });
        }
        return false;
      },
      child: ListView.builder(
        controller: scrollController,
        itemCount: comments.length + (isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= comments.length) {
            return const Padding(
              padding: EdgeInsets.all(12),
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            );
          }
          final c = comments[index];
          return _buildCommentItem(c, index);
        },
      ),
    );
  }

  Widget _buildCommentItem(CommentModel c, int index) {
    final isExpanded = expandedIds.contains(c.id);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WidgetProfile(imageUrl: c.author.photoUrl, size: 38),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.author.username, style: AppTextStyle.text12bold),
                    const SizedBox(height: 4),
                    Text(c.text, style: AppTextStyle.text15),
                    const SizedBox(height: 6),
                    BtnReplayLike(
                      isLiked: _isLiked(c),
                      likeCount: _likeCountOf(c),
                      icon: Icons.keyboard_arrow_down,
                      onLeastPressed: () {
                        final willExpand = !isExpanded;
                        setState(() {
                          if (willExpand) {
                            expandedIds.add(c.id);
                          } else {
                            expandedIds.remove(c.id);
                          }
                        });
                        if (willExpand) _loadReplies(c.id);
                      },
                      onReplyButton: () {
                        setState(() {
                          replyToCommentId = c.id;
                          replyToUsername = c.author.username;
                          expandedIds.add(c.id);
                        });
                        _loadReplies(c.id);
                        commentFocusNode.unfocus();
                        focusCommentInput();
                        widget.onReplayButton?.call(index);
                      },
                      onLikeButton: () => _toggleLike(c, index),
                    ),
                    _buildRepliesSection(c, index),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRepliesSection(CommentModel c, int index) {
    final isExpanded = expandedIds.contains(c.id);
    final isLoadingReply = loadingReplies[c.id] == true;
    final replies = repliesByComment[c.id] ?? const <CommentModel>[];
    return animatedItem(
      isOpen: isExpanded,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
        ),
        child: isExpanded
            ? Column(
                children: [
                  if (isLoadingReply)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  else if (replies.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        'Belum ada balasan.',
                        style: AppTextStyle.text12bold,
                      ),
                    )
                  else
                    for (final reply in replies)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            WidgetProfile(
                              imageUrl: reply.author.photoUrl,
                              size: 30,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    reply.author.username,
                                    style: AppTextStyle.text12bold,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    reply.text,
                                    style: AppTextStyle.text14,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildInput() {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: ChatComment(
                controller: commentController,
                focusNode: commentFocusNode,
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: commentController,
              builder: (context, value, child) {
                if (value.text.trim().isEmpty) {
                  return const SizedBox();
                }
                return Row(
                  children: [
                    const SizedBox(width: 8),
                    BtnIcon(
                      onPressed: isSending ? () {} : sendComment,
                      icon: widget.icon,
                      backgroundColor: Colors.pinkAccent,
                      padding: const EdgeInsets.all(7),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}