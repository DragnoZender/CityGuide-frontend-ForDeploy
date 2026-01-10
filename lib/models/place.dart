class Place {
  final String id;
  final String name;
  final String category;
  final String city;
  final double rating;
  final String description;
  final String image;
  final DateTime createdAt;
  final double averageRating;
  final int totalReviews;
  final String? address;
  final String? contactNumber;
  final String? website;
  String? favoriteId; // For favorites management

  Place({
    required this.id,
    required this.name,
    required this.category,
    required this.city,
    required this.rating,
    required this.description,
    required this.image,
    required this.createdAt,
    double? averageRating,
    int? totalReviews,
    this.address,
    this.contactNumber,
    this.website,
    this.favoriteId,
  }) : averageRating = averageRating ?? rating,
       totalReviews = totalReviews ?? 0;

  factory Place.fromJson(Map<String, dynamic> json) {
    print('📦 Parsing Place: ${json['name']}');
    print('   Image URL: ${json['image']}');
    
    return Place(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      city: json['city'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      description: json['description'] ?? '',
      image: json['image'] ?? 'https://via.placeholder.com/400x300?text=No+Image',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      averageRating: (json['averageRating'] ?? json['rating'] ?? 0.0).toDouble(),
      totalReviews: json['totalReviews'] ?? 0,
      address: json['address'],
      contactNumber: json['contactNumber'],
      website: json['website'],
      favoriteId: json['favoriteId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'category': category,
      'city': city,
      'rating': rating,
      'description': description,
      'image': image,
      'createdAt': createdAt.toIso8601String(),
      'averageRating': averageRating,
      'totalReviews': totalReviews,
      'address': address,
      'contactNumber': contactNumber,
      'website': website,
      'favoriteId': favoriteId,
    };
  }
}