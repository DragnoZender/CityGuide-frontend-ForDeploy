class PlaceSubmission {
  final String id;
  final String name;
  final String category;
  final String city;
  final String description;
  final String address;
  final String? image;
  final String? contactNumber;
  final String? website;
  final String? noteForAdmin;
  final String status;
  final String? adminNotes;
  final DateTime createdAt;
  final DateTime? reviewedAt;

  PlaceSubmission({
    required this.id,
    required this.name,
    required this.category,
    required this.city,
    required this.description,
    required this.address,
    this.image,
    this.contactNumber,
    this.website,
    this.noteForAdmin,
    required this.status,
    this.adminNotes,
    required this.createdAt,
    this.reviewedAt,
  });

  factory PlaceSubmission.fromJson(Map<String, dynamic> json) {
    return PlaceSubmission(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      city: json['city'] ?? '',
      description: json['description'] ?? '',
      address: json['address'] ?? '',
      image: json['image'],
      contactNumber: json['contactNumber'],
      website: json['website'],
      noteForAdmin: json['noteForAdmin'],
      status: json['status'] ?? 'pending',
      adminNotes: json['adminNotes'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      reviewedAt: json['reviewedAt'] != null ? DateTime.parse(json['reviewedAt']) : null,
    );
  }

  String get statusDisplay {
    switch (status) {
      case 'pending':
        return 'Pending Review';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }
}
