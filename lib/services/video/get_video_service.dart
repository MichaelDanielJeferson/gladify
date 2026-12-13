import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../user_config/sessions_service.dart';

class GetVideoService {
  final SessionService _sessionService = SessionService();
  static const String guestAuthorizationHeader = 'Bearer';

  void _log(String msg) {
    if (kDebugMode) print(msg);
  }

  Future<VideoFeedResponse> getFeed({
    required int page,
    int limit = 20,
    String type = 'FOR_YOU',
    bool requireAuth = false,
  }) async {
    try {
      _log('========================================');
      _log('GET VIDEO FEED');
      print('========================================');
      print('Page       : $page');
      print('Limit      : $limit');
      print('Type       : $type');
      print('RequireAuth: $requireAuth');
      final accessToken = await _sessionService.getAccessToken();
      print('Access token exists: '
          '${accessToken != null && accessToken.trim().isNotEmpty}');
      if (requireAuth || type == 'FOLLOWING') {
        if (accessToken == null || accessToken.trim().isEmpty) {
          throw FeedLoginRequiredException();
        }
      }
      try {
        return await _performGetFeed(
          page: page,
          limit: limit,
          type: type,
          accessToken: accessToken,
        );
      } on VideoFeedUnauthorizedException {
        print('========================================');
        print('FEED MENDAPAT 401');
        print('========================================');
        if (accessToken == null || accessToken.trim().isEmpty) {
          if (type == 'FOR_YOU' && !requireAuth) {
            print('FOR_YOU guest mendapatkan 401.');
            print('Tidak ada token untuk di-refresh.');
          }
          rethrow;
        }
        print('Mencoba refresh access token...');
        try {
          await _sessionService.refreshToken();
          final newAccessToken = await _sessionService.getAccessToken();
          if (newAccessToken == null || newAccessToken.trim().isEmpty) {
            throw Exception(
                'Access token baru tidak ditemukan setelah refresh.');
          }
          print('Token berhasil di-refresh.');
          return await _performGetFeed(
            page: page,
            limit: limit,
            type: type,
            accessToken: newAccessToken,
          );
        } catch (refreshError) {
          print('Refresh token gagal: $refreshError');
          if (type == 'FOR_YOU' && !requireAuth) {
            print('FOR_YOU: mencoba request guest setelah refresh gagal.');
            return await _performGetFeed(
              page: page,
              limit: limit,
              type: type,
              accessToken: null,
            );
          }
          rethrow;
        }
      }
    } catch (e) {
      print('========================================');
      print('GET VIDEO FEED ERROR');
      print('========================================');
      print(e);
      rethrow;
    }
  }

  Future<VideoFeedResponse> _performGetFeed({
    required int page,
    required int limit,
    required String type,
    required String? accessToken,
  }) async {
    final uri = Uri.parse(
      '${Video.videoUrl}${Video.feedEndpoint}',
    ).replace(
      queryParameters: {
        'page': page.toString(),
        'limit': limit.toString(),
        'type': type,
      },
    );
    final headers = <String, String>{'Accept': 'application/json'};
    if (accessToken != null && accessToken.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${accessToken.trim()}';
    }

    print('========================================');
    print('REQUEST FEED');
    print('========================================');
    print('URL: $uri');
    print('Type: $type');
    print('Page: $page');
    print('Limit: $limit');
    print('Authorization exists: ${headers.containsKey('Authorization')}');
    print('========================================');
    final response = await http.get(uri, headers: headers);
    print('========================================');
    print('FEED RESPONSE');
    print('========================================');
    print('Status Code: ${response.statusCode}');
    print('Response Body:');
    print(response.body);
    print('========================================');
    if (response.statusCode == 401) {
      throw VideoFeedUnauthorizedException();
    }
    if (response.statusCode == 403) {
      throw Exception('Akses feed ditolak oleh server (403).');
    }
    if (response.statusCode != 200) {
      throw Exception('Gagal mendapatkan video feed (${response.statusCode}).');
    }
    final decoded = _decodeResponse(response.body);
    if (decoded['status'] != 'success') {
      throw Exception(decoded['message']?.toString() ??
          decoded['messege']?.toString() ??
          'Gagal mendapatkan video feed.');
    }
    final data = decoded['data'];
    if (data is! List) {
      throw Exception('Data video feed tidak valid.');
    }
    final videos = data
        .whereType<Map<String, dynamic>>()
        .map((json) => VideoModel.fromJson(json))
        .toList();
    final metaData = decoded['meta'];
    if (metaData is! Map<String, dynamic>) {
      throw Exception('Meta video feed tidak valid.');
    }
    final meta = VideoFeedMeta.fromJson(metaData);
    print('========================================');
    print('RINGKASAN SEMUA VIDEO DARI API');
    print('========================================');
    for (int i = 0; i < videos.length; i++) {
      final v = videos[i];
      print('#${i + 1} id=${v.id} owner=${v.owner.username} '
          '(${v.owner.id}) isFollowed=${v.owner.isFollowed} '
          'isLiked=${v.isLiked}');
    }
    print('========================================');
    print('PARSED FEED');
    print('========================================');
    print('Videos count : ${videos.length}');
    print('Page         : ${meta.page}');
    print('Limit        : ${meta.limit}');
    print('Total items  : ${meta.totalItems}');
    print('Total pages  : ${meta.totalPages}');
    print('========================================');

    return VideoFeedResponse(
      videos: videos,
      meta: meta,
    );
  }

