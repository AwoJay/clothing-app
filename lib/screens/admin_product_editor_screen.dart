import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../models/home_content.dart';
import '../providers/home_content_provider.dart';
import '../services/storage_service.dart';

class AdminProductEditorScreen extends ConsumerStatefulWidget {
  const AdminProductEditorScreen({super.key});

  @override
  ConsumerState<AdminProductEditorScreen> createState() =>
      _AdminProductEditorScreenState();
}

class _AdminProductEditorScreenState
    extends ConsumerState<AdminProductEditorScreen> {
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _originalPriceController = TextEditingController();
  bool _isLoading = false;
  List<Product> _products = [];
  File? _selectedImage;
  String? _editingProductId; // Track which product is being edited
  String? _existingImageUrl; // Track existing image URL when editing
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _originalPriceController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final service = ref.read(homeContentServiceProvider);
      final products = await service.getProducts();
      setState(() => _products = products);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading products: $e')),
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

  void _startEditing(Product product) {
    setState(() {
      _editingProductId = product.id;
      _nameController.text = product.name;
      _categoryController.text = product.category;
      _descriptionController.text = product.description;
      _priceController.text = product.price.toStringAsFixed(2);
      _originalPriceController.text =
          product.originalPrice?.toStringAsFixed(2) ?? '';
      _selectedImage = null;
      _existingImageUrl = product.imageUrl;
    });
    // Scroll to top to show the form
    Scrollable.ensureVisible(context);
  }

  void _cancelEditing() {
    setState(() {
      _editingProductId = null;
      _nameController.clear();
      _categoryController.clear();
      _descriptionController.clear();
      _priceController.clear();
      _originalPriceController.clear();
      _selectedImage = null;
      _existingImageUrl = null;
    });
  }

  // Helper function to clean price string (remove $, commas, etc.)
  String _cleanPriceString(String priceText) {
    return priceText
        .replaceAll(RegExp(r'[\$€£¥,\s]'), '') // Remove currency symbols, commas, spaces
        .trim();
  }

  Future<void> _saveProduct() async {
    if (_nameController.text.isEmpty ||
        _categoryController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    // Clean and validate price
    final cleanedPriceText = _cleanPriceString(_priceController.text);
    final price = double.tryParse(cleanedPriceText);
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid price greater than 0'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final service = ref.read(homeContentServiceProvider);
      
      // Find existing product if editing
      Product? existingProduct;
      if (_editingProductId != null) {
        try {
          existingProduct = _products.firstWhere(
            (p) => p.id == _editingProductId,
          );
        } catch (e) {
          // Product not found, will use default order
          existingProduct = null;
        }
      }
      
      // Create or update product
      final product = Product(
        id: _editingProductId,
        name: _nameController.text,
        category: _categoryController.text,
        description: _descriptionController.text,
        price: price,
        originalPrice: _originalPriceController.text.isNotEmpty
            ? double.tryParse(_cleanPriceString(_originalPriceController.text))
            : null,
        imageUrl: _existingImageUrl, // Keep existing image if not changed
        order: existingProduct?.order ?? _products.length,
      );
      
      // Save product (create or update)
      final savedProduct = await service.saveProduct(product);
      
      // Upload new image if selected
      String? imageUrl = _existingImageUrl;
      if (_selectedImage != null && savedProduct.id != null) {
        try {
          imageUrl = await _storageService.uploadProductImage(
            productId: savedProduct.id!,
            filePath: _selectedImage!.path,
          );
          
          // Update product with new image URL
          if (imageUrl != null && imageUrl.isNotEmpty) {
            final updatedProduct = Product(
              id: savedProduct.id,
              name: savedProduct.name,
              category: savedProduct.category,
              description: savedProduct.description,
              price: savedProduct.price,
              originalPrice: savedProduct.originalPrice,
              imageUrl: imageUrl,
              order: savedProduct.order,
            );
            await service.saveProduct(updatedProduct);
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Product saved but image upload failed. Please check storage permissions and try again.'),
                  backgroundColor: Colors.orange,
                  duration: Duration(seconds: 5),
                ),
              );
            }
          }
        } catch (uploadError) {
          if (mounted) {
            String errorMsg = 'Product saved but image upload failed. ';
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
      await _loadProducts();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_editingProductId != null
                ? 'Product updated successfully!'
                : 'Product saved successfully!'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Error saving product';
        if (e.toString().contains('SSL') || e.toString().contains('network')) {
          errorMessage =
              'Network error. Please check your internet connection and try again.';
        } else {
          errorMessage = 'Error saving product: ${e.toString()}';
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
        title: const Text('Manage Products', style: TextStyle(color: Colors.white)),
      ),
      body: _isLoading && _products.isEmpty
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
                            _editingProductId != null
                                ? 'Edit Product'
                                : 'Add New Product',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                          if (_editingProductId != null) ...[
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
                              labelText: 'Product Name',
                              labelStyle: TextStyle(color: Colors.white70),
                              filled: true,
                              fillColor: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _categoryController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              labelStyle: TextStyle(color: Colors.white70),
                              filled: true,
                              fillColor: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _descriptionController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Description',
                              labelStyle: TextStyle(color: Colors.white70),
                              filled: true,
                              fillColor: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Price',
                              labelStyle: TextStyle(color: Colors.white70),
                              filled: true,
                              fillColor: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _originalPriceController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Original Price (optional)',
                              labelStyle: TextStyle(color: Colors.white70),
                              filled: true,
                              fillColor: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Image picker
                          const Text('Product Image',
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
                            onPressed: _isLoading ? null : _saveProduct,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2196F3),
                            ),
                            child: Text(_editingProductId != null
                                ? 'Update Product'
                                : 'Save Product'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Existing Products',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ..._products.map((product) => Card(
                        color: const Color(0xFF2A2A2A),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: product.imageUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    product.imageUrl!,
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
                          title: Text(product.name,
                              style: const TextStyle(color: Colors.white)),
                          subtitle: Text(
                            '${product.category} - \$${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Color(0xFF2196F3)),
                                onPressed: () => _startEditing(product),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  if (product.id != null) {
                                    final service =
                                        ref.read(homeContentServiceProvider);
                                    await service.deleteProduct(product.id!);
                                    await _loadProducts();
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

