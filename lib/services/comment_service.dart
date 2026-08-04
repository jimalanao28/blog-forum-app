import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/comment.dart';

class CommentService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Comment>> fetchComments(String postId) async {
    final data = await _client
        .from('comments')
        .select()
        .eq('post_id', postId)
        .order('created_at', ascending: true);

    List<Comment> comments = [];
    for (final map in data) {
      final imagesData = await _client
          .from('comment_images')
          .select()
          .eq('comment_id', map['id']);
      final images = imagesData
          .map<String>((img) => img['image_url'] as String)
          .toList();
      comments.add(Comment.fromMap(map, images));
    }
    return comments;
  }

  Future<String> createComment(
    String postId,
    String userId,
    String content,
  ) async {
    final result = await _client
        .from('comments')
        .insert({'post_id': postId, 'user_id': userId, 'content': content})
        .select()
        .single();
    return result['id'] as String;
  }

  Future<void> addCommentImages(
    String commentId,
    List<String> imageUrls,
  ) async {
    final rows = imageUrls
        .map((url) => {'comment_id': commentId, 'image_url': url})
        .toList();
    await _client.from('comment_images').insert(rows);
  }

  Future<void> updateComment(String commentId, String content) async {
    await _client
        .from('comments')
        .update({'content': content})
        .eq('id', commentId);
  }

  Future<void> deleteComment(String commentId) async {
    await _client.from('comments').delete().eq('id', commentId);
  }

  Future<void> deleteCommentImage(String imageId) async {
    await _client.from('comment_images').delete().eq('id', imageId);
  }

  Future<List<Map<String, dynamic>>> fetchCommentImages(
    String commentId,
  ) async {
    return await _client
        .from('comment_images')
        .select()
        .eq('comment_id', commentId);
  }
}
