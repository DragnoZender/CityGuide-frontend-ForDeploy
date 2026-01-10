import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/places_provider.dart';
import '../providers/auth_provider.dart';
import 'places_screen.dart';
import 'profile_screen.dart';
import 'place_detail_screen.dart';
import 'auth/login_screen.dart';
import 'add_place_screen.dart';
import 'my_submissions_screen.dart';
import 'admin/admin_dashboard_screen.dart';
import '../widgets/place_card.dart';

class CitiesScreen extends StatefulWidget {
  const CitiesScreen({super.key});

  @override
  State<CitiesScreen> createState() => _CitiesScreenState();
}

class _CitiesScreenState extends State<CitiesScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String? _selectedCity;
  double? _selectedMinRating;
  String _selectedSort = 'rating';
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> cityData = [
    {'name': 'Mumbai', 'icon': Icons.location_city, 'color': const Color(0xFF2196F3)},
    {'name': 'Delhi', 'icon': Icons.account_balance, 'color': const Color(0xFF4CAF50)},
    {'name': 'Bangalore', 'icon': Icons.computer, 'color': const Color(0xFF9C27B0)},
    {'name': 'Chennai', 'icon': Icons.directions_boat, 'color': const Color(0xFFFF9800)},
    {'name': 'Pune', 'icon': Icons.school, 'color': const Color(0xFFF44336)},
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _scrollController.addListener(_onScroll);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PlacesProvider>(context, listen: false).fetchCities();
      _animationController.forward();
    });
  }

  void _onScroll() {
    if (_isSearching && _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      final placesProvider = Provider.of<PlacesProvider>(context, listen: false);
      if (!placesProvider.isLoadingMore && placesProvider.searchHasMore) {
        placesProvider.loadMoreSearchResults();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      Provider.of<PlacesProvider>(context, listen: false).searchPlaces(
        query,
        city: _selectedCity,
        minRating: _selectedMinRating,
        sort: _selectedSort,
        refresh: true,
      );
      setState(() {
        _isSearching = true;
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
      _selectedCity = null;
      _selectedMinRating = null;
      _selectedSort = 'rating';
    });
    Provider.of<PlacesProvider>(context, listen: false).clearSearch();
  }

  void _clearFilters() {
    setState(() {
      _selectedCity = null;
      _selectedMinRating = null;
    });
    if (_isSearching) {
      _performSearch();
    }
  }

  @override
  Widget build(BuildContext context) {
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
              // Custom App Bar
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.location_city,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Consumer<AuthProvider>(
                            builder: (context, authProvider, child) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'CityGuide',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    authProvider.user != null 
                                        ? 'Welcome, ${authProvider.user!.name}!'
                                        : 'Choose your destination',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.more_vert, color: Colors.white),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onSelected: (value) async {
                            final authProvider = Provider.of<AuthProvider>(context, listen: false);
                            
                            if (value == 'admin_dashboard') {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const AdminDashboardScreen(),
                                ),
                              );
                            } else if (value == 'add_place') {
                              final result = await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const AddPlaceScreen(),
                                ),
                              );
                              if (result == true) {
                                // Refresh if needed
                              }
                            } else if (value == 'my_submissions') {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const MySubmissionsScreen(),
                                ),
                              );
                            } else if (value == 'profile') {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  pageBuilder: (context, animation, secondaryAnimation) =>
                                      const ProfileScreen(),
                                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                    return SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(1.0, 0.0),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    );
                                  },
                                ),
                              );
                            } else if (value == 'logout') {
                              await authProvider.logout();
                              if (mounted) {
                                Navigator.of(context).pushReplacement(
                                  PageRouteBuilder(
                                    pageBuilder: (context, animation, secondaryAnimation) =>
                                        const LoginScreen(),
                                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                      return FadeTransition(opacity: animation, child: child);
                                    },
                                  ),
                                );
                              }
                            }
                          },
                          itemBuilder: (context) {
                            final authProvider = Provider.of<AuthProvider>(context, listen: false);
                            final isAdmin = authProvider.user?.isAdmin ?? false;
                            
                            // If admin, show only admin dashboard and logout
                            if (isAdmin) {
                              return [
                                const PopupMenuItem(
                                  value: 'admin_dashboard',
                                  child: Row(
                                    children: [
                                      Icon(Icons.admin_panel_settings, color: Colors.purple),
                                      SizedBox(width: 12),
                                      Text('Admin Dashboard'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'logout',
                                  child: Row(
                                    children: [
                                      Icon(Icons.logout, color: Colors.grey),
                                      SizedBox(width: 12),
                                      Text('Logout'),
                                    ],
                                  ),
                                ),
                              ];
                            }
                            
                            // Regular user menu
                            return [
                              const PopupMenuItem(
                                value: 'add_place',
                                child: Row(
                                  children: [
                                    Icon(Icons.add_location, color: Colors.blue),
                                    SizedBox(width: 12),
                                    Text('Add Place'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'my_submissions',
                                child: Row(
                                  children: [
                                    Icon(Icons.list_alt, color: Colors.orange),
                                    SizedBox(width: 12),
                                    Text('My Submissions'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'profile',
                                child: Row(
                                  children: [
                                    Icon(Icons.person, color: Colors.green),
                                    SizedBox(width: 12),
                                    Text('My Profile'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'logout',
                                child: Row(
                                  children: [
                                    Icon(Icons.logout, color: Colors.grey),
                                    SizedBox(width: 12),
                                    Text('Logout'),
                                  ],
                                ),
                              ),
                            ];
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Search Bar
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search places, categories...',
                          prefixIcon: const Icon(Icons.search, color: Colors.blue),
                          suffixIcon: _isSearching
                              ? IconButton(
                                  icon: const Icon(Icons.clear, color: Colors.grey),
                                  onPressed: _clearSearch,
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        onSubmitted: (_) => _performSearch(),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Cities Grid or Search Results
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Consumer<PlacesProvider>(
                    builder: (context, placesProvider, child) {
                      // Show search results if searching
                      if (_isSearching) {
                        return Column(
                          children: [
                            // Filters Section
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Text(
                                        'Filters & Sort:',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (_selectedCity != null || _selectedMinRating != null)
                                        TextButton.icon(
                                          onPressed: _clearFilters,
                                          icon: const Icon(Icons.clear, size: 16),
                                          label: const Text('Clear'),
                                          style: TextButton.styleFrom(
                                            foregroundColor: Colors.red,
                                            padding: const EdgeInsets.symmetric(horizontal: 8),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        // City Filter
                                        FilterChip(
                                          label: Text(_selectedCity ?? 'All Cities'),
                                          selected: _selectedCity != null,
                                          onSelected: (selected) async {
                                            if (placesProvider.cities.isEmpty) {
                                              await placesProvider.fetchCities();
                                            }
                                            if (!mounted) return;
                                            
                                            final city = await showDialog<String>(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title: const Text('Select City'),
                                                content: SizedBox(
                                                  width: double.maxFinite,
                                                  child: ListView(
                                                    shrinkWrap: true,
                                                    children: [
                                                      ListTile(
                                                        title: const Text('All Cities'),
                                                        onTap: () => Navigator.pop(context, null),
                                                      ),
                                                      ...placesProvider.cities.map((city) => ListTile(
                                                        title: Text(city),
                                                        onTap: () => Navigator.pop(context, city),
                                                      )),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                            
                                            if (city != null || city == null && _selectedCity != null) {
                                              setState(() {
                                                _selectedCity = city;
                                              });
                                              _performSearch();
                                            }
                                          },
                                          avatar: const Icon(Icons.location_city, size: 18),
                                        ),
                                        const SizedBox(width: 8),
                                        // Rating Filter
                                        FilterChip(
                                          label: Text(_selectedMinRating != null 
                                            ? '${_selectedMinRating!.toStringAsFixed(1)}+ ⭐' 
                                            : 'Any Rating'),
                                          selected: _selectedMinRating != null,
                                          onSelected: (selected) async {
                                            final rating = await showDialog<double>(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title: const Text('Minimum Rating'),
                                                content: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    ListTile(
                                                      title: const Text('Any Rating'),
                                                      onTap: () => Navigator.pop(context, null),
                                                    ),
                                                    ListTile(
                                                      title: const Text('4.5+ ⭐'),
                                                      onTap: () => Navigator.pop(context, 4.5),
                                                    ),
                                                    ListTile(
                                                      title: const Text('4.0+ ⭐'),
                                                      onTap: () => Navigator.pop(context, 4.0),
                                                    ),
                                                    ListTile(
                                                      title: const Text('3.5+ ⭐'),
                                                      onTap: () => Navigator.pop(context, 3.5),
                                                    ),
                                                    ListTile(
                                                      title: const Text('3.0+ ⭐'),
                                                      onTap: () => Navigator.pop(context, 3.0),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                            
                                            if (rating != null || rating == null && _selectedMinRating != null) {
                                              setState(() {
                                                _selectedMinRating = rating;
                                              });
                                              _performSearch();
                                            }
                                          },
                                          avatar: const Icon(Icons.star, size: 18),
                                        ),
                                        const SizedBox(width: 8),
                                        // Sort Option
                                        FilterChip(
                                          label: Text(_selectedSort == 'rating' ? 'Sort: Rating' : 'Sort: Name'),
                                          selected: true,
                                          onSelected: (selected) async {
                                            final sort = await showDialog<String>(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title: const Text('Sort By'),
                                                content: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    ListTile(
                                                      title: const Text('Rating (High to Low)'),
                                                      leading: _selectedSort == 'rating' 
                                                        ? const Icon(Icons.check, color: Colors.blue)
                                                        : null,
                                                      onTap: () => Navigator.pop(context, 'rating'),
                                                    ),
                                                    ListTile(
                                                      title: const Text('Name (A to Z)'),
                                                      leading: _selectedSort == 'name' 
                                                        ? const Icon(Icons.check, color: Colors.blue)
                                                        : null,
                                                      onTap: () => Navigator.pop(context, 'name'),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                            
                                            if (sort != null && sort != _selectedSort) {
                                              setState(() {
                                                _selectedSort = sort;
                                              });
                                              _performSearch();
                                            }
                                          },
                                          avatar: const Icon(Icons.sort, size: 18),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Search Results
                            Expanded(
                              child: _buildSearchResults(placesProvider),
                            ),
                          ],
                        );
                      }
                      
                      // Show cities grid when not searching
                      return _buildCitiesGrid(placesProvider);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCitiesGrid(PlacesProvider placesProvider) {
    if (placesProvider.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading cities...'),
          ],
        ),
      );
    }

    if (placesProvider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red.shade400,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              placesProvider.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                placesProvider.fetchCities();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (placesProvider.cities.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_off,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No cities available',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
          ),
          itemCount: placesProvider.cities.length,
          itemBuilder: (context, index) {
            final city = placesProvider.cities[index];
            final cityInfo = cityData.firstWhere(
              (data) => data['name'] == city,
              orElse: () => cityData[0],
            );
            
            return AnimatedContainer(
              duration: Duration(milliseconds: 300 + (index * 100)),
              curve: Curves.easeOutBack,
              child: Hero(
                tag: 'city_$city',
                child: Card(
                  elevation: 8,
                  shadowColor: cityInfo['color'].withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) =>
                              PlacesScreen(city: city),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            return SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(1.0, 0.0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            );
                          },
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            cityInfo['color'],
                            cityInfo['color'].withOpacity(0.7),
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              cityInfo['icon'],
                              size: 32,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            city,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Explore places',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchResults(PlacesProvider placesProvider) {
    if (placesProvider.isLoading && placesProvider.searchResults.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (placesProvider.error != null && placesProvider.searchResults.isEmpty) {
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
            Text(
              placesProvider.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _performSearch,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (placesProvider.searchResults.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No places found',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: placesProvider.searchResults.length + (placesProvider.searchHasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == placesProvider.searchResults.length) {
          // Loading indicator at the bottom
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: placesProvider.isLoadingMore
                  ? const CircularProgressIndicator()
                  : const SizedBox.shrink(),
            ),
          );
        }

        final place = placesProvider.searchResults[index];
        return PlaceCard(
          place: place,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => PlaceDetailScreen(place: place),
              ),
            );
          },
          onFavoriteToggle: () async {
            if (placesProvider.isFavorite(place.id)) {
              final favoriteId = placesProvider.getFavoriteId(place.id);
              if (favoriteId != null) {
                await placesProvider.removeFromFavorites(favoriteId);
              }
            } else {
              await placesProvider.addToFavorites(place.id);
            }
          },
          isFavorite: placesProvider.isFavorite(place.id),
        );
      },
    );
  }
}