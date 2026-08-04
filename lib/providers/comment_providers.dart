import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/comment.dart';
import '../services/comment_service.dart';
import '../services/storage_service.dart';

class CommentProvider extends ChangeNotifier {
  final CommentService _commentService = CommentService();
  final StorageService _storageService = StorageService();

  List<Comment> _comments = [];
  bool _isLoading = false;

  List<Comment> get comments => _comments;
  bool get isLoading => _isLoading;

  Future<void> loadComments(String postId) async {
    _isLoading = true;
    notifyListeners();
    _comments = await _commentService.fetchComments(postId);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addComment(
    String postId,
    String userId,
    String content,
    List<XFile> images,
  ) async {
    try {
      final commentId = await _commentService.createComment(
        postId,
        userId,
        content,
      );
      if (images.isNotEmpty) {
        final urls = await _storageService.uploadImages(
          images,
          'post-images',
          'comments/$commentId',
        );
        await _commentService.addCommentImages(commentId, urls);
      }
      await loadComments(postId);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateComment(
    String postId,
    String commentId,
    String content,
  ) async {
    try {
      await _commentService.updateComment(commentId, content);
      await loadComments(postId);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateCommentWithImages(
    String postId,
    String commentId,
    String content,
    List<String> imageIdsToDelete,
    List<XFile> newImages,
  ) async {
    try {
      await _commentService.updateComment(commentId, content);
      for (final imageId in imageIdsToDelete) {
        await _commentService.deleteCommentImage(imageId);
      }
      if (newImages.isNotEmpty) {
        final urls = await _storageService.uploadImages(
          newImages,
          'post-images',
          'comments/$commentId',
        );
        await _commentService.addCommentImages(commentId, urls);
      }
      await loadComments(postId);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteComment(String postId, String commentId) async {
    try {
      await _commentService.deleteComment(commentId);
      await loadComments(postId);
      return true;
    } catch (e) {
      return false;
    }
  }
}
