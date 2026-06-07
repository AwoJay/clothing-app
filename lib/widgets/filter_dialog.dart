import 'package:flutter/material.dart';

class FilterOptions {
  String? gender; // 'All', 'Male', 'Female', 'Not Defined', or null
  double minPrice;
  double maxPrice;
  String? selectedCategory; // Category ID or 'All'
  Set<int> selectedRatings; // Set of ratings (4, 5)

  FilterOptions({
    this.gender,
    this.minPrice = 10.0,
    this.maxPrice = 50000.0,
    this.selectedCategory,
    Set<int>? selectedRatings,
  }) : selectedRatings = selectedRatings ?? <int>{};

  FilterOptions copyWith({
    String? gender,
    double? minPrice,
    double? maxPrice,
    String? selectedCategory,
    Set<int>? selectedRatings,
  }) {
    return FilterOptions(
      gender: gender ?? this.gender,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedRatings: selectedRatings ?? this.selectedRatings,
    );
  }

  bool get hasActiveFilters {
    return (gender != null && gender != 'All') ||
        minPrice != 10.0 ||
        maxPrice != 50000.0 ||
        (selectedCategory != null && selectedCategory != 'All') ||
        selectedRatings.isNotEmpty;
  }
}

class FilterDialog extends StatefulWidget {
  final FilterOptions initialFilters;
  final List<Map<String, String>> categories; // List of {id, name} maps

  const FilterDialog({
    super.key,
    required this.initialFilters,
    required this.categories,
  });

  @override
  State<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  late FilterOptions _filters;
  late RangeValues _priceRange;

  @override
  void initState() {
    super.initState();
    _filters = widget.initialFilters.copyWith();
    _priceRange = RangeValues(_filters.minPrice, _filters.maxPrice);
  }

  void _resetFilters() {
    setState(() {
      _filters = FilterOptions();
      _priceRange = const RangeValues(10.0, 50000.0);
    });
  }

  void _applyFilters() {
    Navigator.of(context).pop(_filters);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.9,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Header
            Row(
              children: [
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.close, color: Colors.white, size: 20),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'Filter',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 48), // Balance the close button
              ],
            ),
            const SizedBox(height: 24),

            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Gender Section
                    _buildSectionTitle('Gender'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildGenderButton('All', _filters.gender == null || _filters.gender == 'All'),
                        _buildGenderButton('Male', _filters.gender == 'Male'),
                        _buildGenderButton('Female', _filters.gender == 'Female'),
                        _buildGenderButton('Not Defined', _filters.gender == 'Not Defined'),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Price Range Section
                    _buildSectionTitle('Price Range'),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${_priceRange.start.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '\$${_priceRange.end.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    RangeSlider(
                      values: _priceRange,
                      min: 10.0,
                      max: 50000.0,
                      divisions: 100,
                      activeColor: const Color(0xFF2196F3),
                      inactiveColor: const Color(0xFF2A2A2A),
                      onChanged: (RangeValues values) {
                        setState(() {
                          _priceRange = values;
                          _filters = _filters.copyWith(
                            minPrice: values.start,
                            maxPrice: values.end,
                          );
                        });
                      },
                    ),
                    const SizedBox(height: 32),

                    // Category Section
                    _buildSectionTitle('Category'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildCategoryButton('All', null, _filters.selectedCategory == null || _filters.selectedCategory == 'All'),
                        ...widget.categories.map((category) => _buildCategoryButton(
                              category['name']!,
                              category['id'],
                              _filters.selectedCategory == category['id'],
                            )),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Reviews Section
                    _buildSectionTitle('Reviews'),
                    const SizedBox(height: 12),
                    _buildRatingOption(5),
                    const SizedBox(height: 12),
                    _buildRatingOption(4),
                  ],
                ),
              ),
            ),

            // Footer Buttons
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _resetFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2A2A2A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Reset',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2196F3),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Apply',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildGenderButton(String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _filters = _filters.copyWith(
            gender: label == 'All' ? null : label,
          );
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2196F3) : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryButton(String label, String? categoryId, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _filters = _filters.copyWith(
            selectedCategory: label == 'All' ? null : categoryId,
          );
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2196F3) : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildRatingOption(int rating) {
    final isSelected = _filters.selectedRatings.contains(rating);
    return GestureDetector(
      onTap: () {
        setState(() {
          final newRatings = Set<int>.from(_filters.selectedRatings);
          if (isSelected) {
            newRatings.remove(rating);
          } else {
            newRatings.add(rating);
          }
          _filters = _filters.copyWith(selectedRatings: newRatings);
        });
      },
      child: Row(
        children: [
          // Stars
          Row(
            children: List.generate(5, (index) {
              if (index < rating) {
                return const Icon(
                  Icons.star,
                  color: Colors.amber,
                  size: 20,
                );
              } else {
                return const Icon(
                  Icons.star_border,
                  color: Colors.grey,
                  size: 20,
                );
              }
            }),
          ),
          const SizedBox(width: 8),
          Text(
            rating.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          // Checkbox
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF2196F3) : Colors.transparent,
              border: Border.all(
                color: isSelected ? const Color(0xFF2196F3) : Colors.white54,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            child: isSelected
                ? const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

