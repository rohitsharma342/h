import 'package:flutter/material.dart';
import '../data/models/user_model.dart';
import '../data/models/friend_request_model.dart';
import '../data/models/notification_model.dart';
import '../data/static_data.dart';

class UserProvider extends ChangeNotifier {
  List<UserModel> _users = [];
  List<FriendRequestModel> _friendRequests = [];
  List<NotificationModel> _notifications = [];
  List<String> _trendingHashtags = [];

  List<UserModel> get users => _users;
  List<FriendRequestModel> get friendRequests => _friendRequests;
  List<FriendRequestModel> get pendingFriendRequests =>
      _friendRequests.where((r) => r.status == FriendRequestStatus.pending).toList();
  List<NotificationModel> get notifications => _notifications;
  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;
  List<String> get trendingHashtags => _trendingHashtags;

  UserProvider() {
    _users = List.from(StaticData.users);
    _friendRequests = List.from(StaticData.friendRequests);
    _notifications = List.from(StaticData.notifications);
    _trendingHashtags = List.from(StaticData.trendingHashtags);
  }

  UserModel? getUserById(String userId) {
    try {
      return _users.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  void acceptFriendRequest(String requestId) {
    final index = _friendRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _friendRequests[index].status = FriendRequestStatus.accepted;
      notifyListeners();
    }
  }

  void declineFriendRequest(String requestId) {
    final index = _friendRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _friendRequests[index].status = FriendRequestStatus.declined;
      notifyListeners();
    }
  }

  void markNotificationAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllNotificationsAsRead() {
    for (var notification in _notifications) {
      notification.isRead = true;
    }
    notifyListeners();
  }

  void toggleFollow(String userId) {
    final index = _users.indexWhere((user) => user.id == userId);
    if (index != -1) {
      final user = _users[index];
      _users[index] = user.copyWith(
        isFollowing: !user.isFollowing,
        followersCount: user.isFollowing ? user.followersCount - 1 : user.followersCount + 1,
      );
      notifyListeners();
    }
  }

  List<UserModel> searchUsers(String query) {
    if (query.isEmpty) return [];
    return _users
        .where((user) =>
            user.name.toLowerCase().contains(query.toLowerCase()) ||
            user.email.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}