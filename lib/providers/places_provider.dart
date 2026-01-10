import 'package:flutter/material.dart';
import '../models/place.dart';
import '../services/api_service.dart';

class PlacesProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<String> _cities = [];
  List<Place> _places = [];
  List<Place> _favorites = [];
  List<Place> _searchResults = [];
  int _searchCurrentPage = 1;
  bool _searchHasMore = true;
  String _lastSearchKeyword = '';
  String? _lastSearchCity;
  double? _lastSearchMinRating;
  String _searchSort = 'rating';
  
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  
  String? _selectedCity;
  int _currentPage = 1;
  bool _hasMore = true;

  // Getters
  List<String> get cities => _cities;
  List<Place> get places => _places;
  List<Place> get favorites => _favorites;
  List<Place> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  String? get selectedCity => _selectedCity;
  bool get hasMore => _hasMore;
  bool get searchHasMore => _searchHasMore;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setLoadingMore(bool loading) {
    _isLoadingMore = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  // Fetch cities
  Future<void> fetchCities() async {
    try {
      _setLoading(true);
      _setError(null);
      _cities = await _apiService.getCities();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Select city and fetch places
  Future<void> selectCity(String city) async {
    _selectedCity = city;
    _currentPage = 1;
    _hasMore = true;
    await fetchPlaces(refresh: true);
  }

  // Fetch places with pagination
  Future<void> fetchPlaces({bool refresh = false}) async {
    if (refresh) {
      _places.clear();
      _currentPage = 1;
      _hasMore = true;
    }

    if (!_hasMore) return;

    try {
      if (refresh) {
        _setLoading(true);
      } else {
        _setLoadingMore(true);
      }
      
      _setError(null);

      final response = await _apiService.getPlaces(
        city: _selectedCity,
        page: _currentPage,
        limit: 10,
      );

      final newPlaces = (response['data'] as List)
          .map((json) => Place.fromJson(json))
          .toList();

      if (refresh) {
        _places = newPlaces;
      } else {
        _places.addAll(newPlaces);
      }

      _hasMore = response['pagination']['hasNext'] ?? false;
      _currentPage++;
      
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
      _setLoadingMore(false);
    }
  }

  // Search places with pagination
  Future<void> searchPlaces(String keyword, {String? city, double? minRating, String sort = 'rating', bool refresh = false}) async {
    if (refresh) {
      _searchResults.clear();
      _searchCurrentPage = 1;
      _searchHasMore = true;
    }

    if (!_searchHasMore && !refresh) return;

    try {
      if (refresh) {
        _setLoading(true);
      } else {
        _setLoadingMore(true);
      }
      _setError(null);

      // Store search parameters
      _lastSearchKeyword = keyword;
      _lastSearchCity = city;
      _lastSearchMinRating = minRating;
      _searchSort = sort;

      final response = await _apiService.searchPlaces(
        keyword: keyword,
        city: city,
        minRating: minRating,
        page: _searchCurrentPage,
        limit: 10,
        sort: sort,
      );

      final newResults = (response['data'] as List)
          .map((json) => Place.fromJson(json))
          .toList();

      if (refresh) {
        _searchResults = newResults;
      } else {
        _searchResults.addAll(newResults);
      }

      _searchHasMore = response['pagination']['hasNext'] ?? false;
      _searchCurrentPage++;
      
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
      _setLoadingMore(false);
    }
  }

  // Load more search results
  Future<void> loadMoreSearchResults() async {
    if (_lastSearchKeyword.isNotEmpty) {
      await searchPlaces(
        _lastSearchKeyword,
        city: _lastSearchCity,
        minRating: _lastSearchMinRating,
        sort: _searchSort,
        refresh: false,
      );
    }
  }

  // Get place details
  Future<Place?> getPlaceDetails(String id) async {
    try {
      return await _apiService.getPlaceById(id);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // Fetch favorites
  Future<void> fetchFavorites() async {
    try {
      _setLoading(true);
      _setError(null);
      _favorites = await _apiService.getFavorites();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Add to favorites
  Future<bool> addToFavorites(String placeId) async {
    try {
      final response = await _apiService.addFavorite(placeId);
      if (response['success']) {
        await fetchFavorites();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Remove from favorites
  Future<bool> removeFromFavorites(String favoriteId) async {
    try {
      final response = await _apiService.removeFavorite(favoriteId);
      if (response['success']) {
        _favorites.removeWhere((place) => place.favoriteId == favoriteId);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Check if place is favorite
  bool isFavorite(String placeId) {
    return _favorites.any((place) => place.id == placeId);
  }

  // Get favorite ID for a place
  String? getFavoriteId(String placeId) {
    final favorite = _favorites.firstWhere(
      (place) => place.id == placeId,
      orElse: () => Place(
        id: '',
        name: '',
        category: '',
        city: '',
        rating: 0,
        description: '',
        image: '',
        createdAt: DateTime.now(),
      ),
    );
    return favorite.favoriteId;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSearch() {
    _searchResults.clear();
    notifyListeners();
  }
}