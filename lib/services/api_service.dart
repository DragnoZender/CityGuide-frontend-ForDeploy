import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user.dart';
import '../models/place.dart';

class ApiService {
  // Auto-detect environment and set appropriate base URL
  // static String get baseUrl {
  //   if (kIsWeb) {
  //     // Web environment - use localhost
  //     return 'http://localhost:8080/api';
  //   } else {
  //     // Mobile environment - use IP address
  //     return 'http://10.188.67.34:8080/api';
  //   }
  // }

  static String get baseUrl {
  // Production URL from Render
  return 'https://cityguide-api.onrender.com/api';  // ← Your Render URL here
}

  
  late Dio _dio;

  ApiService() {
    print('🌐 API Base URL: $baseUrl'); // Debug logging
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 90),  // Increased for Render cold starts
      receiveTimeout: const Duration(seconds: 90),  // Increased for email sending
      sendTimeout: const Duration(seconds: 90),     // Increased for uploads
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        print('🚀 API Request: ${options.method} ${options.uri}');
        final token = await getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
          print('🔑 Token added to request');
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        print('✅ API Response: ${response.statusCode} ${response.requestOptions.uri}');
        handler.next(response);
      },
      onError: (error, handler) {
        print('❌ API Error: ${error.message}');
        handler.next(error);
      },
    ));
  }

  // Token management
  Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');
      if (token != null) {
        print('🔑 Retrieved token: ${token.substring(0, 20)}...');
      } else {
        print('⚠️ No token found in storage');
      }
      return token;
    } catch (e) {
      print('❌ Error getting token: $e');
      return null;
    }
  }

  Future<void> saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', token);
      print('💾 Token saved successfully: ${token.substring(0, 20)}...');
    } catch (e) {
      print('❌ Error saving token: $e');
    }
  }

  Future<void> removeToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('jwt_token');
      print('🗑️ Token removed from storage');
    } catch (e) {
      print('❌ Error removing token: $e');
    }
  }

  // Auth APIs
  
  // Send OTP for registration
  Future<Map<String, dynamic>> sendOTP(String name, String email, String password) async {
    try {
      final response = await _dio.post('/auth/send-otp', data: {
        'name': name,
        'email': email,
        'password': password,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Verify OTP
  Future<Map<String, dynamic>> verifyOTP(String email, String otp) async {
    try {
      final response = await _dio.post('/auth/verify-otp', data: {
        'email': email,
        'otp': otp,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Resend OTP
  Future<Map<String, dynamic>> resendOTP(String email) async {
    try {
      final response = await _dio.post('/auth/resend-otp', data: {
        'email': email,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Original register (kept for backward compatibility)
  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    try {
      final response = await _dio.post('/auth/register', data: {
        'name': name,
        'email': email,
        'password': password,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> validateToken() async {
    try {
      final response = await _dio.get('/auth/me');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Cities API
  Future<List<String>> getCities() async {
    try {
      final response = await _dio.get('/cities');
      return List<String>.from(response.data['data']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Places APIs
  Future<Map<String, dynamic>> getPlaces({
    String? city,
    int page = 1,
    int limit = 10,
    String sort = 'rating',
  }) async {
    try {
      final response = await _dio.get('/places', queryParameters: {
        if (city != null) 'city': city,
        'page': page,
        'limit': limit,
        'sort': sort,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Place> getPlaceById(String id) async {
    try {
      final response = await _dio.get('/places/$id');
      return Place.fromJson(response.data['data']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> searchPlaces({
    required String keyword,
    String? city,
    double? minRating,
    int page = 1,
    int limit = 10,
    String sort = 'rating',
  }) async {
    try {
      final response = await _dio.get('/places/search', queryParameters: {
        'keyword': keyword,
        if (city != null && city.isNotEmpty) 'city': city,
        if (minRating != null) 'minRating': minRating,
        'page': page,
        'limit': limit,
        'sort': sort,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Favorites APIs
  Future<Map<String, dynamic>> addFavorite(String placeId) async {
    try {
      final response = await _dio.post('/favorites', data: {
        'placeId': placeId,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Place>> getFavorites() async {
    try {
      final response = await _dio.get('/favorites');
      return (response.data['data'] as List)
          .map((json) => Place.fromJson(json))
          .toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> removeFavorite(String favoriteId) async {
    try {
      final response = await _dio.delete('/favorites/$favoriteId');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(dynamic error) {
    print('API Error Details: $error'); // Add logging
    if (error is DioException) {
      print('DioException type: ${error.type}');
      print('DioException message: ${error.message}');
      if (error.response?.data != null && error.response?.data['message'] != null) {
        return error.response!.data['message'];
      }
      // More specific error messages
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'Connection timeout - check your internet connection';
        case DioExceptionType.sendTimeout:
          return 'Send timeout - server is not responding';
        case DioExceptionType.receiveTimeout:
          return 'Receive timeout - server response is slow';
        case DioExceptionType.connectionError:
          return 'Connection error - cannot reach server at $baseUrl';
        default:
          return 'Network error occurred - ${error.message}';
      }
    }
    return 'An unexpected error occurred';
  }

  // Image Upload API
  Future<String> uploadImage(XFile imageFile) async {
    try {
      print('📤 Uploading image: ${imageFile.name}');
      
      // Read file as bytes for web compatibility
      final bytes = await imageFile.readAsBytes();
      
      FormData formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          bytes,
          filename: imageFile.name,
        ),
      });

      print('🚀 Sending upload request...');
      final response = await _dio.post('/upload-image', data: formData);
      
      print('✅ Upload successful: ${response.data['imageUrl']}');
      return response.data['imageUrl'];
    } catch (e) {
      print('❌ Upload error: $e');
      throw _handleError(e);
    }
  }

  // Place Submission APIs
  Future<Map<String, dynamic>> submitPlace(Map<String, dynamic> placeData) async {
    try {
      final response = await _dio.post('/submissions', data: placeData);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> getMySubmissions() async {
    try {
      final response = await _dio.get('/submissions/my');
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<String>> getSubmissionCities() async {
    try {
      final response = await _dio.get('/submissions/cities');
      return List<String>.from(response.data['data']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Admin APIs
  Future<List<dynamic>> getAllUsers() async {
    try {
      final response = await _dio.get('/admin/users');
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateUser(String userId, Map<String, dynamic> updates) async {
    try {
      final response = await _dio.patch('/admin/users/$userId', data: updates);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> deleteUser(String userId) async {
    try {
      final response = await _dio.delete('/admin/users/$userId');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> getAllPlaces({String? city, String? category}) async {
    try {
      final response = await _dio.get('/admin/places', queryParameters: {
        if (city != null && city.isNotEmpty) 'city': city,
        if (category != null && category.isNotEmpty) 'category': category,
      });
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> deletePlace(String placeId) async {
    try {
      final response = await _dio.delete('/admin/places/$placeId');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> getAllSubmissions({String? status}) async {
    try {
      final response = await _dio.get('/admin/submissions', queryParameters: {
        if (status != null) 'status': status,
      });
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> reviewSubmission(String submissionId, String status, String? adminNotes) async {
    try {
      final response = await _dio.patch('/admin/submissions/$submissionId', data: {
        'status': status,
        'adminNotes': adminNotes,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getAdminStats() async {
    try {
      final response = await _dio.get('/admin/stats');
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> getAllUpdateRequests({String? status}) async {
    try {
      final response = await _dio.get('/admin/updates', queryParameters: {
        if (status != null) 'status': status,
      });
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> reviewUpdateRequest(String updateId, String status, String? adminNotes) async {
    try {
      final response = await _dio.patch('/admin/updates/$updateId', data: {
        'status': status,
        'adminNotes': adminNotes,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // My Places APIs
  Future<List<dynamic>> getMyPlaces() async {
    try {
      final response = await _dio.get('/my-places');
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateMyPlace(String placeId, Map<String, dynamic> updates) async {
    try {
      final response = await _dio.patch('/my-places/$placeId', data: updates);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> getMyUpdates() async {
    try {
      final response = await _dio.get('/my-updates');
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Review APIs
  Future<Map<String, dynamic>> addReview(String placeId, int rating, String comment) async {
    try {
      final response = await _dio.post('/places/$placeId/reviews', data: {
        'rating': rating,
        'comment': comment,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> replyToReview(String placeId, String reviewId, String reply) async {
    try {
      final response = await _dio.post('/places/$placeId/reviews/$reviewId/reply', data: {
        'reply': reply,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getPlaceReviews(String placeId) async {
    try {
      final response = await _dio.get('/places/$placeId/reviews');
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> deleteMyPlace(String placeId) async {
    try {
      final response = await _dio.delete('/my-places/$placeId');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }
}