import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/places_provider.dart';
import '../providers/auth_provider.dart';
import '../models/place.dart';
import 'place_detail_screen.dart';
import 'my_places_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _selectedCity = 'All';
  String _sortBy = 'name'; // name, rating, recent
  List<String> _cities = ['All'];
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<PlacesProvider>(context, listen: false);
      provider.fetchFavorites();
      _loadCities();
    });
  }

  void _loadCities() {
    final provider = Provider.of<PlacesProvider>(context, listen: false);
    final uniqueCities = provider.favorites
        .map((place) => place.city)
        .toSet()
        .toList()
      ..sort();
    setState(() {
      _cities = ['All', ...uniqueCities];
    });
  }

  List<Place> _getFilteredAndSortedPlaces(List<Place> favorites) {
    // Filter by city
    var filtered = _selectedCity == 'All'
        ? favorites
        : favorites.where((place) => place.city == _selectedCity).toList();

    // Sort
    switch (_sortBy) {
      case 'rating':
        filtered.sort((a, b) => b.averageRating.compareTo(a.averageRating));
        break;
      case 'recent':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'name':
      default:
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2196F3),
              Color(0xFFE3F2FD),
            ],
            stops: [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Profile Header
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      child: Text(
                        user?.name.substring(0, 1).toUpperCase() ?? 'U',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2196F3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.name ?? 'User',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    if (user?.isAdmin ?? false) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.purple.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.admin_panel_settings, color: Colors.white, size: 16),
                            SizedBox(width: 4),
                            Text(
                              'ADMIN',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Content Section
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      
                      // My Properties Button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const MyPlacesScreen(),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.blue.shade400,
                                    Colors.blue.shade600,
                                  ],
                                ),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.business, color: Colors.white, size: 32),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'My Properties',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'Manage your approved places',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.arrow_forward_ios, color: Colors.white),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Liked Places Section
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          children: [
                            const Icon(Icons.favorite, color: Colors.red, size: 24),
                            const SizedBox(width: 8),
                            const Text(
                              'Liked Places',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            // Filter and Sort buttons
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.filter_list),
                              tooltip: 'Filter by city',
                              onSelected: (value) {
                                setState(() => _selectedCity = value);
                              },
                              itemBuilder: (context) => _cities.map((city) {
                                return PopupMenuItem(
                                  value: city,
                                  child: Row(
                                    children: [
                                      if (_selectedCity == city)
                                        const Icon(Icons.check, size: 16, color: Colors.blue),
                                      if (_selectedCity == city)
                                        const SizedBox(width: 8),
                                      Text(city),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.sort),
                              tooltip: 'Sort by',
                              onSelected: (value) {
                                setState(() => _sortBy = value);
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'name',
                                  child: Row(
                                    children: [
                                      if (_sortBy == 'name')
                                        const Icon(Icons.check, size: 16, color: Colors.blue),
                                      if (_sortBy == 'name')
                                        const SizedBox(width: 8),
                                      const Text('Name'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'rating',
                                  child: Row(
                                    children: [
                                      if (_sortBy == 'rating')
                                        const Icon(Icons.check, size: 16, color: Colors.blue),
                                      if (_sortBy == 'rating')
                                        const SizedBox(width: 8),
                                      const Text('Rating'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'recent',
                                  child: Row(
                                    children: [
                                      if (_sortBy == 'recent')
                                        const Icon(Icons.check, size: 16, color: Colors.blue),
                                      if (_sortBy == 'recent')
                                        const SizedBox(width: 8),
                                      const Text('Recently Added'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Favorites List
                      Expanded(
                        child: Consumer<PlacesProvider>(
                          builder: (context, placesProvider, child) {
                            if (placesProvider.isLoading) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            if (placesProvider.error != null) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      size: 64,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(placesProvider.error!),
                                    const SizedBox(height: 16),
                                    ElevatedButton(
                                      onPressed: () {
                                        placesProvider.fetchFavorites();
                                      },
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              );
                            }

                            if (placesProvider.favorites.isEmpty) {
                              return const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.favorite_border,
                                      size: 64,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      'No liked places yet',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Start exploring and like places!',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            // Update cities list when favorites change
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              final uniqueCities = placesProvider.favorites
                                  .map((place) => place.city)
                                  .toSet()
                                  .toList()
                                ..sort();
                              final newCities = ['All', ...uniqueCities];
                              if (newCities.length != _cities.length) {
                                setState(() => _cities = newCities);
                              }
                            });

                            final filteredPlaces = _getFilteredAndSortedPlaces(placesProvider.favorites);

                            if (filteredPlaces.isEmpty) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.filter_list_off,
                                      size: 64,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No places found in $_selectedCity',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextButton(
                                      onPressed: () {
                                        setState(() => _selectedCity = 'All');
                                      },
                                      child: const Text('Clear filter'),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return LayoutBuilder(
                              builder: (context, constraints) {
                                final screenWidth = constraints.maxWidth;
                                final isWideScreen = screenWidth > 900;
                                final isMediumScreen = screenWidth > 600 && screenWidth <= 900;

                                if (isWideScreen || isMediumScreen) {
                                  // Grid layout for web
                                  return Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(maxWidth: 1400),
                                      child: GridView.builder(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: isWideScreen ? 32 : 24,
                                          vertical: 16,
                                        ),
                                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: isWideScreen ? 3 : 2,
                                          crossAxisSpacing: 20,
                                          mainAxisSpacing: 20,
                                          childAspectRatio: 3.5,
                                        ),
                                        itemCount: filteredPlaces.length,
                                        itemBuilder: (context, index) {
                                          final place = filteredPlaces[index];
                                          return _buildFavoriteCard(context, place, placesProvider);
                                        },
                                      ),
                                    ),
                                  );
                                } else {
                                  // List layout for mobile
                                  return ListView.builder(
                                    padding: const EdgeInsets.symmetric(horizontal: 24),
                                    itemCount: filteredPlaces.length,
                                    itemBuilder: (context, index) {
                                      final place = filteredPlaces[index];
                                      return _buildFavoriteCard(context, place, placesProvider);
                                    },
                                  );
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFavoriteCard(BuildContext context, Place place, PlacesProvider placesProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PlaceDetailScreen(place: place),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  _getValidImageUrl(place.image),
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey.shade200,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    print('❌ Image load error: $error');
                    return Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image_not_supported, color: Colors.grey),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_city, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          place.city,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.star, size: 14, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          place.averageRating.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      place.category,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Remove Button
              IconButton(
                icon: const Icon(Icons.favorite, color: Colors.red),
                onPressed: () async {
                  final favoriteId = placesProvider.getFavoriteId(place.id);
                  if (favoriteId != null) {
                    await placesProvider.removeFromFavorites(favoriteId);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Removed from favorites')),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getValidImageUrl(String url) {
    if (url.isEmpty) {
      return 'https://via.placeholder.com/400x300?text=No+Image';
    }
    
    // If URL doesn't start with http/https, assume it's incomplete
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      // Check if it looks like a domain without protocol
      if (url.contains('.') && !url.contains(' ')) {
        return 'https://$url';
      }
      return 'https://via.placeholder.com/400x300?text=Invalid+URL';
    }
    
    return url;
  }
}
