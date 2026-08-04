import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_providers.dart';
import '../../providers/post_provider.dart';
import '../../services/post_service.dart';
import 'package:go_router/go_router.dart';

class PostFormScreen extends StatefulWidget {
  final String? postId; // null = create mode, non-null = edit mode
  const PostFormScreen({super.key, this.postId});

  @override
  State<PostFormScreen> createState() => _PostFormScreenState();
}

class _PostFormScreenState extends State<PostFormScreen> {
  final PostService _postService = PostService();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final List<XFile> _newImages = [];
  List<Map<String, dynamic>> _existingImages = []; // {id, image_url}
  final List<String> _imagesToDelete = [];
  bool _isSubmitting = false;
  bool _isLoadingPost = true;

  bool get _isEditMode => widget.postId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      _loadExistingPost();
    } else {
      _isLoadingPost = false;
    }
  }

  Future<void> _loadExistingPost() async {
    final postMap = await _postService.fetchPostById(widget.postId!);
    final images = await _postService.fetchPostImages(widget.postId!);
    setState(() {
      _titleController.text = postMap['title'];
      _contentController.text = postMap['content'];
      _existingImages = images;
      _isLoadingPost = false;
    });
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage();
    if (picked.isNotEmpty) {
      setState(() => _newImages.addAll(picked));
    }
  }

  void _removeNewImage(int index) {
    setState(() => _newImages.removeAt(index));
  }

  void _removeExistingImage(String imageId) {
    setState(() {
      _imagesToDelete.add(imageId);
      _existingImages.removeWhere((img) => img['id'] == imageId);
    });
  }

  Future<void> _submit() async {
    if (_titleController.text.trim().isEmpty ||
        _contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and content are required')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final auth = context.read<AuthProvider>();
    final postProvider = context.read<PostProvider>();
    bool success;

    if (_isEditMode) {
      success = await postProvider.updatePost(
        widget.postId!,
        _titleController.text.trim(),
        _contentController.text.trim(),
      );
      // delete removed images
      for (final imageId in _imagesToDelete) {
        await _postService.deletePostImage(imageId);
      }
      // upload new images
      if (_newImages.isNotEmpty) {
        await postProvider.addImagesToPost(widget.postId!, _newImages);
      }
    } else {
      success = await postProvider.createPost(
        _titleController.text.trim(),
        _contentController.text.trim(),
        auth.user!.id,
        _newImages,
      );
    }

    setState(() => _isSubmitting = false);

    if (success && mounted) {
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode ? 'Failed to update post' : 'Failed to create post',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingPost) {
      return Scaffold(
        appBar: AppBar(title: Text(_isEditMode ? 'Edit Post' : 'Create Post')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isEditMode ? 'Edit Post' : 'Create Post')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(labelText: 'Content'),
              maxLines: 5,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _pickImages,
              icon: const Icon(Icons.add_photo_alternate),
              label: const Text('Add Images'),
            ),
            const SizedBox(height: 12),
            if (_existingImages.isNotEmpty || _newImages.isNotEmpty)
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ..._existingImages.map(
                      (img) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Stack(
                          children: [
                            Image.network(
                              img['image_url'],
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () => _removeExistingImage(img['id']),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ..._newImages.asMap().entries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Stack(
                          children: [
                            FutureBuilder<Uint8List>(
                              future: entry.value.readAsBytes(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return const SizedBox(
                                    width: 100,
                                    height: 100,
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }
                                return Image.memory(
                                  snapshot.data!,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () => _removeNewImage(entry.key),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            _isSubmitting
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _submit,
                    child: Text(_isEditMode ? 'Save Changes' : 'Publish Post'),
                  ),
          ],
        ),
      ),
    );
  }
}
