import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/home_content.dart';
import '../providers/home_content_provider.dart';

class AdminCategoryEditorScreen extends ConsumerStatefulWidget {
  const AdminCategoryEditorScreen({super.key});

  @override
  ConsumerState<AdminCategoryEditorScreen> createState() =>
      _AdminCategoryEditorScreenState();
}

class _AdminCategoryEditorScreenState
    extends ConsumerState<AdminCategoryEditorScreen> {
  final _nameController = TextEditingController();
  bool _isLoading = false;
  List<Category> _categories = [];
  String? _editingCategoryId; // Track which category is being edited

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    try {
      final service = ref.read(homeContentServiceProvider);
      final categories = await service.getCategories();
      setState(() => _categories = categories);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading categories: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _startEditing(Category category) {
    setState(() {
      _editingCategoryId = category.id;
      _nameController.text = category.name;
    });
    // Scroll to top to show the form
    Scrollable.ensureVisible(context);
  }

  void _cancelEditing() {
    setState(() {
      _editingCategoryId = null;
      _nameController.clear();
    });
  }

  Future<void> _saveCategory() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a category name')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final service = ref.read(homeContentServiceProvider);
      
      // Find existing category if editing
      Category? existingCategory;
      if (_editingCategoryId != null) {
        try {
          existingCategory = _categories.firstWhere(
            (c) => c.id == _editingCategoryId,
          );
        } catch (e) {
          // Category not found, will use default order
          existingCategory = null;
        }
      }
      
      // Create or update category (no image support)
      final category = Category(
        id: _editingCategoryId,
        name: _nameController.text,
        imageUrl: null, // Categories don't use images
        order: existingCategory?.order ?? _categories.length,
      );
      
      // Save category (create or update)
      await service.saveCategory(category);
      
      _cancelEditing();
      await _loadCategories();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_editingCategoryId != null
                ? 'Category updated successfully!'
                : 'Category saved successfully!'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Error saving category';
        if (e.toString().contains('SSL') || e.toString().contains('network')) {
          errorMessage =
              'Network error. Please check your internet connection and try again.';
        } else if (e.toString().contains('duplicate') ||
            e.toString().contains('unique')) {
          errorMessage = 'This category already exists.';
        } else {
          errorMessage = 'Error saving category: ${e.toString()}';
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
        title: const Text('Manage Categories', style: TextStyle(color: Colors.white)),
      ),
      body: _isLoading && _categories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    color: const Color(0xFF2A2A2A),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _editingCategoryId != null
                                ? 'Edit Category'
                                : 'Add New Category',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                          if (_editingCategoryId != null) ...[
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _cancelEditing,
                              child: const Text('Cancel Editing',
                                  style: TextStyle(color: Colors.red)),
                            ),
                          ],
                          const SizedBox(height: 16),
                          TextField(
                            controller: _nameController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Category Name',
                              labelStyle: TextStyle(color: Colors.white70),
                              filled: true,
                              fillColor: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _isLoading ? null : _saveCategory,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2196F3),
                            ),
                            child: Text(_editingCategoryId != null
                                ? 'Update Category'
                                : 'Save Category'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Existing Categories',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ..._categories.map((category) => Card(
                        color: const Color(0xFF2A2A2A),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: category.imageUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    category.imageUrl!,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Icon(Icons.image,
                                            color: Colors.white54),
                                  ),
                                )
                              : const Icon(Icons.category,
                                  color: Colors.white54, size: 40),
                          title: Text(category.name,
                              style: const TextStyle(color: Colors.white)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Color(0xFF2196F3)),
                                onPressed: () => _startEditing(category),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  if (category.id != null) {
                                    final service =
                                        ref.read(homeContentServiceProvider);
                                    await service.deleteCategory(category.id!);
                                    await _loadCategories();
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

