import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<String>> uploadImages(
    List<XFile> files,
    String bucket,
    String folder,
  ) async {
    final urls = <String>[];
    for (final file in files) {
      final bytes = await file.readAsBytes();
      final ext = file.name.contains('.') ? file.name.split('.').last : 'jpg';
      final fileName = '${const Uuid().v4()}.$ext';
      final path = '$folder/$fileName';
      await _client.storage.from(bucket).uploadBinary(path, bytes);
      urls.add(_client.storage.from(bucket).getPublicUrl(path));
    }
    return urls;
  }

  Future<void> deleteImage(String bucket, String imageUrl) async {
    // Extract the storage path from the public URL
    final uri = Uri.parse(imageUrl);
    final segments = uri.pathSegments;
    final bucketIndex = segments.indexOf(bucket);
    if (bucketIndex == -1) return;
    final path = segments.sublist(bucketIndex + 1).join('/');
    await _client.storage.from(bucket).remove([path]);
  }
}
