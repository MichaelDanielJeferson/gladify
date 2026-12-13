import 'comments_service.dart';

class CommentsSession {
  CommentsSession._();
  static final CommentsSession instance = CommentsSession._();
  String? _cachedVideoId;
  List<CommentModel>? _cachedComments;
  CommentsMeta? _cachedMeta;
  int _cachedPage = 1;
  int _cachedTotalPages = 1;
  final Map<String, List<CommentModel>> _cachedReplies = {};
  int _cachedTotalComments = 0;

  bool isCached(String videoId) {
    final id = videoId.trim();
    if (id.isEmpty) return false;
    return _cachedVideoId == id && _cachedComments != null;
  }

  CommentsSnapshot? get(String videoId) {
    if (!isCached(videoId)) return null;
    return CommentsSnapshot(
      comments: List<CommentModel>.from(_cachedComments!),
      meta: _cachedMeta ?? CommentsMeta.empty(),
      page: _cachedPage,
      totalPages: _cachedTotalPages,
      totalComments: _cachedTotalComments,
    );
  }

  void save({
    required String videoId,
    required List<CommentModel> comments,
    required CommentsMeta meta,
    required int page,
    required int totalPages,
  }) {
    final id = videoId.trim();
    if (id.isEmpty) return;
    _cachedVideoId = id;
    _cachedComments = List<CommentModel>.from(comments);
    _cachedMeta = meta;
    _cachedPage = page;
    _cachedTotalPages = totalPages;
    _cachedTotalComments =
        meta.totalItems > 0 ? meta.totalItems : comments.length;
    _cachedReplies.clear();
  }

  void insertComment({
    required String videoId,
    required CommentModel comment,
  }) {
    final id = videoId.trim();
    if (id.isEmpty) return;
    if (_cachedVideoId != id || _cachedComments == null) return;
    _cachedComments!.insert(0, comment);
    _cachedTotalComments++;
  }

  void updateLikeCount({
    required String videoId,
    required String commentId,
    required int newLikeCount,
    bool? newIsLike,
  }) {
    final id = videoId.trim();
    if (id.isEmpty) return;
    if (_cachedVideoId != id || _cachedComments == null) return;
    final idx = _cachedComments!.indexWhere((c) => c.id == commentId);
    if (idx == -1) return;
    final old = _cachedComments![idx];
    _cachedComments![idx] = old.copyWith(
      likeCount: newLikeCount,
      isLike: newIsLike ?? old.isLike,
    );
  }

  /// BARU: Update status like sebuah reply di cache.
  void updateReplyLike({
    required String commentId,
    required String replyId,
    required int newLikeCount,
    bool? newIsLike,
  }) {
    final id = commentId.trim();
    if (id.isEmpty) return;
    final list = _cachedReplies[id];
    if (list == null) return;
    final idx = list.indexWhere((r) => r.id == replyId);
    if (idx == -1) return;
    final old = list[idx];
    list[idx] = old.copyWith(
      likeCount: newLikeCount,
      isLike: newIsLike ?? old.isLike,
    );
  }

  bool isRepliesCached(String commentId) =>
      _cachedReplies.containsKey(commentId.trim());

  List<CommentModel>? getReplies(String commentId) {
    final cached = _cachedReplies[commentId.trim()];
    if (cached == null) return null;
    return List<CommentModel>.from(cached);
  }

  void saveReplies({
    required String commentId,
    required List<CommentModel> replies,
    bool append = false,
  }) {
    final id = commentId.trim();
    if (id.isEmpty) return;
    if (append && _cachedReplies.containsKey(id)) {
      _cachedReplies[id]!.addAll(replies);
    } else {
      _cachedReplies[id] = List<CommentModel>.from(replies);
    }
  }

  void insertReply({
    required String commentId,
    required CommentModel reply,
  }) {
    final id = commentId.trim();
    if (id.isEmpty) return;
    _cachedReplies.putIfAbsent(id, () => <CommentModel>[]).add(reply);
    _cachedTotalComments++;
  }

  int computeTotalWithReplies(
    List<CommentModel> comments,
    Map<String, List<CommentModel>> repliesByComment,
  ) {
    int total = comments.length;
    for (final list in repliesByComment.values) {
      total += list.length;
    }
    return total;
  }

  void setTotalComments(int total) {
    _cachedTotalComments = total < 0 ? 0 : total;
  }

  int get totalComments => _cachedTotalComments;

  void clear() {
    _cachedVideoId = null;
    _cachedComments = null;
    _cachedMeta = null;
    _cachedPage = 1;
    _cachedTotalPages = 1;
    _cachedReplies.clear();
    _cachedTotalComments = 0;
  }
}

class CommentsSnapshot {
  final List<CommentModel> comments;
  final CommentsMeta meta;
  final int page;
  final int totalPages;
  final int totalComments;

  CommentsSnapshot({
    required this.comments,
    required this.meta,
    required this.page,
    required this.totalPages,
    required this.totalComments,
  });
}