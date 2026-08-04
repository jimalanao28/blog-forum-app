import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_providers.dart';
import '../../providers/post_provider.dart';
import '../../providers/comment_providers.dart';
import '../../models/post.dart';
import '../../models/comment.dart';
import '../../services/post_service.dart';
import '../../services/comment_service.dart';
import 'package:go_router/go_router.dart';

class PostDetailScreen extends StatefulWidget {
  final String postId;
  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final PostService _postService = PostService();
  final CommentService _commentService = CommentService();
  Post? _post;
  bool _isLoading = true;

  final _commentController = TextEditingController();
  final List<XFile> _commentImages = [];
  bool _isPostingComment = false;

  @override
  void initState() {
    super.initState();
    _loadPost();
    Future.microtask(
      () => context.read<CommentProvider>().loadComments(widget.postId),
    );
  }

  Future<void> _loadPost() async {
    final postMap = await _postService.fetchPostById(widget.postId);
    final imagesData = await _postService.fetchPostImages(widget.postId);
    final images = imagesData.map((img) => img['image_url'] as String).toList();
    setState(() {
      _post = Post.fromMap(postMap, images);
      _isLoading = false;
    });
  }

  Future<void> _deletePost() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text('Are you sure you want to delete this post?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      final success = await context.read<PostProvider>().deletePost(
        widget.postId,
      );
      if (success && mounted) context.pop();
    }
  }

  Future<void> _pickCommentImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage();
    if (picked.isNotEmpty) {
      setState(() => _commentImages.addAll(picked));
    }
  }

  Future<void> _submitComment() async {
    if (_commentController.text.trim().isEmpty) return;
    setState(() => _isPostingComment = true);
    final auth = context.read<AuthProvider>();
    await context.read<CommentProvider>().addComment(
      widget.postId,
      auth.user!.id,
      _commentController.text.trim(),
      _commentImages,
    );
    _commentController.clear();
    setState(() {
      _commentImages.clear();
      _isPostingComment = false;
    });
  }

  Future<void> _editCommentSheet(Comment comment) async {
    final contentController = TextEditingController(text: comment.content);
    List<Map<String, dynamic>> existingImages = await _commentService
        .fetchCommentImages(comment.id);
    final List<String> imageIdsToDelete = [];
    final List<XFile> newImages = [];

    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Edit Comment',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: contentController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Images'),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 80,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          ...existingImages.map(
                            (img) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Stack(
                                children: [
                                  Image.network(
                                    img['image_url'],
                                    width: 70,
                                    height: 70,
                                    fit: BoxFit.cover,
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: () {
                                        setSheetState(() {
                                          imageIdsToDelete.add(img['id']);
                                          existingImages = existingImages
                                              .where(
                                                (i) => i['id'] != img['id'],
                                              )
                                              .toList();
                                        });
                                      },
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          ...newImages.asMap().entries.map(
                            (entry) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Stack(
                                children: [
                                  FutureBuilder<Uint8List>(
                                    future: entry.value.readAsBytes(),
                                    builder: (context, snapshot) {
                                      if (!snapshot.hasData) {
                                        return const SizedBox(
                                          width: 70,
                                          height: 70,
                                        );
                                      }
                                      return Image.memory(
                                        snapshot.data!,
                                        width: 70,
                                        height: 70,
                                        fit: BoxFit.cover,
                                      );
                                    },
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: () {
                                        setSheetState(
                                          () => newImages.removeAt(entry.key),
                                        );
                                      },
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickMultiImage();
                              if (picked.isNotEmpty) {
                                setSheetState(() => newImages.addAll(picked));
                              }
                            },
                            child: Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                              ),
                              child: const Icon(Icons.add_photo_alternate),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            final navigator = Navigator.of(sheetContext);
                            await context
                                .read<CommentProvider>()
                                .updateCommentWithImages(
                                  widget.postId,
                                  comment.id,
                                  contentController.text.trim(),
                                  imageIdsToDelete,
                                  newImages,
                                );
                            navigator.pop();
                          },
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteComment(String commentId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Comment'),
        content: const Text('Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<CommentProvider>().deleteComment(
        widget.postId,
        commentId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final commentProvider = context.watch<CommentProvider>();
    final isOwner = _post != null && auth.user?.id == _post!.userId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
        actions: [
          if (isOwner) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                await context.push('/posts/${widget.postId}/edit');
                _loadPost();
              },
            ),
            IconButton(icon: const Icon(Icons.delete), onPressed: _deletePost),
          ],
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_post!.imageUrls.isNotEmpty)
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _post!.imageUrls.length,
                      itemBuilder: (context, i) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Image.network(
                          _post!.imageUrls[i],
                          width: 220,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  _post!.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(_post!.content),
                const SizedBox(height: 24),
                const Divider(),
                const Text(
                  'Comments',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                if (auth.isLoggedIn) ...[
                  TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(
                      labelText: 'Write a comment...',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: _pickCommentImages,
                        icon: const Icon(Icons.image),
                        label: const Text('Add Images'),
                      ),
                    ],
                  ),
                  if (_commentImages.isNotEmpty)
                    SizedBox(
                      height: 70,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _commentImages.length,
                        itemBuilder: (context, i) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Stack(
                            children: [
                              FutureBuilder<Uint8List>(
                                future: _commentImages[i].readAsBytes(),
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) {
                                    return const SizedBox(
                                      width: 60,
                                      height: 60,
                                    );
                                  }
                                  return Image.memory(
                                    snapshot.data!,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  );
                                },
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () => setState(
                                    () => _commentImages.removeAt(i),
                                  ),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  _isPostingComment
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                          onPressed: _submitComment,
                          child: const Text('Post Comment'),
                        ),
                  const SizedBox(height: 20),
                ] else
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Log in to leave a comment.'),
                  ),

                if (commentProvider.isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  ...commentProvider.comments.map((comment) {
                    final isCommentOwner = auth.user?.id == comment.userId;
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text(comment.content)),
                                if (isCommentOwner)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 18),
                                        onPressed: () =>
                                            _editCommentSheet(comment),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          size: 18,
                                        ),
                                        onPressed: () =>
                                            _deleteComment(comment.id),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            if (comment.imageUrls.isNotEmpty)
                              SizedBox(
                                height: 70,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: comment.imageUrls.length,
                                  itemBuilder: (context, i) => Padding(
                                    padding: const EdgeInsets.only(
                                      right: 6,
                                      top: 6,
                                    ),
                                    child: Image.network(
                                      comment.imageUrls[i],
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}
