import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../models/notification_model.dart';
import '../models/friend_request_model.dart';
import '../models/user_model.dart';
import '../data/static_data.dart';

class DashboardController extends ChangeNotifier {
  List<PostModel> _posts = [];
  List<NotificationModel> _notifications = [];
  List<FriendRequestModel> _friendRequests = [];
  List<UserModel> _friends = [];
  List<String> _trendingHashtags = [];
  int _selectedTabIndex = 0;
  bool _isLoading = false;
  String? _searchQuery;

  List<PostModel> get posts => _posts;
  List<NotificationModel> get notifications => _notifications;
  List<FriendRequestModel> get friendRequests => _friendRequests;
  List<UserModel> get friends => _friends;
  List<String> get trendingHashtags => _trendingHashtags;
  int get selectedTabIndex => _selectedTabIndex;
  bool get isLoading => _isLoading;
  String? get searchQuery => _searchQuery;

  int get unreadNotificationsCount => _notifications.where((n) => !n.isRead).length;
  int get pendingFriendRequestsCount => _friendRequests.where((r) => r.status == FriendRequestStatus.pending).length;

  List<PostModel> get filteredPosts {
    if (_searchQuery == null || _searchQuery!.isEmpty) {
      return _posts;
    }
    return _posts.where((post) {
      return post.content.toLowerCase().contains(_searchQuery!.toLowerCase()) ||
          post.author.name.toLowerCase().contains(_searchQuery!.toLowerCase()) ||
          post.hashtags.any((tag) => tag.toLowerCase().contains(_searchQuery!.toLowerCase()));
    }).toList();
  }

  Future<void> loadDashboardData() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    _posts = StaticData.posts;
    _notifications = StaticData.notifications;
    _friendRequests = StaticData.friendRequests;
    _friends = StaticData.friends;
    _trendingHashtags = StaticData.trendingHashtags;

    _isLoading = false;
    notifyListeners();
  }

  void setSelectedTab(int index) {
    _selectedTabIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String? query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleLike(String postId) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _posts[index];
      _posts[index] = post.copyWith(
        isLiked: !post.isLiked,
        likesCount: post.isLiked ? post.likesCount - 1 : post.likesCount + 1,
      );
      notifyListeners();
    }
  }

  void addPost(String content, String? imageUrl) {
    final newPost = PostModel(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}',
      author: StaticData.currentUser,
      content: content,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
      hashtags: _extractHashtags(content),
    );
    _posts.insert(0, newPost);
    notifyListeners();
  }

  List<String> _extractHashtags(String content) {
    final regex = RegExp(r'#\w+');
    return regex.allMatches(content).map((m) => m.group(0)!).toList();
  }

  void acceptFriendRequest(String requestId) {
    final index = _friendRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final request = _friendRequests[index];
      _friendRequests[index] = request.copyWith(status: FriendRequestStatus.accepted);
      _friends.add(request.fromUser);
      notifyListeners();
    }
  }

  void declineFriendRequest(String requestId) {
    final index = _friendRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _friendRequests[index] = _friendRequests[index].copyWith(status: FriendRequestStatus.declined);
      notifyListeners();
    }
  }

  void markNotificationAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllNotificationsAsRead() {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }
}