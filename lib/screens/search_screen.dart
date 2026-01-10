import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/places_provider.dart';
import '../widgets/place_card.dart';
import 'place_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _hasSearched = false;
  String? _selectedCity;
  double? _selectedMinRating;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      Provider.of<PlacesProvider>(context, listen: false).searchPlaces(
        query,
        city: _selectedCity,
        minRating: _selectedMinRating,
      );
      setState(() {
        _hasSearched = true;
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedCity = null;
      _selectedMinRating = null;
    });
    if (_hasSearched) {
      _performSearch();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Places'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search for places, categories...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onSubmitted: (_) => _performSearch(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _performSearch,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                      child: const Text('Search'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Filters Section
                Consumer<PlacesProvider>(
                  builder: (context, placesProvider, child) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Filters:',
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
                                    if (_hasSearched) {
                                      _performSearch();
                                    }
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
                                    if (_hasSearched) {
                                      _performSearch();
                                    }
                                  }
                                },
                                avatar: const Icon(Icons.star, size: 18),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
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

                if (!_hasSearched) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Search for places by name or category',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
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
                  padding: const EdgeInsets.all(16),
                  itemCount: placesProvider.searchResults.length,
                  itemBuilder: (context, index) {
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
              },
            ),
          ),
        ],
      ),
    );
  }
}