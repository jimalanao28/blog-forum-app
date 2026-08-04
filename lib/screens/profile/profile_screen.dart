import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_providers.dart';
import '../../models/profile.dart';
import '../../services/profile_service.dart';
import '../../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileService _profileService = ProfileService();
  final StorageService _storageService = StorageService();
  final _nameController = TextEditingController();

  Profile? _profile;
  bool _isLoading = true;
  bool _isSaving = false;
  XFile? _pickedAvatar;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final auth = context.read<AuthProvider>();
    final profile = await _profileService.fetchProfile(auth.user!.id);
    setState(() {
      _profile = profile;
      _nameController.text = profile.name ?? '';
      _isLoading = false;
    });
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _pickedAvatar = picked);
    }
  }

  Future<void> _removeAvatar() async {
    final auth = context.read<AuthProvider>();
    setState(() => _isSaving = true);
    await _profileService.removeAvatar(auth.user!.id);
    setState(() {
      _pickedAvatar = null;
      _isSaving = false;
    });
    _loadProfile();
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();

    // Update name
    await _profileService.updateName(
      auth.user!.id,
      _nameController.text.trim(),
    );

    // Upload new avatar if picked
    if (_pickedAvatar != null) {
      final urls = await _storageService.uploadImages(
        [_pickedAvatar!],
        'avatars',
        auth.user!.id,
      );
      if (urls.isNotEmpty) {
        await _profileService.updateAvatarUrl(auth.user!.id, urls.first);
      }
    }

    setState(() {
      _isSaving = false;
      _pickedAvatar = null;
    });

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile updated')));
    }
    _loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickAvatar,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundImage: _pickedAvatar != null
                          ? null // handled below via FutureBuilder overlay
                          : (_profile?.avatarUrl != null
                                    ? NetworkImage(_profile!.avatarUrl!)
                                    : null)
                                as ImageProvider?,
                      child: _pickedAvatar != null
                          ? ClipOval(
                              child: FutureBuilder<Uint8List>(
                                future: _pickedAvatar!.readAsBytes(),
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) {
                                    return const CircularProgressIndicator();
                                  }
                                  return Image.memory(
                                    snapshot.data!,
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  );
                                },
                              ),
                            )
                          : (_profile?.avatarUrl == null
                                ? const Icon(Icons.person, size: 60)
                                : null),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _pickAvatar,
                    child: const Text('Change Photo'),
                  ),
                  if (_profile?.avatarUrl != null || _pickedAvatar != null)
                    TextButton(
                      onPressed: _removeAvatar,
                      child: const Text(
                        'Remove Photo',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  const SizedBox(height: 24),
                  _isSaving
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: _saveChanges,
                          child: const Text('Save Changes'),
                        ),
                ],
              ),
            ),
    );
  }
}
