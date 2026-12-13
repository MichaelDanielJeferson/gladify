// lib/ui/pages/search_page/explore_video.dart

import 'package:flutter/foundation.dart';

class ExploreOwner {
  final String id;
  final String username;
  final String photoUrl;
  final int followerCount;
  final int followingCount;
  final String bio;
  final List<String> links;
  final bool isFollowed;

  const ExploreOwner({
    required this.id,
    required this.username,
    required this.photoUrl,
    required this.followerCount,
    required this.followingCount,
    required this.bio,
    required this.links,
    required this.isFollowed,
  });

  factory ExploreOwner.fromJson(Map<String, dynamic> json) {
    final parsedFollowed = _toBool(json['isFollowed']) ||
        _toBool(json['isFollowing']) ||
        _toBool(json['is_followed']);

    debugPrint('[ExploreOwner.fromJson] id=${json['id']} '
        'raw.isFollowed=${json['isFollowed']} '
        '(type=${json['isFollowed'].runtimeType}) '
        'raw.isFollowing=${json['isFollowing']} '
        'parsed=$parsedFollowed');

    return ExploreOwner(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      photoUrl: json['photoUrl']?.toString() ?? '',
      followerCount: _toInt(json['followerCount']),
      followingCount: _toInt(json['followingCount']),
      bio: json['bio']?.toString() ?? '',
      links: _toStringList(json['links']),
      isFollowed: parsedFollowed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'photoUrl': photoUrl,
        'followerCount': followerCount,
        'followingCount': followingCount,
        'bio': bio,
        'links': links,
        'isFollowed': isFollowed,
      };

  ExploreOwner copyWith({
    String? id,
    String? username,
    String? photoUrl,
    int? followerCount,
    int? followingCount,
    String? bio,
    List<String>? links,
    bool? isFollowed,
  }) {
    return ExploreOwner(
      id: id ?? this.id,
      username: username ?? this.username,
      photoUrl: photoUrl ?? this.photoUrl,
      followerCount: followerCount ?? this.followerCount,
      followingCount: followingCount ?? this.followingCount,
      bio: bio ?? this.bio,
      links: links ?? this.links,
      isFollowed: isFollowed ?? this.isFollowed,
    );
  }
}

class ExploreVideo {
  final String id;
  final String videoUrl;
  final String thumbnailUrl;
  final int width;
  final int height;
  final double aspectRatio;
  final double duration;
  final String description;
  final List<String> tags;
  final String videoType;
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final int viewCount;
  final ExploreOwner owner;
  final DateTime? createdAt;
  final bool isLiked;

  const ExploreVideo({
    required this.id,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.width,
    required this.height,
    required this.aspectRatio,
    required this.duration,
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
  });

  factory ExploreVideo.fromJson(Map<String, dynamic> json) {
    final ownerJson = json['owner'];
    return ExploreVideo(
      id: json['id']?.toString() ?? '',
      videoUrl: json['videoUrl']?.toString() ?? '',
      thumbnailUrl: json['thumbnailUrl']?.toString() ?? '',
      width: _toInt(json['width']),
      height: _toInt(json['height']),
      aspectRatio: _toDouble(json['aspectRatio']),
      duration: _toDouble(json['duration']),
      description: json['description']?.toString() ?? '',
      tags: _toStringList(json['tags']),
      videoType: json['videoType']?.toString() ?? '',
      likeCount: _toInt(json['likeCount']),
      commentCount: _toInt(json['commentCount']),
      shareCount: _toInt(json['shareCount']),
      viewCount: _toInt(json['viewCount']),
      owner: ownerJson is Map<String, dynamic>
          ? ExploreOwner.fromJson(ownerJson)
          : ExploreOwner.fromJson(const {}),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      isLiked: _toBool(json['isLiked']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'videoUrl': videoUrl,
        'thumbnailUrl': thumbnailUrl,
        'width': width,
        'height': height,
        'aspectRatio': aspectRatio,
        'duration': duration,
        'description': description,
        'tags': tags,
        'videoType': videoType,
        'likeCount': likeCount,
        'commentCount': commentCount,
        'shareCount': shareCount,
        'viewCount': viewCount,
        'owner': owner.toJson(),
        'createdAt': createdAt?.toIso8601String(),
        'isLiked': isLiked,
      };

  Map<String, dynamic> toVideoMap() {
    final map = {
      ...toJson(),
      'video': videoUrl,
      'thumbnail': thumbnailUrl,
      'photo': owner.photoUrl,
      'username': owner.username,
      'ownerId': owner.id,
      'isFollowed': owner.isFollowed,
      'isLiked': isLiked,
      'like': likeCount,
      'comment': commentCount,
      'chat': 0,
      'share': shareCount,
      'view': viewCount,
    };
    debugPrint('[ExploreVideo.toVideoMap] id=$id '
        'ownerId=${owner.id} isFollowed=${owner.isFollowed}');
    return map;
  }

  ExploreVideo copyWith({
    ExploreOwner? owner,
    bool? isLiked,
  }) {
    return ExploreVideo(
      id: id,
      videoUrl: videoUrl,
      thumbnailUrl: thumbnailUrl,
      width: width,
      height: height,
      aspectRatio: aspectRatio,
      duration: duration,
      description: description,
      tags: tags,
      videoType: videoType,
      likeCount: likeCount,
      commentCount: commentCount,
      shareCount: shareCount,
      viewCount: viewCount,
      owner: owner ?? this.owner,
      createdAt: createdAt,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}

// ===================== Helpers =====================

int _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? 0;
}

double _toDouble(dynamic v) {
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '') ?? 0;
}

List<String> _toStringList(dynamic v) {
  if (v is List) return v.map((e) => e.toString()).toList();
  return const [];
}

bool _toBool(dynamic v) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final s = v.trim().toLowerCase();
    return s == 'true' || s == '1';
  }
  return false;
}