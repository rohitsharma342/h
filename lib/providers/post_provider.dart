import 'package:flutter/material.dart';
import '../data/models/post_model.dart';
import '../data/static_data.dart';

class PostProvider extends ChangeNotifier {
  List<PostModel> _posts = [];
  bool _isLoading = false;

  List<PostModel> get posts => _posts;
  bool get isLoading => _isLoading;

  PostProvider() {
    _posts = List.from(StaticData.posts);
  }

  Future<void> loadPosts() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _posts = List.from(StaticData.posts);
    _isLoading = false;
    notifyListeners();
  }

  void toggleLike(String postId) {
    final index = _posts.indexWhere((post) => post.id == postId);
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
      userId: StaticData.currentUser.id,
      userName: StaticData.currentUser.name,
      userProfileImage: StaticData.currentUser.profileImageUrl,
      content: content,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
    );
    _posts.insert(0, newPost);
    notifyListeners();
  }

  void incrementShare(String postId) {
    final index = _posts.indexWhere((post) => post.id == postId);
    if (index != -1) {
      final post = _posts[index];
      _posts[index] = post.copyWith(
        sharesCount: post.sharesCount + 1,
      );
      notifyListeners();
    }
  }

  List<PostModel> getPostsByUserId(String userId) {
    return _posts.where((post) => post.userId == userId).toList();
  }
}