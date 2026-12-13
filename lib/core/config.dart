class UserConfig {
  static const String baseUrl = 'https://gladifyofficial.com/api/auth';
  static const String registerEndpoint = '/register';
  static const String loginEndpoint = '/login';
  static const String logoutEndpoint = '/logout';
  static const String sessionEndpoint = '/sessions';
  static const String tokenEndpoint = '/refresh-token';
}

class Verfication {
  static const String verifyUrl = 'https://gladifyofficial.com/api/auth';
  static const String verifyEndpoint = '/verify-email';
  static const String resendcodeEndpoint = '/resend-verification-code';
  static const String forgetpassEndpoint = '/forgot-password';
  static const String verifypassEndpoint = '/verify-forgot-password';
  static const String resetpassEndpoint = '/reset-password';
  static const String requestEndpoint = '/change-email/request';
  static const String confirmEndpoint = '/change-email/confirm';
  static const String changpasEndpoint = '/change-password';
}

class User {
  static const String userUrl = 'https://gladifyofficial.com/api';
  static const String userIdEndpoint = '/users/{id}';
}

class Video {
  static const String videoUrl = 'https://gladifyofficial.com/api/videos';
  static const String feedEndpoint = '/feed';
  static const String exploreEndpoint = '/explore';
  static const String userIdEndpoint = '/user/{userId}';
  static const String likeEndpoint = '/{videoId}/like';
  static const String getlikeEndpoint = '/liked';
  static const String shareEndpoint = '/{videoId}/share';
}

class Upload {
  static const String uploadUrl = 'https://gladifyofficial.com/api/uploads';
}

class Follow {
  static const String followUrl = 'https://gladifyofficial.com/api/follows';
  static const String follByIdEndpoint = '/{targetUserId}';
  static const String followerEndpoint = '/{userId}/followers';
  static const String followingEndpoint = '/{userId}/following';
}

class Comments {
  static const String commentsUrl = 'https://gladifyofficial.com/api/videos';
  static const String getpostEndpoint = '/{videoId}/comments';
  static const String replayEndpoint = '/comments/{commentId}/replies';
  static const String likeorUnlikeEndpoint = '/comments/{commentId}/like';
}

class Portfolios {
  static const String portfolioUrl = 'https://gladifyofficial.com/api';
  static const String postPortEndpoint = '/portfolios';
  static const String getPortEndpoint = '/portfolios/user/{userId}';
  static const String delPortEndpoint = '/portfolios/{portfoliosId}';
}

class Hashtags {
  static const String hashtagsUrl = 'https://gladifyofficial.com/api';
  static const String tagsEndpoint = '/hashtags';
}

class Search {
  static const String searchUrl = 'https://gladifyofficial.com/api';
  static const String taggarEndpoint = '/taggar/popular';
  static const String contactEndpoint = '/search-contact';
  static const String videoEndpoint = '/search-video';
}

class Conversation {
  static const String converUrl = 'https://gladifyofficial.com/api/chat';
  static const String getOrPostConvEndpoint = '/conversations';
  static const String getOrPostMessEndpoint = '/conversations/{conversationId}/messages';
  static const String postTypingEndpoint = '/conversations/{conversationId}/typing';
  static const String patchPinEndpoint = '/conversations/{conversationId}/pin';
  static const String patchBlockEndpoint = '/conversations/{conversationId}/block';
  static const String deleteEndpoint = '/conversations/{conversationId}';
}

class Realtime {
  static const String realUrl = 'https://gladifyofficial.com/api/realtime';
  static const String realTimeUrl = '/token';
}

class Notification {
  static const String notifUrl = 'https://gladifyofficial.com/api';
  static const String notifEndpoint = '/notification';
  static const String readEndpoint = '/notification/{notifId}/read';
}