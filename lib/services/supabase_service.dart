import 'dart:io';
import 'package:path/path.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final client = Supabase.instance.client;

  /// Upload image and return public URL
  static Future<String?> uploadImage(File file) async {
    final fileExt = extension(file.path);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}$fileExt';
    final filePath = 'uploads/$fileName'; // Upload to "uploads/" folder

    try {
      // Upload file to Supabase Storage
      final response = await client.storage
          .from('post-images')
          .upload(filePath, file);

      if (response.isEmpty) {
        print('Upload failed: Empty response');
        return null;
      }

      // Get public URL of the uploaded image
      final publicUrl = client.storage
          .from('post-images')
          .getPublicUrl(filePath);

      print('Image uploaded. Public URL: $publicUrl');
      return publicUrl;
    } catch (e) {
      print('Image upload error: $e');
      return null;
    }
  }

  /// Upload multiple images and return their public URLs
  static Future<List<String>> uploadMultipleImages(List<File> files) async {
    List<String> urls = [];

    for (final file in files) {
      final fileExt = extension(file.path);
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${file.hashCode}$fileExt';
      final filePath = 'uploads/$fileName';

      try {
        // Upload file to Supabase Storage
        final response = await client.storage
            .from('post-images')
            .upload(filePath, file);

        if (response.isNotEmpty) {
          // Get public URL of the uploaded image
          final publicUrl = client.storage
              .from('post-images')
              .getPublicUrl(filePath);
          urls.add(publicUrl);
        }
      } catch (e) {
        print('Image upload error: $e');
      }
    }

    return urls;
  }

  /// Create a new post
  static Future<void> createPost(
    String title,
    String description,
    List<String> imageUrls,
    String category,
    String postedBy,
    String createdAt,
  ) async {
    try {
      await client.from('posts').insert({
        'title': title,
        'description': description,
        'image_urls': imageUrls,
        'category': category,
        'posted_by': postedBy,
        'created_at': createdAt,
      });
      print('Post created successfully');
    } catch (e) {
      print('Error creating post: $e');
    }
  }

  /// Fetch all posts (ordered by latest)
  static Future<List<dynamic>> fetchPosts() async {
    try {
      final response = await client
          .from('posts')
          .select('*')
          .order('created_at', ascending: false);
      return response;
    } catch (e) {
      print('Error fetching posts: $e');
      return [];
    }
  }

  /// Update an existing post
  static Future<void> updatePost(
    String id,
    Map<String, dynamic> updates,
  ) async {
    try {
      await client.from('posts').update(updates).eq('id', id);
      print('Post updated');
    } catch (e) {
      print('Error updating post: $e');
    }
  }

  /// Delete a post
  static Future<void> deletePost(String id) async {
    try {
      await client.from('posts').delete().eq('id', id);
      print('Post deleted');
    } catch (e) {
      print('Error deleting post: $e');
    }
  }

  /// Search posts by keyword (title, description, or category)
  static Future<List<dynamic>> searchPosts(String keyword) async {
    try {
      final response = await client
          .from('posts')
          .select('*')
          .or(
            'title.ilike.%$keyword%,description.ilike.%$keyword%,category.ilike.%$keyword%',
          )
          .order('created_at', ascending: false);
      return response;
    } catch (e) {
      print('Error searching posts: $e');
      return [];
    }
  }
}
