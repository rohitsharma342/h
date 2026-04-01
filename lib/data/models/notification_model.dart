enum NotificationType { like, comment, follow, friendRequest, mention }

class NotificationModel {
  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final String? fromUserId;
  final String? fromUserName;
  final String? fromUserProfileImage;
  final DateTime createdAt;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.fromUserId,
    this.fromUserName,
    this.fromUserProfileImage,
    required this.createdAt,
    this.isRead = false,
  });
}