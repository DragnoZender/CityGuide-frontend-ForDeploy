import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/api_service.dart';

class AddPlaceScreen extends StatefulWidget {
  const AddPlaceScreen({super.key});

  @override
  State<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends State<AddPlaceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _customCategoryController = TextEditingController();
  final _customCityController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _imageController = TextEditingController();
  final _contactController = TextEditingController();
  final _websiteController = TextEditingController();
  final _noteForAdminController = TextEditingController();
  
  String? _selectedCity;
  String? _selectedCategory;
  List<String> _cities = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _isUploadingImage = false;
  bool _showCustomCategory = false;
  bool _showCustomCity = false;
  
  final List<String> _categories = [
    'Cafe',
    'Restaurant',
    'Park',
    'Museum',
    'Shopping',
    'Entertainment',
    'Hotel',
    'Temple',
    'Beach',
    'Mall',
    'Theater',
    'Garden',
    'Monument',
    'Market',
    'Other'
  ];
  
  XFile? _selectedImage;
  String? _uploadedImageUrl;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadCities();
  }

  Future<void> _loadCities() async {
    setState(() => _isLoading = true);
    try {
      final cities = await _apiService.getSubmissionCities();
      setState(() {
        _cities = [...cities, 'Other']; // Add "Other" option at the end
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading cities: $e')),
        );
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _selectedImage = image;
          _imageController.clear(); // Clear URL field if image is selected
        });
        
        // Upload image immediately
        await _uploadImage();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _uploadImage() async {
    if (_selectedImage == null) return;
    
    setState(() => _isUploadingImage = true);
    
    try {
      print('📸 Starting image upload...');
      final imageUrl = await _apiService.uploadImage(_selectedImage!);
      
      setState(() {
        _uploadedImageUrl = imageUrl;
        _isUploadingImage = false;
      });
      
      print('✅ Image uploaded: $imageUrl');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _isUploadingImage = false);
      print('❌ Upload failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitPlace() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Get the final category value
    String? finalCategory = _selectedCategory;
    if (_selectedCategory == 'Other') {
      if (_customCategoryController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a custom category')),
        );
        return;
      }
      finalCategory = _customCategoryController.text.trim();
    }
    
    // Get the final city value
    String? finalCity = _selectedCity;
    if (_selectedCity == 'Other') {
      if (_customCityController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a custom city')),
        );
        return;
      }
      finalCity = _customCityController.text.trim();
    }

    setState(() => _isSubmitting = true);

    try {
      // Use uploaded image URL if available, otherwise use URL from text field
      final imageUrl = _uploadedImageUrl ?? 
                      (_imageController.text.trim().isEmpty ? null : _imageController.text.trim());
      
      await _apiService.submitPlace({
        'name': _nameController.text.trim(),
        'category': finalCategory,
        'city': finalCity,
        'description': _descriptionController.text.trim(),
        'address': _addressController.text.trim(),
        'image': imageUrl,
        'contactNumber': _contactController.text.trim().isEmpty 
          ? null 
          : _contactController.text.trim(),
        'website': _websiteController.text.trim().isEmpty 
          ? null 
          : _websiteController.text.trim(),
        'noteForAdmin': _noteForAdminController.text.trim().isEmpty
          ? null
          : _noteForAdminController.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Place submitted successfully! Awaiting admin approval.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _customCategoryController.dispose();
    _customCityController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _imageController.dispose();
    _contactController.dispose();
    _websiteController.dispose();
    _noteForAdminController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Place'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final isWideScreen = constraints.maxWidth > 900;
                
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(isWideScreen ? 32 : 16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Submit Your Place',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Your submission will be reviewed by our admin team before being published.',
                              style: TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 24),
                            
                            if (isWideScreen)
                              _buildTwoColumnLayout()
                            else
                              _buildSingleColumnLayout(),
                            
                            const SizedBox(height: 24),
                            
                            // Submit Button
                            ElevatedButton(
                              onPressed: _isSubmitting ? null : _submitPlace,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: _isSubmitting
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Submit for Review',
                                      style: TextStyle(fontSize: 16),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildTwoColumnLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              _buildBasicInfoSection(),
              const SizedBox(height: 16),
              _buildImageSection(),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            children: [
              _buildDetailsSection(),
              const SizedBox(height: 16),
              _buildOptionalSection(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSingleColumnLayout() {
    return Column(
      children: [
        _buildBasicInfoSection(),
        const SizedBox(height: 16),
        _buildDetailsSection(),
        const SizedBox(height: 16),
        _buildImageSection(),
        const SizedBox(height: 16),
        _buildOptionalSection(),
      ],
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Place Name
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Place Name *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.place),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter place name';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        
        // Category Dropdown
        DropdownButtonFormField<String>(
          value: _selectedCategory,
          decoration: const InputDecoration(
            labelText: 'Category *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.category),
          ),
          items: _categories.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Text(category),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCategory = value;
              _showCustomCategory = value == 'Other';
              if (value != 'Other') {
                _customCategoryController.clear();
              }
            });
          },
          validator: (value) {
            if (value == null) {
              return 'Please select a category';
            }
            return null;
          },
        ),
        
        // Custom Category Field
        if (_showCustomCategory) ...[
          const SizedBox(height: 16),
          TextFormField(
            controller: _customCategoryController,
            decoration: const InputDecoration(
              labelText: 'Enter Custom Category *',
              hintText: 'e.g., Art Gallery, Spa, etc.',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.edit),
            ),
            validator: (value) {
              if (_selectedCategory == 'Other' && 
                  (value == null || value.trim().isEmpty)) {
                return 'Please enter a custom category';
              }
              return null;
            },
          ),
        ],
        const SizedBox(height: 16),
        
        // City Dropdown
        DropdownButtonFormField<String>(
          value: _selectedCity,
          decoration: const InputDecoration(
            labelText: 'City *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.location_city),
          ),
          items: _cities.map((city) {
            return DropdownMenuItem(
              value: city,
              child: Text(city),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCity = value;
              _showCustomCity = value == 'Other';
              if (value != 'Other') {
                _customCityController.clear();
              }
            });
          },
          validator: (value) {
            if (value == null) {
              return 'Please select a city';
            }
            return null;
          },
        ),
        
        // Custom City Field
        if (_showCustomCity) ...[
          const SizedBox(height: 16),
          TextFormField(
            controller: _customCityController,
            decoration: const InputDecoration(
              labelText: 'Enter City Name *',
              hintText: 'e.g., Surat, Indore, etc.',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.edit_location),
            ),
            textCapitalization: TextCapitalization.words,
            validator: (value) {
              if (_selectedCity == 'Other' && 
                  (value == null || value.trim().isEmpty)) {
                return 'Please enter a city name';
              }
              return null;
            },
          ),
        ],
      ],
    );
  }

  Widget _buildDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Description
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'Description *',
            hintText: 'Describe the place...',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.description),
          ),
          maxLines: 4,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter description';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        
        // Address
        TextFormField(
          controller: _addressController,
          decoration: const InputDecoration(
            labelText: 'Address *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.location_on),
          ),
          maxLines: 2,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter address';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildImageSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
        color: Colors.blue.shade50,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.image, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                'Place Image',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Image Preview
          if (_selectedImage != null || _uploadedImageUrl != null)
            Container(
              height: 200,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade200,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _uploadedImageUrl != null
                    ? Image.network(
                        _uploadedImageUrl!,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(child: CircularProgressIndicator());
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.error, color: Colors.red, size: 48),
                                SizedBox(height: 8),
                                Text('Failed to load image'),
                              ],
                            ),
                          );
                        },
                      )
                    : kIsWeb
                        ? Image.network(
                            _selectedImage!.path,
                            fit: BoxFit.cover,
                          )
                        : Image.file(
                            File(_selectedImage!.path),
                            fit: BoxFit.cover,
                          ),
              ),
            ),
          
          // Upload Button
          ElevatedButton.icon(
            onPressed: _isUploadingImage ? null : _pickImage,
            icon: _isUploadingImage
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.upload_file),
            label: Text(_isUploadingImage
                ? 'Uploading...'
                : _uploadedImageUrl != null
                    ? 'Change Image'
                    : 'Upload Image'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(child: Divider()),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'OR',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 12),
          
          // Image URL
          TextFormField(
            controller: _imageController,
            decoration: InputDecoration(
              labelText: 'Image URL',
              hintText: 'https://example.com/image.jpg',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.link),
              enabled: _uploadedImageUrl == null,
              helperText: _uploadedImageUrl != null 
                  ? 'Clear uploaded image to use URL'
                  : null,
            ),
            onChanged: (value) {
              if (value.isNotEmpty) {
                setState(() {
                  _selectedImage = null;
                  _uploadedImageUrl = null;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOptionalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Contact Number
        TextFormField(
          controller: _contactController,
          decoration: const InputDecoration(
            labelText: 'Contact Number (Optional)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.phone),
          ),
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        
        // Website
        TextFormField(
          controller: _websiteController,
          decoration: const InputDecoration(
            labelText: 'Website (Optional)',
            hintText: 'https://example.com',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.language),
          ),
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: 16),
        
        // Note for Admin
        TextFormField(
          controller: _noteForAdminController,
          decoration: const InputDecoration(
            labelText: 'Note for Admin (Optional)',
            hintText: 'Any additional information...',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.note),
          ),
          maxLines: 3,
        ),
      ],
    );
  }
}
