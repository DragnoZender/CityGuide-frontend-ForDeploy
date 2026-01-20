import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/place.dart';
import '../providers/places_provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class PlaceDetailScreen extends StatefulWidget {
  final Place place;

  const PlaceDetailScreen({super.key, required this.place});

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  final _apiService = ApiService();
  List<dynamic> _reviews = [];
  int _totalReviews = 0;
  double _averageRating = 0.0;
  bool _isLoadingReviews = false;
  bool _hasUserReviewed = false;
  bool _isOwner = false;
  
  // Pagination
  int _currentPage = 1;
  final int _reviewsPerPage = 5;
  bool _hasMoreReviews = false;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _loadReviews();
    _checkOwnership();
  }

  Future<void> _checkOwnership() async {
    try {
      // Get user's places to check if they own this place
      final myPlaces = await _apiService.getMyPlaces();
      setState(() {
        _isOwner = myPlaces.any((place) => place['_id'] == widget.place.id);
      });
    } catch (e) {
      // If error, assume not owner
      setState(() {
        _isOwner = false;
      });
    }
  }

  Future<void> _loadReviews({bool loadMore = false}) async {
    if (loadMore) {
      if (_isLoadingMore || !_hasMoreReviews) return;
      setState(() => _isLoadingMore = true);
    } else {
      setState(() {
        _isLoadingReviews = true;
        _currentPage = 1;
        _reviews = [];
      });
    }
    
    try {
      final data = await _apiService.getPlaceReviews(widget.place.id);
      
      // Get current user ID from auth provider
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUserId = authProvider.user?.id;
      
      final allReviews = data['reviews'] ?? [];
      final startIndex = (_currentPage - 1) * _reviewsPerPage;
      final endIndex = startIndex + _reviewsPerPage;
      final paginatedReviews = allReviews.skip(startIndex).take(_reviewsPerPage).toList();
      
      setState(() {
        if (loadMore) {
          _reviews.addAll(paginatedReviews);
          _isLoadingMore = false;
        } else {
          _reviews = paginatedReviews;
          _isLoadingReviews = false;
        }
        
        _totalReviews = data['totalReviews'] ?? 0;
        _averageRating = (data['averageRating'] ?? 0.0).toDouble();
        _hasMoreReviews = endIndex < allReviews.length;
        
        // Check if current user has already reviewed
        if (currentUserId != null) {
          _hasUserReviewed = allReviews.any((review) => 
            review['userId'] == currentUserId
          );
        }
      });
    } catch (e) {
      setState(() {
        _isLoadingReviews = false;
        _isLoadingMore = false;
      });
    }
  }
  
  void _loadMoreReviews() {
    _currentPage++;
    _loadReviews(loadMore: true);
  }

  Future<void> _showAddReviewDialog() async {
    // Check if user has already reviewed
    if (_hasUserReviewed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text('You have already reviewed this place. Each user can only submit one review.'),
              ),
            ],
          ),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 4),
        ),
      );
      return;
    }
    
    int selectedRating = 5;
    final commentController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Rate this Place'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Rating',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: List.generate(5, (index) {
    return GestureDetector(
      onTap: () {
        setDialogState(() {
          selectedRating = index + 1;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Icon(
          index < selectedRating ? Icons.star : Icons.star_border,
          size: 36,
          color: Colors.amber,
        ),
      ),
    );
  }),
),

                const SizedBox(height: 16),
                const Text(
                  'Your Review',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: commentController,
                  decoration: const InputDecoration(
                    hintText: 'Share your experience...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                  maxLength: 500,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (commentController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please write a review')),
                  );
                  return;
                }
                Navigator.pop(context, true);
                
                try {
                  final response = await _apiService.addReview(
                    widget.place.id,
                    selectedRating,
                    commentController.text.trim(),
                  );
                  
                  if (mounted) {
                    // Update local state immediately with the response data
                    final updatedPlace = response['data'];
                    setState(() {
                      _reviews = List.from(updatedPlace['reviews'] ?? []);
                      _totalReviews = updatedPlace['totalReviews'] ?? 0;
                      _averageRating = (updatedPlace['averageRating'] ?? 0.0).toDouble();
                    });
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Review added successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    
                    // Refresh the places list in the provider to update place cards
                    final placesProvider = Provider.of<PlacesProvider>(context, listen: false);
                    await placesProvider.fetchPlaces(refresh: true);
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showReplyDialog(String reviewId) async {
    final replyController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reply to Review'),
        content: TextField(
          controller: replyController,
          decoration: const InputDecoration(
            hintText: 'Write your reply...',
            border: OutlineInputBorder(),
          ),
          maxLines: 4,
          maxLength: 500,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (replyController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please write a reply')),
                );
                return;
              }
              Navigator.pop(context, true);
              
              try {
                final response = await _apiService.replyToReview(
                  widget.place.id,
                  reviewId,
                  replyController.text.trim(),
                );
                
                if (mounted) {
                  // Update local state immediately with the response data
                  final updatedPlace = response['data'];
                  setState(() {
                    _reviews = List.from(updatedPlace['reviews'] ?? []);
                  });
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Reply added successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString()),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final isWeb = MediaQuery.of(context).size.width > 900;
    final contentWidth = isWeb ? 900.0 : double.infinity;
    
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: isWeb ? 400 : 300,
            pinned: true,
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Center(
                child: Container(
                  constraints: BoxConstraints(maxWidth: contentWidth),
                  child: Image.network(
                    _getValidImageUrl(widget.place.image),
                    fit: BoxFit.cover,
                    width: double.infinity,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey.shade300,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                            color: Colors.blue,
                            strokeWidth: 3,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      print('❌ Image load error for ${widget.place.name}: $error');
                      print('   URL: ${widget.place.image}');
                      return Container(
                        color: Colors.grey.shade300,
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_not_supported,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Image not available',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            actions: [
              Consumer<PlacesProvider>(
                builder: (context, placesProvider, child) {
                  final isFavorite = placesProvider.isFavorite(widget.place.id);
                  return Container(
                    margin: EdgeInsets.only(right: isWeb ? 16 : 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey(isFavorite),
                          color: isFavorite ? Colors.red : Colors.grey.shade600,
                          size: 28,
                        ),
                      ),
                      onPressed: () async {
                        if (isFavorite) {
                          final favoriteId = placesProvider.getFavoriteId(widget.place.id);
                          if (favoriteId != null) {
                            final success = await placesProvider.removeFromFavorites(favoriteId);
                            if (success && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.heart_broken, color: Colors.white),
                                      const SizedBox(width: 8),
                                      const Text('Removed from favorites'),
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
                          final success = await placesProvider.addToFavorites(widget.place.id);
                          if (success && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    const Icon(Icons.favorite, color: Colors.white),
                                    const SizedBox(width: 8),
                                    const Text('Added to favorites'),
                                  ],
                                ),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          }
                        }
                      },
                    ),
                  );
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Center(
              child: Container(
                constraints: BoxConstraints(maxWidth: contentWidth),
                child: Padding(
                  padding: EdgeInsets.all(isWeb ? 32.0 : 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  // Title
                  Text(
                    widget.place.name,
                    style: TextStyle(
                      fontSize: isWeb ? 32 : 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Location and Category
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Colors.grey.shade600,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.place.city,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Text(
                          widget.place.category.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Description
                  Text(
                    widget.place.description,
                    style: TextStyle(
                      fontSize: isWeb ? 16 : 15,
                      height: 1.6,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  
                  // Contact Information Section
                  if (widget.place.address != null || 
                      widget.place.contactNumber != null || 
                      widget.place.website != null) ...[
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 20),
                    
                    const Text(
                      'Contact Information',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Address with Google Maps
                    if (widget.place.address != null) ...[
                      InkWell(
                        onTap: () {
                          final encodedAddress = Uri.encodeComponent(widget.place.address!);
                          final mapsUrl = 'https://www.google.com/maps/search/?api=1&query=$encodedAddress';
                          _launchURL(mapsUrl);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.location_on,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Address',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      widget.place.address!,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF2C3E50),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: Colors.blue,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    
                    // Contact Number
                    if (widget.place.contactNumber != null) ...[
                      InkWell(
                        onTap: () {
                          _launchURL('tel:${widget.place.contactNumber}');
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.phone,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Phone',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      widget.place.contactNumber!,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF2C3E50),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: Colors.green,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    
                    // Website
                    if (widget.place.website != null) ...[
                      InkWell(
                        onTap: () {
                          String url = widget.place.website!;
                          if (!url.startsWith('http://') && !url.startsWith('https://')) {
                            url = 'https://$url';
                          }
                          _launchURL(url);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.purple.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.purple.shade200),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.purple,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.language,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Website',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      widget.place.website!,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF2C3E50),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: Colors.purple,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                  
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 24),
                  
                  // Rating & Reviews Section
                  const Text(
                    'Ratings & Reviews',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Rating Summary Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(isWeb ? 24.0 : 20.0),
                      child: Column(
                        children: [
                          isWeb
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Large Rating Display
                                    Column(
                                      children: [
                                        Text(
                                          _averageRating.toStringAsFixed(1),
                                          style: const TextStyle(
                                            fontSize: 52,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF2C3E50),
                                          ),
                                        ),
                                        Row(
                                          children: List.generate(5, (index) {
                                            return Icon(
                                              index < _averageRating.floor()
                                                  ? Icons.star
                                                  : (index < _averageRating
                                                      ? Icons.star_half
                                                      : Icons.star_border),
                                              color: Colors.amber,
                                              size: 22,
                                            );
                                          }),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '$_totalReviews ${_totalReviews == 1 ? 'review' : 'reviews'}',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 48),
                                    
                                    // Rating Distribution
                                    Expanded(
                                      child: Column(
                                        children: List.generate(5, (index) {
                                          final starCount = 5 - index;
                                          final count = _reviews.where((r) => r['rating'] == starCount).length;
                                          final percentage = _totalReviews > 0 ? count / _totalReviews : 0.0;
                                          
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 3),
                                            child: Row(
                                              children: [
                                                Text(
                                                  '$starCount',
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                const Icon(Icons.star, size: 14, color: Colors.amber),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: ClipRRect(
                                                    borderRadius: BorderRadius.circular(4),
                                                    child: LinearProgressIndicator(
                                                      value: percentage,
                                                      minHeight: 8,
                                                      backgroundColor: Colors.grey.shade200,
                                                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                SizedBox(
                                                  width: 24,
                                                  child: Text(
                                                    count.toString(),
                                                    textAlign: TextAlign.right,
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      color: Colors.grey.shade600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    // Large Rating Display
                                    Column(
                                      children: [
                                        Text(
                                          _averageRating.toStringAsFixed(1),
                                          style: const TextStyle(
                                            fontSize: 52,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF2C3E50),
                                          ),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: List.generate(5, (index) {
                                            return Icon(
                                              index < _averageRating.floor()
                                                  ? Icons.star
                                                  : (index < _averageRating
                                                      ? Icons.star_half
                                                      : Icons.star_border),
                                              color: Colors.amber,
                                              size: 22,
                                            );
                                          }),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '$_totalReviews ${_totalReviews == 1 ? 'review' : 'reviews'}',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 24),
                                    
                                    // Rating Distribution
                                    Column(
                                      children: List.generate(5, (index) {
                                        final starCount = 5 - index;
                                        final count = _reviews.where((r) => r['rating'] == starCount).length;
                                        final percentage = _totalReviews > 0 ? count / _totalReviews : 0.0;
                                        
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 3),
                                          child: Row(
                                            children: [
                                              Text(
                                                '$starCount',
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              const Icon(Icons.star, size: 14, color: Colors.amber),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(4),
                                                  child: LinearProgressIndicator(
                                                    value: percentage,
                                                    minHeight: 8,
                                                    backgroundColor: Colors.grey.shade200,
                                                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              SizedBox(
                                                width: 24,
                                                child: Text(
                                                  count.toString(),
                                                  textAlign: TextAlign.right,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                          const SizedBox(height: 20),
                          
                          // Write Review Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _showAddReviewDialog,
                              icon: Icon(
                                _hasUserReviewed ? Icons.check_circle : Icons.rate_review,
                                size: 20,
                              ),
                              label: Text(
                                _hasUserReviewed ? 'You\'ve Already Reviewed' : 'Write a Review',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _hasUserReviewed ? Colors.grey : Colors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                elevation: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Reviews List
                  Text(
                    'User Reviews',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  _isLoadingReviews
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : _reviews.isEmpty
                          ? Card(
                              elevation: 1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Center(
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.rate_review_outlined,
                                        size: 56,
                                        color: Colors.grey.shade400,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'No reviews yet',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Be the first to share your experience!',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                ..._reviews.map((review) => _buildReviewCard(review)).toList(),
                                
                                // Load More Button
                                if (_hasMoreReviews) ...[
                                  const SizedBox(height: 16),
                                  Center(
                                    child: _isLoadingMore
                                        ? const Padding(
                                            padding: EdgeInsets.all(16.0),
                                            child: CircularProgressIndicator(),
                                          )
                                        : OutlinedButton.icon(
                                            onPressed: _loadMoreReviews,
                                            icon: const Icon(Icons.expand_more),
                                            label: Text(
                                              'Load More Reviews (${_totalReviews - _reviews.length} remaining)',
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 24,
                                                vertical: 12,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          ),
                                  ),
                                ],
                                
                                // End of reviews indicator
                                if (!_hasMoreReviews && _reviews.isNotEmpty) ...[
                                  const SizedBox(height: 16),
                                  Center(
                                    child: Text(
                                      'You\'ve reached the end of reviews',
                                      style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget _buildReviewCard(dynamic review) {
    final rating = review['rating'] ?? 0;
    final userName = review['userName'] ?? 'Anonymous';
    final comment = review['comment'] ?? '';
    final createdAt = review['createdAt'] != null
        ? DateTime.parse(review['createdAt'])
        : DateTime.now();
    final ownerReply = review['ownerReply'];
    final ownerReplyAt = review['ownerReplyAt'] != null
        ? DateTime.parse(review['ownerReplyAt'])
        : null;
    final reviewId = review['_id'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue,
                  radius: 20,
                  child: Text(
                    userName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          ...List.generate(5, (index) {
                            return Icon(
                              index < rating ? Icons.star : Icons.star_border,
                              size: 16,
                              color: Colors.amber,
                            );
                          }),
                          const SizedBox(width: 8),
                          Text(
                            _formatDate(createdAt),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              comment,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.grey.shade800,
              ),
            ),
            
            // Owner Reply Section
            if (ownerReply != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.store, size: 16, color: Colors.blue),
                        const SizedBox(width: 6),
                        const Text(
                          'Owner\'s Reply',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.blue,
                          ),
                        ),
                        const Spacer(),
                        if (ownerReplyAt != null)
                          Text(
                            _formatDate(ownerReplyAt),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ownerReply,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Reply Button for Owner (only if no reply yet)
            if (ownerReply == null && _isOwner) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => _showReplyDialog(reviewId),
                icon: const Icon(Icons.reply, size: 16),
                label: const Text('Reply'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.blue,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} minutes ago';
      }
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()} weeks ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Future<void> _launchURL(String url) async {
    try {
      final uri = Uri.parse(url);
      
      // Try to launch the URL
      final canLaunch = await canLaunchUrl(uri);
      
      if (canLaunch) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        // If can't launch, show error
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not open $url. Please check if you have the required app installed.'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      // Handle any errors
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening link: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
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