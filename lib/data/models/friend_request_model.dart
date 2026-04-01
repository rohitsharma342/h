enum FriendRequestStatus { pending, accepted, declined }

class FriendRequestModel {
  final String id;
  final String fromUserId;
  final String fromUserName;
  final String? fromUserProfileImage;
  final DateTime sentAt;
  FriendRequestStatus status;

  FriendRequestModel({
    required this.id,
    required this.fromUserId,
    required this.fromUserName,
    this.fromUserProfileImage,
    required this.sentAt,
    this.status = FriendRequestStatus.pending,
  });
}