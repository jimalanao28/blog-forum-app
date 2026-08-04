import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/post.dart';

class PostService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Post>> fetchPosts({int page = 0, int pageSize = 10}) async {
    final from = page * pageSize;
    final to = from + pageSize - 1;

    final postsData = await _client
        .from('posts')
        .select()
        .order('created_at', ascending: false)
        .range(from, to);

    List<Post> posts = [];
    for (final postMap in postsData) {
      final imagesData = await _client
          .from('post_images')
          .select('image_url')
          .eq('post_id', postMap['id']);
      final images = imagesData
          .map<String>((img) => img['image_url'] as String)
          .toList();
      String? authorName;
      try {
        final profileData = await _client
            .from('profiles')
            .select('name')
            .eq('id', postMap['user_id'])
            .single();
        authorName = profileData['name'];
      } catch (e) {
        authorName = null;
      }

      posts.add(Post.fromMap(postMap, images, authorName: authorName));
    }
    return posts;
  }

  Future<String> createPost(String title, String content, String userId) async {
    final result = await _client
        .from('posts')
        .insert({'title': title, 'content': content, 'user_id': userId})
        .select()
        .single();
    return result['id'] as String;
  }

  Future<void> addPostImages(String postId, List<String> imageUrls) async {
    final rows = imageUrls
        .map((url) => {'post_id': postId, 'image_url': url})
        .toList();
    await _client.from('post_images').insert(rows);
  }

  Future<void> deletePost(String postId) async {
    await _client.from('posts').delete().eq('id', postId);
  }

  Future<void> updatePost(String postId, String title, String content) async {
    await _client
        .from('posts')
        .update({
          'title': title,
          'content': content,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', postId);
  }

  Future<void> deletePostImage(String imageId) async {
    await _client.from('post_images').delete().eq('id', imageId);
  }

  Future<Map<String, dynamic>> fetchPostById(String postId) async {
    return await _client.from('posts').select().eq('id', postId).single();
  }

  Future<List<Map<String, dynamic>>> fetchPostImages(String postId) async {
    return await _client.from('post_images').select().eq('post_id', postId);
  }
}
