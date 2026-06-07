import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../models/home_content.dart';
import '../providers/home_content_provider.dart';
import '../services/storage_service.dart';

class AdminBannerEditorScreen extends ConsumerStatefulWidget {
  const AdminBannerEditorScreen({super.key});

  @override
  ConsumerState<AdminBannerEditorScreen> createState() =>
      _AdminBannerEditorScreenState();
}

class _AdminBannerEditorScreenState
    extends ConsumerState<AdminBannerEditorScreen> {
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _discountController = TextEditingController();
  final _buttonTextController = TextEditingController();
  bool _isLoading = false;
  List<HomeBanner> _banners = [];
  File? _selectedImage;
  String? _editingBannerId; // Track which banner is being edited
  String? _existingImageUrl; // Track existing image URL when editing
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    _loadBanners();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _discountController.dispose();
    _buttonTextController.dispose();
    super.dispose();
  }

  Future<void> _loadBanners() async {
    setState(() => _isLoading = true);
    try {
      final service = ref.read(homeContentServiceProvider);
      final banners = await service.getBanners();
      setState(() => _banners = banners);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading banners: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _startEditing(HomeBanner banner) {
    setState(() {
      _editingBannerId = banner.id;
      _titleController.text = banner.title;
      _subtitleController.text = banner.subtitle;
      _discountController.text = banner.discount;
      _buttonTextController.text = banner.buttonText;
      _selectedImage = null;
      _existingImageUrl = banner.imageUrl;
    });
    // Scroll to top to show the form
    Scrollable.ensureVisible(context);
  }

  void _cancelEditing() {
    setState(() {
      _editingBannerId = null;
      _titleController.clear();
      _subtitleController.clear();
      _discountController.clear();
      _buttonTextController.clear();
      _selectedImage = null;
      _existingImageUrl = null;
    });
  }

  Future<void> _saveBanner() async {
    if (_titleController.text.isEmpty ||
        _subtitleController.text.isEmpty ||
        _discountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final service = ref.read(homeContentServiceProvider);
      
      // Find existing banner if editing
      HomeBanner? existingBanner;
      if (_editingBannerId != null) {
        try {
          existingBanner = _banners.firstWhere(
            (b) => b.id == _editingBannerId,
          );
        } catch (e) {
          // Banner not found, will use default order
          existingBanner = null;
        }
      }
      
      // Create or update banner
      final banner = HomeBanner(
        id: _editingBannerId,
        title: _titleController.text,
        subtitle: _subtitleController.text,
        discount: _discountController.text,
        buttonText: _buttonTextController.text.isEmpty
            ? 'Shop Now'
            : _buttonTextController.text,
        imageUrl: _existingImageUrl, // Keep existing image if not changed
        order: existingBanner?.order ?? _banners.length,
      );
      
      // Save banner (create or update)
      final savedBanner = await service.saveBanner(banner);
      
      // Upload new image if selected
      String? imageUrl = _existingImageUrl;
      if (_selectedImage != null && savedBanner.id != null) {
        try {
          imageUrl = await _storageService.uploadBannerImage(
            bannerId: savedBanner.id!,
            filePath: _selectedImage!.path,
          );
          
          // Update banner with new image URL
          if (imageUrl != null && imageUrl.isNotEmpty) {
            final updatedBanner = HomeBanner(
              id: savedBanner.id,
              title: savedBanner.title,
              subtitle: savedBanner.subtitle,
              discount: savedBanner.discount,
              buttonText: savedBanner.buttonText,
              imageUrl: imageUrl,
              order: savedBanner.order,
            );
            await service.saveBanner(updatedBanner);
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Banner saved but image upload failed. Please check storage permissions and try again.'),
                  backgroundColor: Colors.orange,
                  duration: Duration(seconds: 5),
                ),
              );
            }
          }
        } catch (uploadError) {
          if (mounted) {
            String errorMsg = 'Banner saved but image upload failed. ';
            if (uploadError.toString().contains('permission') || 
                uploadError.toString().contains('policy')) {
              errorMsg += 'Please check storage bucket permissions in Supabase.';
            } else if (uploadError.toString().contains('bucket')) {
              errorMsg += 'Storage bucket "images" may not exist. Please run the database setup script.';
            } else {
              errorMsg += 'Error: ${uploadError.toString()}';
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMsg),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 5),
              ),
            );
          }
        }
      }
      
      _cancelEditing();
      await _loadBanners();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_editingBannerId != null
                ? 'Banner updated successfully!'
                : 'Banner saved successfully!'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Error saving banner';
        if (e.toString().contains('SSL') || e.toString().contains('network')) {
          errorMessage =
              'Network error. Please check your internet connection and try again.';
        } else {
          errorMessage = 'Error saving banner: ${e.toString()}';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text('Manage Banners', style: TextStyle(color: Colors.white)),
      ),
      body: _isLoading && _banners.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Add new banner form
                  Card(
                    color: const Color(0xFF2A2A2A),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _editingBannerId != null
                                ? 'Edit Banner'
                                : 'Add New Banner',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                          if (_editingBannerId != null) ...[
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _cancelEditing,
                              child: const Text('Cancel Editing',
                                  style: TextStyle(color: Colors.red)),
                            ),
                          ],
                          const SizedBox(height: 16),
                          TextField(
                            controller: _titleController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Title (e.g., Today Only)',
                              labelStyle: TextStyle(color: Colors.white70),
                              filled: true,
                              fillColor: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _subtitleController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Subtitle (e.g., Super Discount)',
                              labelStyle: TextStyle(color: Colors.white70),
                              filled: true,
                              fillColor: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _discountController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Discount (e.g., 80% OFF)',
                              labelStyle: TextStyle(color: Colors.white70),
                              filled: true,
                              fillColor: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _buttonTextController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Button Text (default: Shop Now)',
                              labelStyle: TextStyle(color: Colors.white70),
                              filled: true,
                              fillColor: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Image picker
                          const Text('Banner Image',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              height: 150,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A1A1A),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white24,
                                  width: 1,
                                ),
                              ),
                              child: _selectedImage != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.file(
                                        _selectedImage!,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : _existingImageUrl != null
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: Image.network(
                                            _existingImageUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error,
                                                    stackTrace) =>
                                                Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Icon(
                                                    Icons.add_photo_alternate,
                                                    color: Colors.white54,
                                                    size: 48),
                                                const SizedBox(height: 8),
                                                const Text('Tap to change image',
                                                    style: TextStyle(
                                                        color: Colors.white54)),
                                              ],
                                            ),
                                          ),
                                        )
                                      : Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.add_photo_alternate,
                                                color: Colors.white54, size: 48),
                                            const SizedBox(height: 8),
                                            const Text('Tap to add image',
                                                style: TextStyle(
                                                    color: Colors.white54)),
                                          ],
                                        ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _isLoading ? null : _saveBanner,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2196F3),
                            ),
                            child: Text(_editingBannerId != null
                                ? 'Update Banner'
                                : 'Save Banner'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Existing banners
                  const Text('Existing Banners',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ..._banners.map((banner) => Card(
                        color: const Color(0xFF2A2A2A),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: banner.imageUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    banner.imageUrl!,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Icon(Icons.image,
                                            color: Colors.white54),
                                  ),
                                )
                              : const Icon(Icons.image,
                                  color: Colors.white54, size: 40),
                          title: Text(banner.title,
                              style: const TextStyle(color: Colors.white)),
                          subtitle: Text(
                            '${banner.subtitle} - ${banner.discount}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Color(0xFF2196F3)),
                                onPressed: () => _startEditing(banner),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  if (banner.id != null) {
                                    final service =
                                        ref.read(homeContentServiceProvider);
                                    await service.deleteBanner(banner.id!);
                                    await _loadBanners();
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      )),
                ],
              ),
            ),
    );
  }
}

