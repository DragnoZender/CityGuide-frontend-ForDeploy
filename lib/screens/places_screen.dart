import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/places_provider.dart';
import '../widgets/place_card.dart';
import 'place_detail_screen.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';

class PlacesScreen extends StatefulWidget {
  final String city;

  const PlacesScreen({super.key, required this.city});

  @override
  State<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<PlacesScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final placesProvider = Provider.of<PlacesProvider>(
        context,
        listen: false,
      );
      placesProvider.selectCity(widget.city);
      placesProvider.fetchFavorites();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        Provider.of<PlacesProvider>(context, listen: false).fetchPlaces();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Places in ${widget.city}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<PlacesProvider>(
        builder: (context, placesProvider, child) {
          if (placesProvider.isLoading && placesProvider.places.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (placesProvider.error != null && placesProvider.places.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    placesProvider.error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      placesProvider.fetchPlaces(refresh: true);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (placesProvider.places.isEmpty) {
            return const Center(
              child: Text(
                'No places found in this city',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => placesProvider.fetchPlaces(refresh: true),
            child: GridView.builder(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(context).padding.bottom + 80,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 300,
              ),
              itemCount:
                  placesProvider.places.length +
                  (placesProvider.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == placesProvider.places.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final place = placesProvider.places[index];
                return PlaceCard(
                  place: place,
                  onTap: () {
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            PlaceDetailScreen(place: place),
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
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
                  onFavoriteToggle: () async {
                    final isFavorite = placesProvider.isFavorite(place.id);

                    if (isFavorite) {
                      final favoriteId = placesProvider.getFavoriteId(place.id);
                      if (favoriteId != null) {
                        final success = await placesProvider
                            .removeFromFavorites(favoriteId);
                        if (success && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(
                                    Icons.heart_broken,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  Text('Removed "${place.name}" '),
                                ],
                              ),
                              backgroundColor: Colors.orange,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        }
                      }
                    } else {
                      final success = await placesProvider.addToFavorites(
                        place.id,
                      );
                      if (success && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.favorite, color: Colors.white),
                                const SizedBox(width: 6),
                                Text('Added to Favourite'),
                              ],
                            ),
                            backgroundColor: Colors.green,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            action: SnackBarAction(
                              label: 'View',
                              textColor: Colors.white,
                              onPressed: () {
                                Navigator.of(context).push(
                                  PageRouteBuilder(
                                    pageBuilder:
                                        (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                        ) => const FavoritesScreen(),
                                    transitionsBuilder:
                                        (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                          child,
                                        ) {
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
                            ),
                          ),
                        );
                      }
                    }
                  },
                  isFavorite: placesProvider.isFavorite(place.id),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
