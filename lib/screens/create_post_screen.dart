import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/supabase_service.dart';
import '../services/notification_service.dart';
import '../models/post_model.dart';
import 'dart:io';
import '../screens/fullscreen_image_screen.dart';

class CreatePostScreen extends StatefulWidget {
  final Post? existingPost;
  const CreatePostScreen({Key? key, this.existingPost}) : super(key: key);

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final positionController = TextEditingController();
  String category = 'Announcement';
  List<String> imageUrls = [];
  final picker = ImagePicker();

  bool loading = false;
  bool uploadingImages = false;
  String? errorMessage;

  final List<String> categories = ['Announcement', 'Event', 'Emergency'];

  @override
  void initState() {
    super.initState();
    if (widget.existingPost != null) {
      final post = widget.existingPost!;
      titleController.text = post.title;
      descriptionController.text = post.description;
      category = post.category;
      imageUrls = List<String>.from(post.imageUrls);
      positionController.text = post.postedBy;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    positionController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  Future<void> savePost() async {
    setState(() => errorMessage = null);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      setState(() => loading = true);

      if (widget.existingPost == null) {
        // Create new post
        await SupabaseService.createPost(
          titleController.text.trim(),
          descriptionController.text.trim(),
          imageUrls,
          category,
          positionController.text.trim(),
          DateTime.now().toIso8601String(),
        );

        await NotificationService.showNotification(
          'New $category',
          titleController.text,
        );
      } else {
        // Update existing post
        await SupabaseService.updatePost(widget.existingPost!.id, {
          'title': titleController.text.trim(),
          'description': descriptionController.text.trim(),
          'image_urls': imageUrls,
          'category': category,
          'posted_by': positionController.text.trim(),
        });
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.existingPost == null
                ? 'Post created successfully'
                : 'Post updated successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true); // Return true to indicate success
    } catch (e) {
      setState(() => errorMessage = 'Failed to save post: ${e.toString()}');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> pickImage() async {
    try {
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);
        await _uploadImage(imageFile);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> pickMultipleImages() async {
    try {
      final pickedFiles = await picker.pickMultiImage(imageQuality: 85);

      if (pickedFiles.isNotEmpty) {
        List<File> files =
            pickedFiles.map((xfile) => File(xfile.path)).toList();
        await _uploadMultipleImages(files);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking images: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _uploadImage(File imageFile) async {
    try {
      setState(() => uploadingImages = true);

      final uploadedUrl = await SupabaseService.uploadImage(imageFile);

      if (mounted) {
        setState(() {
          if (uploadedUrl != null) {
            imageUrls.add(uploadedUrl);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Image upload failed'),
                backgroundColor: Colors.red,
              ),
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading image: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => uploadingImages = false);
    }
  }

  Future<void> _uploadMultipleImages(List<File> files) async {
    try {
      setState(() => uploadingImages = true);

      final urls = await SupabaseService.uploadMultipleImages(files);

      if (mounted) {
        setState(() {
          if (urls != null && urls.isNotEmpty) {
            imageUrls.addAll(urls);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Successfully uploaded ${urls.length} images'),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Image upload failed'),
                backgroundColor: Colors.red,
              ),
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading images: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => uploadingImages = false);
    }
  }

  void _removeImage(int index) {
    setState(() {
      imageUrls.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCreating = widget.existingPost == null;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(isCreating ? 'Create Post' : 'Edit Post'),
          elevation: 2,
          actions: [
            if (!isCreating && !loading)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete post',
                onPressed: () => _showDeleteConfirmation(),
              ),
          ],
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red.shade700),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            errorMessage!,
                            style: TextStyle(color: Colors.red.shade700),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Title field
                TextFormField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    hintText: 'Enter post title',
                    prefixIcon: const Icon(Icons.title),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) => _validateRequired(value, 'Title'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),

                // Description field
                TextFormField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    hintText: 'Enter post details',
                    prefixIcon: const Icon(Icons.description),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => _validateRequired(value, 'Description'),
                  maxLines: 5,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),

                // Position field
                TextFormField(
                  controller: positionController,
                  decoration: InputDecoration(
                    labelText: 'Your Position',
                    hintText: 'Enter your role or position',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) => _validateRequired(value, 'Position'),
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 24),

                // Category dropdown
                DropdownButtonFormField<String>(
                  value: category,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items:
                      categories.map((cat) {
                        return DropdownMenuItem(value: cat, child: Text(cat));
                      }).toList(),
                  onChanged: (val) => setState(() => category = val!),
                ),
                const SizedBox(height: 32),

                // Image section title
                const Text(
                  'Images',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                // Image buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: uploadingImages ? null : pickImage,
                        icon: const Icon(Icons.add_photo_alternate),
                        label: const Text('Add Image'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: uploadingImages ? null : pickMultipleImages,
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Add Multiple'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Upload progress indicator
                if (uploadingImages)
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    child: const Column(
                      children: [
                        LinearProgressIndicator(),
                        SizedBox(height: 8),
                        Text('Uploading images...'),
                      ],
                    ),
                  ),

                // Image preview section
                if (imageUrls.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Text(
                        'Preview (${imageUrls.length} images)',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 160,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: imageUrls.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: Stack(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (_) => FullScreenImageScreen(
                                                imageUrl: imageUrls[index],
                                              ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 160,
                                      height: 160,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                          width: 1,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          imageUrls[index],
                                          fit: BoxFit.cover,
                                          loadingBuilder: (
                                            context,
                                            child,
                                            loadingProgress,
                                          ) {
                                            if (loadingProgress == null)
                                              return child;
                                            return Center(
                                              child: CircularProgressIndicator(
                                                value:
                                                    loadingProgress
                                                                .expectedTotalBytes !=
                                                            null
                                                        ? loadingProgress
                                                                .cumulativeBytesLoaded /
                                                            loadingProgress
                                                                .expectedTotalBytes!
                                                        : null,
                                              ),
                                            );
                                          },
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return Container(
                                              color: Colors.grey.shade200,
                                              child: const Center(
                                                child: Icon(
                                                  Icons.broken_image,
                                                  size: 48,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: GestureDetector(
                                      onTap: () => _removeImage(index),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.6),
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
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 40),

                // Save button
                SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: loading ? null : savePost,
                    icon:
                        loading
                            ? Container(
                              width: 24,
                              height: 24,
                              padding: const EdgeInsets.all(2.0),
                              child: const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                            : Icon(isCreating ? Icons.add_circle : Icons.save),
                    label: Text(
                      isCreating ? 'Create Post' : 'Save Changes',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Post'),
            content: const Text(
              'Are you sure you want to delete this post? This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('CANCEL'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  try {
                    setState(() => loading = true);
                    await SupabaseService.deletePost(widget.existingPost!.id);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Post deleted successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.pop(context, true);
                  } catch (e) {
                    if (!mounted) return;
                    setState(() {
                      loading = false;
                      errorMessage = 'Failed to delete post: ${e.toString()}';
                    });
                  }
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('DELETE'),
              ),
            ],
          ),
    );
  }
}