  Map<String, dynamic> _decodeResponse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception();
      }
      return decoded;
    } catch (_) {
      throw Exception('Response server tidak valid.');
    }
  }
}

class FeedLoginRequiredException implements Exception {
  @override
  String toString() {
    return 'Login diperlukan untuk feed FOLLOWING.';
  }
}

class VideoFeedUnauthorizedException implements Exception {
  @override
  String toString() {
    return 'VideoFeedUnauthorizedException';
  }
}

class VideoFeedResponse {
  final List<VideoModel> videos;
  final VideoFeedMeta meta;

  VideoFeedResponse({
    required this.videos,
    required this.meta,
  });
}

class VideoFeedMeta {
  final int page;
  final int limit;
  final int totalItems;
  final int totalPages;

  VideoFeedMeta({
    required this.page,
    required this.limit,
    required this.totalItems,
    required this.totalPages,
  });

  factory VideoFeedMeta.fromJson(Map<String, dynamic> json) {
    final page = json['page'] is int
        ? json['page'] as int
        : int.tryParse('${json['page']}') ?? 1;
    final limit = json['limit'] is int
        ? json['limit'] as int
        : int.tryParse('${json['limit']}') ?? 20;
    final totalItems = json['totalItems'] is int
        ? json['totalItems'] as int
        : int.tryParse('${json['totalItems']}') ?? 0;
    final totalPages = json['totalPages'] is int
        ? json['totalPages'] as int
        : int.tryParse('${json['totalPages']}') ?? 1;

    return VideoFeedMeta(
      page: page,
      limit: limit,
      totalItems: totalItems,
      totalPages: totalPages,
    );
  }
}

bool _toBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final v = value.trim().toLowerCase();
    return v == 'true' || v == '1';
  }
  return false;
}

class VideoModel {
  final String id;
  final String videoUrl;
  final String thumbnailUrl;
  final String description;
  final List<String> tags;
  final String videoType;
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final int viewCount;
  final VideoOwner owner;
  final DateTime? createdAt;
  final bool isLiked;
  final int? width;
  final int? height;
  final double? aspectRatio;
  final int? duration;

