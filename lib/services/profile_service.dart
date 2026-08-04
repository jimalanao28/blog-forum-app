import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';

class ProfileService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<Profile> fetchProfile(String userId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return Profile.fromMap(data);
  }

  Future<void> updateName(String userId, String name) async {
    await _client.from('profiles').update({'name': name}).eq('id', userId);
  }

  Future<void> updateAvatarUrl(String userId, String avatarUrl) async {
    await _client
        .from('profiles')
        .update({'avatar_url': avatarUrl})
        .eq('id', userId);
  }

  Future<void> removeAvatar(String userId) async {
    await _client
        .from('profiles')
        .update({'avatar_url': null})
        .eq('id', userId);
  }
}
