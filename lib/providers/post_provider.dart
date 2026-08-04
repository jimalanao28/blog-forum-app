import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/post_service.dart';
import 'package:image_picker/image_picker.dart';
import '../services/storage_service.dart';

class PostProvider extends ChangeNotifier {
  final PostService _postService = PostService();
  final StorageService _storageService = StorageService();

  final List<Post> _posts = [];
  int _currentPage = 0;
  bool _isLoading = false;
  bool _hasMore = true;

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;

  Future<void> loadInitialPosts() async {
    _posts.clear();
    _currentPage = 0;
    _hasMore = true;
    await loadMorePosts();
  }

  Future<void> loadMorePosts() async {
    if (_isLoading || !_hasMore) return;
    _isLoading = true;
    notifyListeners();

    final newPosts = await _postService.fetchPosts(page: _currentPage);
    if (newPosts.isEmpty) {
      _hasMore = false;
    } else {
      _posts.addAll(newPosts);
      _currentPage++;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createPost(
    String title,
    String content,
    String userId,
    List<XFile> images,
  ) async {
    try {
      final postId = await _postService.createPost(title, content, userId);
      if (images.isNotEmpty) {
        final urls = await _storageService.uploadImages(
          images,
          'post-images',
          postId,
        );
        await _postService.addPostImages(postId, urls);
      }
      await loadInitialPosts(); // refresh the list
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updatePost(String postId, String title, String content) async {
    try {
      await _postService.updatePost(postId, title, content);
      await loadInitialPosts();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deletePost(String postId) async {
    try {
      await _postService.deletePost(postId);
      await loadInitialPosts();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> addImagesToPost(String postId, List<XFile> images) async {
    final urls = await _storageService.uploadImages(
      images,
      'post-images',
      postId,
    );
    await _postService.addPostImages(postId, urls);
  }
}
