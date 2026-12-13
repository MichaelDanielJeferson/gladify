class MessageModel {
  final String id;
  final String senderId;
  final String? text;
  final String? imagePath;
  final String? videoPath;
  final String? audioPath;
  final String status;
  final String? senderName;
  final String? senderAvatar;

  MessageModel({
    required this.id,
    required this.senderId,
    this.text,
    this.imagePath,
    this.videoPath,
    this.audioPath,
    required this.status,
    this.senderName,
    this.senderAvatar,
  });
}