  VideoModel({
    required this.id,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.description,
    required this.tags,
    required this.videoType,
    required this.likeCount,
    required this.commentCount,
    required this.shareCount,
    required this.viewCount,
    required this.owner,
    required this.createdAt,
    required this.isLiked,
    this.width,
    this.height,
    this.aspectRatio,
    this.duration,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final videoUrl = json['videoUrl']?.toString() ?? '';
    final thumbnailUrl = json['thumbnailUrl']?.toString() ?? '';
    final description = json['description']?.toString() ?? '';
    final tags = json['tags'] is List
        ? List<String>.from((json['tags'] as List).map((tag) => tag.toString()))
        : <String>[];
    final videoType = json['videoType']?.toString() ?? '';
    final likeCount = _toInt(json['likeCount']);
    final commentCount = _toInt(json['commentCount']);
    final shareCount = _toInt(json['shareCount']);
    final viewCount = _toInt(json['viewCount']);
    final createdAt = DateTime.tryParse(json['createdAt']?.toString() ?? '');
    final isLiked = _toBool(json['isLiked']);
    final width = _toIntNullable(json['width']);
    final height = _toIntNullable(json['height']);
    final aspectRatio = _toDoubleNullable(json['aspectRatio']);
    final duration = _toIntNullable(json['duration']);
    var owner = json['owner'] is Map<String, dynamic>
        ? VideoOwner.fromJson(json['owner'] as Map<String, dynamic>)
        : VideoOwner.empty();
    final videoLevelFollowed = _toBool(json['isFollowed']) ||
        _toBool(json['isFollowing']) ||
        _toBool(json['is_followed']);
    if (videoLevelFollowed && !owner.isFollowed) {
      owner = owner.copyWith(isFollowed: true);
    }

    return VideoModel(
      id: id,
      videoUrl: videoUrl,
      thumbnailUrl: thumbnailUrl,
      description: description,
      tags: tags,
      videoType: videoType,
      likeCount: likeCount,
      commentCount: commentCount,
      shareCount: shareCount,
      viewCount: viewCount,
      owner: owner,
      createdAt: createdAt,
      isLiked: isLiked,
      width: width,
      height: height,
      aspectRatio: aspectRatio,
      duration: duration,
    );
  }

  double get resolvedAspectRatio {
    if (aspectRatio != null && aspectRatio! > 0) return aspectRatio!;
    if (width != null && height != null && width! > 0 && height! > 0) {
      return width! / height!;
    }
    return 9 / 16;
  }

  String get formattedDuration {
    final d = duration;
    if (d == null || d <= 0) return '';
    final m = d ~/ 60;
    final s = d % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _toIntNullable(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static double? _toDoubleNullable(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}

class VideoOwner {
  final String id;
  final String username;
  final String photoUrl;
  final int followerCount;
  final int followingCount;
  final String bio;
  final List<String> links;
  final bool isFollowed;
  bool get isVerified => followerCount > 0;

  VideoOwner({
    required this.id,
    required this.username,
    required this.photoUrl,
    required this.followerCount,
    required this.followingCount,
    required this.bio,
    required this.links,
    required this.isFollowed,
  });

  factory VideoOwner.fromJson(Map<String, dynamic> json) {
    print('OWNER KEYS: ${json.keys.toList()}');

    final id = json['id']?.toString() ?? '';
    final username = json['username']?.toString() ?? '';
    final photoUrl = json['photoUrl']?.toString() ?? '';
    final followerCount = _toInt(json['followerCount']);
    final followingCount = _toInt(json['followingCount']);
    final bio = json['bio']?.toString() ?? '';
    final links = json['links'] is List
        ? List<String>.from(
            (json['links'] as List).map((link) => link.toString()))
        : <String>[];
    final isFollowed = _toBool(json['isFollowed']) || _toBool(json['isFollowing']) || _toBool(json['is_followed']);

    return VideoOwner(
      id: id,
      username: username,
      photoUrl: photoUrl,
      followerCount: followerCount,
      followingCount: followingCount,
      bio: bio,
      links: links,
      isFollowed: isFollowed,
    );
  }

  factory VideoOwner.empty() {
    return VideoOwner(
      id: '',
      username: '',
      photoUrl: '',
      followerCount: 0,
      followingCount: 0,
      bio: '',
      links: [],
      isFollowed: false,
    );
  }

  VideoOwner copyWith({bool? isFollowed}) {
    return VideoOwner(
      id: id,
      username: username,
      photoUrl: photoUrl,
      followerCount: followerCount,
      followingCount: followingCount,
      bio: bio,
      links: links,
      isFollowed: isFollowed ?? this.isFollowed,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}