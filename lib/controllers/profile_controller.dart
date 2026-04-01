import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';
import '../data/static_data.dart';

class ProfileController extends ChangeNotifier {
  UserModel? _user;
  List<PostModel> _userPosts = [];
  bool _isLoading = false;

  UserModel? get user => _user;
  List<PostModel> get userPosts => _userPosts;
  bool get isLoading => _isLoading;

  Future<void> loadProfile(String? userId, bool isOwnProfile) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    if (isOwnProfile || userId == null) {
      _user = StaticData.currentUser;
      _userPosts = StaticData.posts.where((p) => p.author.id == _user!.id).toList();
    } else {
      _user = StaticData.friends.firstWhere(
        (u) => u.id == userId,
        orElse: () => StaticData.currentUser,
      );
      _userPosts = StaticData.posts.where((p) => p.author.id == userId).toList();
    }

    _isLoading = false;
    notifyListeners();
  }

  void toggleFollow() {
    if (_user != null) {
      _user = _user!.copyWith(
        isFollowing: !_user!.isFollowing,
        followersCount: _user!.isFollowing
            ? _user!.followersCount - 1
            : _user!.followersCount + 1,
      );
      notifyListeners();
    }
  }

  Future<void> updateProfile(String name, String bio) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    if (_user != null) {
      _user = _user!.copyWith(name: name, bio: bio);
    }

    _isLoading = false;
    notifyListeners();
  }
}