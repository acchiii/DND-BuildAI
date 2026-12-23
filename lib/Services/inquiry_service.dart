import 'dart:typed_data';

import 'api_service.dart';

class InquiryService {
  static Future<Map<String, dynamic>> createInquiry({
    required int userId,
    required String projectType,
    required String preferredLocation,
    required String description,
    required String roomPhotoPath,
    String status = 'Pending',
    double? roomHeight,
    double? roomWidth,
  }) async {
    return ApiService.post('/inquiry', body: {
      'user_id': userId,
      'project_type': projectType,
      'description': description,
      'preferred_location': preferredLocation,
      'room_photo_path': roomPhotoPath,
      'status': status,
      'room_height': roomHeight,
      'room_width': roomWidth,
    });
  }

  static Future<List<Map<String, dynamic>>> getInquiries(int userId) async {
    try {
      final data = await ApiService.get('/inquiry/$userId');
      return ApiService.unwrapList(data)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } on ApiException catch (e) {
      final msg = e.message.toLowerCase();
      if (e.statusCode == 404 || msg.contains('empty') || msg.contains('no inquiry')) {
        return [];
      }
      rethrow;
    }
  }
}

class ImageService {
  static Future<String> uploadImage({
    required int userId,
    required String folder,
    Uint8List? bytes,
    String? filePath,
    required String filename,
  }) async {
    final data = await ApiService.postMultipart(
      '/image',
      fields: {'path': folder, 'user_id': userId.toString()},
      fileField: 'image',
      fileBytes: bytes,
      filePath: filePath,
      filename: filename,
    );
    final inner = ApiService.unwrapData(data);
    final path = inner['path'];
    if (path is String && path.isNotEmpty) return path;
    throw const ApiException('Image upload did not return a file path.');
  }
}
