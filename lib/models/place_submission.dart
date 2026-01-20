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
  final Map<String, dynamic>? submittedBy; // Owner/submitter information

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
    this.submittedBy,
  });

  factory PlaceSubmission.fromJson(Map<String, dynamic> json) {
    // Handle submittedBy field - it can be either a String (ID) or a Map (populated object)
    Map<String, dynamic>? submittedByData;
    if (json['submittedBy'] != null) {
      if (json['submittedBy'] is Map<String, dynamic>) {
        submittedByData = json['submittedBy'] as Map<String, dynamic>;
      } else if (json['submittedBy'] is String) {
        // If it's just an ID string, create a minimal map
        submittedByData = {'_id': json['submittedBy']};
      }
    }
    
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
      submittedBy: submittedByData,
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
