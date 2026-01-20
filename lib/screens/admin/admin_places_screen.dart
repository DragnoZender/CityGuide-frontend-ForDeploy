import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'package:intl/intl.dart';

class AdminPlacesScreen extends StatefulWidget {
  const AdminPlacesScreen({super.key});

  @override
  State<AdminPlacesScreen> createState() => _AdminPlacesScreenState();
}

class _AdminPlacesScreenState extends State<AdminPlacesScreen> {
  final _apiService = ApiService();
  List<dynamic> _places = [];
  List<dynamic> _filteredPlaces = [];
  List<String> _cities = [];
  List<String> _categories = [];
  String? _selectedCity;
  String? _selectedCategory;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  Future<void> _loadPlaces() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _apiService.getAllPlaces(
        city: _selectedCity,
        category: _selectedCategory,
      );
      
      // Extract unique cities and categories
      final citiesSet = <String>{};
      final categoriesSet = <String>{};
      for (var place in data) {
        if (place['city'] != null) {
          citiesSet.add(place['city']);
        }
        if (place['category'] != null) {
          categoriesSet.add(place['category']);
        }
      }
      
      setState(() {
        _places = data;
        _filteredPlaces = data;
        _cities = citiesSet.toList()..sort();
        _categories = categoriesSet.toList()..sort();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _filterByCity(String? city) {
    setState(() {
      _selectedCity = city;
    });
    _loadPlaces();
  }

  void _filterByCategory(String? category) {
    setState(() {
      _selectedCategory = category;
    });
    _loadPlaces();
  }

  void _clearFilters() {
    setState(() {
      _selectedCity = null;
      _selectedCategory = null;
    });
    _loadPlaces();
  }

  String _formatTimestamp(String? timestamp) {
    if (timestamp == null) return 'N/A';
    try {
      // Parse UTC timestamp
      final utcDate = DateTime.parse(timestamp);
      
      // Convert to IST (UTC+5:30)
      final istDate = utcDate.add(const Duration(hours: 5, minutes: 30));
      
      // Format with IST indicator
      return '${DateFormat('MMM dd, yyyy HH:mm').format(istDate)} IST';
    } catch (e) {
      return 'Invalid date';
    }
  }

  Future<void> _deletePlace(String placeId, String placeName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Place'),
        content: Text('Are you sure you want to permanently delete "$placeName"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _apiService.deletePlace(placeId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Place deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          _loadPlaces();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 900;
    final isMediumScreen = screenWidth > 600 && screenWidth <= 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Places'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          // Category Filter
          if (_categories.isNotEmpty)
            PopupMenuButton<String>(
              icon: const Icon(Icons.category),
              tooltip: 'Filter by Category',
              onSelected: _filterByCategory,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: null,
                  child: Row(
                    children: [
                      Icon(Icons.clear, size: 20),
                      SizedBox(width: 8),
                      Text('All Categories'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                ..._categories.map((category) => PopupMenuItem(
                  value: category,
                  child: Row(
                    children: [
                      Icon(
                        Icons.category,
                        size: 20,
                        color: _selectedCategory == category ? Colors.purple : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        category,
                        style: TextStyle(
                          fontWeight: _selectedCategory == category ? FontWeight.bold : FontWeight.normal,
                          color: _selectedCategory == category ? Colors.purple : Colors.black,
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          // City Filter
          if (_cities.isNotEmpty)
            PopupMenuButton<String>(
              icon: const Icon(Icons.location_city),
              tooltip: 'Filter by City',
              onSelected: _filterByCity,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: null,
                  child: Row(
                    children: [
                      Icon(Icons.clear, size: 20),
                      SizedBox(width: 8),
                      Text('All Cities'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                ..._cities.map((city) => PopupMenuItem(
                  value: city,
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_city,
                        size: 20,
                        color: _selectedCity == city ? Colors.blue : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        city,
                        style: TextStyle(
                          fontWeight: _selectedCity == city ? FontWeight.bold : FontWeight.normal,
                          color: _selectedCity == city ? Colors.blue : Colors.black,
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter indicator
          if (_selectedCity != null || _selectedCategory != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.purple.shade50,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Row(
                    children: [
                      const Icon(Icons.filter_list, size: 20, color: Colors.purple),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            if (_selectedCity != null)
                              Chip(
                                avatar: const Icon(Icons.location_city, size: 16),
                                label: Text(_selectedCity!),
                                backgroundColor: Colors.blue.shade100,
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: () => _filterByCity(null),
                              ),
                            if (_selectedCategory != null)
                              Chip(
                                avatar: const Icon(Icons.category, size: 16),
                                label: Text(_selectedCategory!),
                                backgroundColor: Colors.purple.shade100,
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: () => _filterByCategory(null),
                              ),
                          ],
                        ),
                      ),
                      if (_selectedCity != null || _selectedCategory != null)
                        TextButton.icon(
                          onPressed: _clearFilters,
                          icon: const Icon(Icons.clear_all, size: 16),
                          label: const Text('Clear All'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          
          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error, size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            Text(_error!),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadPlaces,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _filteredPlaces.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.place_outlined, size: 64, color: Colors.grey),
                                const SizedBox(height: 16),
                                Text(
                                  _selectedCity != null || _selectedCategory != null
                                      ? 'No places found with selected filters'
                                      : 'No places found',
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadPlaces,
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 1400),
                                child: GridView.builder(
                                  padding: EdgeInsets.all(isWideScreen ? 32 : 16),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: isWideScreen ? 3 : (isMediumScreen ? 2 : 1),
                                    crossAxisSpacing: 20,
                                    mainAxisSpacing: 20,
                                    childAspectRatio: isWideScreen ? 0.85 : (isMediumScreen ? 0.8 : 1.1),
                                  ),
                                  itemCount: _filteredPlaces.length,
                                  itemBuilder: (context, index) {
                                    final place = _filteredPlaces[index];
                                    return _buildPlaceCard(place);
                                  },
                                ),
                              ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceCard(dynamic place) {
    final owner = place['ownerId'];
    final ownerName = owner != null ? owner['name'] ?? 'Unknown' : 'No Owner';
    final ownerEmail = owner != null ? owner['email'] ?? '' : '';
    
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Image with overlay info
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  place['image'] ?? '',
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                      height: 180,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image, size: 48, color: Colors.grey),
                    );
                  },
                ),
              ),
              // Rating badge
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(
                        (place['averageRating'] ?? 0.0).toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Text(
                    place['name'] ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  
                  // Category and City chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.category, size: 14),
                        label: Text(
                          place['category'] ?? 'Unknown',
                          style: const TextStyle(fontSize: 11),
                        ),
                        backgroundColor: Colors.purple.shade50,
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.zero,
                      ),
                      Chip(
                        avatar: const Icon(Icons.location_city, size: 14),
                        label: Text(
                          place['city'] ?? 'Unknown',
                          style: const TextStyle(fontSize: 11),
                        ),
                        backgroundColor: Colors.blue.shade50,
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Owner Info - Compact
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.person, size: 14, color: Colors.blue.shade700),
                            const SizedBox(width: 6),
                            Text(
                              'Owner',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ownerName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (ownerEmail.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            ownerEmail,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  // Timestamps - Compact
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTimestampRow(
                          Icons.access_time,
                          'Created',
                          _formatTimestamp(place['createdAt']),
                        ),
                        const SizedBox(height: 6),
                        _buildTimestampRow(
                          Icons.update,
                          'Updated',
                          _formatTimestamp(place['updatedAt']),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  // Description
                  Text(
                    place['description'] ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Delete Button - Fixed at bottom
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _deletePlace(place['_id'], place['name'] ?? 'this place'),
                icon: const Icon(Icons.delete, size: 18),
                label: const Text('Delete Place'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimestampRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 12, color: Colors.grey.shade600),
        const SizedBox(width: 6),
        Text(
          '$label:',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
