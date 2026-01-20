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

class _CitiesScreenState extends State<CitiesScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isSearching = false;
  String? _selectedCity;
  double? _selectedMinRating;
  String _selectedSort = 'rating';

  final List<Map<String, dynamic>> cityData = [
    {'name': 'Mumbai', 'icon': Icons.location_city, 'color': Color(0xFF2196F3)},
    {'name': 'Delhi', 'icon': Icons.account_balance, 'color': Color(0xFF4CAF50)},
    {'name': 'Bangalore', 'icon': Icons.computer, 'color': Color(0xFF9C27B0)},
    {'name': 'Chennai', 'icon': Icons.directions_boat, 'color': Color(0xFFFF9800)},
    {'name': 'Pune', 'icon': Icons.school, 'color': Color(0xFFF44336)},
  ];

  @override
  void initState() {
    super.initState();

    _animationController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation =
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PlacesProvider>(context, listen: false).fetchCities();
      _animationController.forward();
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_isSearching &&
        _scrollController.position.pixels >
            _scrollController.position.maxScrollExtent - 200) {
      final provider = Provider.of<PlacesProvider>(context, listen: false);
      if (!provider.isLoadingMore && provider.searchHasMore) {
        provider.loadMoreSearchResults();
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
    if (query.isEmpty) return;

    Provider.of<PlacesProvider>(context, listen: false).searchPlaces(
      query,
      city: _selectedCity,
      minRating: _selectedMinRating,
      sort: _selectedSort,
      refresh: true,
    );

    setState(() => _isSearching = true);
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

  int _gridCount(double width) {
    if (width >= 1100) return 4;
    if (width >= 800) return 3;
    return 2;
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2196F3), Color(0xFFE3F2FD)],
            stops: [0, 0.25],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Consumer<PlacesProvider>(
                        builder: (_, provider, __) {
                          return _isSearching
                              ? _buildSearchResults(provider)
                              : _buildCities(provider);
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HEADER =================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.location_city, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  const Text(
                    'CityGuide',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const Spacer(),
                  Consumer<AuthProvider>(
                    builder: (_, auth, __) => Text(
                      auth.user != null ? 'Hello, ${auth.user!.name}' : '',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _buildMenu(),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 8),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onSubmitted: (_) => _performSearch(),
                  decoration: InputDecoration(
                    hintText: 'Search places, categories...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _isSearching
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: _clearSearch,
                          )
                        : null,
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenu() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.white),
      onSelected: (value) async {
        final auth = Provider.of<AuthProvider>(context, listen: false);

        switch (value) {
          case 'admin':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
            break;
          case 'add':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AddPlaceScreen()));
            break;
          case 'subs':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const MySubmissionsScreen()));
            break;
          case 'profile':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()));
            break;
          case 'logout':
            await auth.logout();
            if (mounted) {
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()));
            }
            break;
        }
      },
      itemBuilder: (_) {
        final auth = Provider.of<AuthProvider>(context, listen: false);
        final isAdmin = auth.user?.isAdmin ?? false;

        if (isAdmin) {
          return [
            const PopupMenuItem(value: 'admin', child: Text('Admin Dashboard')),
            const PopupMenuItem(value: 'logout', child: Text('Logout')),
          ];
        }

        return const [
          PopupMenuItem(value: 'add', child: Text('Add Place')),
          PopupMenuItem(value: 'subs', child: Text('My Submissions')),
          PopupMenuItem(value: 'profile', child: Text('Profile')),
          PopupMenuItem(value: 'logout', child: Text('Logout')),
        ];
      },
    );
  }

  // ================= CITIES =================

  Widget _buildCities(PlacesProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: LayoutBuilder(
        builder: (_, constraints) {
          return GridView.builder(
            padding: const EdgeInsets.all(24),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _gridCount(constraints.maxWidth),
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: 1.15,
            ),
            itemCount: provider.cities.length,
            itemBuilder: (_, index) {
              final city = provider.cities[index];
              final info = cityData.firstWhere(
                (e) => e['name'] == city,
                orElse: () => cityData.first,
              );

              return Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlacesScreen(city: city),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [
                          info['color'],
                          info['color'].withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(info['icon'], size: 36, color: Colors.white),
                        const SizedBox(height: 12),
                        Text(
                          city,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ================= SEARCH RESULTS =================

  Widget _buildSearchResults(PlacesProvider provider) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(24),
      itemCount:
          provider.searchResults.length + (provider.searchHasMore ? 1 : 0),
      itemBuilder: (_, index) {
        if (index == provider.searchResults.length) {
          return const Center(child: CircularProgressIndicator());
        }

        final place = provider.searchResults[index];
        return PlaceCard(
          place: place,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => PlaceDetailScreen(place: place)),
          ),
          isFavorite: provider.isFavorite(place.id),
          onFavoriteToggle: () async {
            if (provider.isFavorite(place.id)) {
              final favId = provider.getFavoriteId(place.id);
              if (favId != null) {
                await provider.removeFromFavorites(favId);
              }
            } else {
              await provider.addToFavorites(place.id);
            }
          },
        );
      },
    );
  }
}
