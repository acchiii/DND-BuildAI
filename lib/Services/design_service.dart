import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'api_service.dart';

class GeneratedRoomDesign {
  final Uint8List imageBytes;
  final String path;
  final String mimeType;

  const GeneratedRoomDesign({
    required this.imageBytes,
    required this.path,
    required this.mimeType,
  });
}

class DesignService {
  static Future<GeneratedRoomDesign> generate360({
    required Uint8List roomImageBytes,
    required String filename,
    required String prompt,
  }) async {
    final response = await ApiService.postMultipart(
      '/ai/generate',
      fields: {'prompt': prompt},
      fileField: 'image',
      fileBytes: roomImageBytes,
      filename: filename,
      timeout: const Duration(minutes: 4),
    );
    final data = ApiService.unwrapData(response);
    final encodedImage = data['base64'];
    if (encodedImage is! String || encodedImage.isEmpty) {
      throw const ApiException(
        'The AI service response did not contain a generated image.',
      );
    }

    late final Uint8List imageBytes;
    try {
      imageBytes = base64Decode(encodedImage);
    } on FormatException catch (error) {
      throw ApiException('The AI service returned invalid image data: $error');
    }
    if (imageBytes.isEmpty) {
      throw const ApiException('The AI service returned an empty image.');
    }

    final ui.Codec codec;
    try {
      codec = await ui.instantiateImageCodec(imageBytes);
    } on Exception catch (error) {
      throw ApiException('The AI service returned an unreadable image: $error');
    }
    late final int width;
    late final int height;
    try {
      final frame = await codec.getNextFrame();
      width = frame.image.width;
      height = frame.image.height;
      frame.image.dispose();
    } finally {
      codec.dispose();
    }

    if (width < height * 1.8 || width > height * 2.2) {
      throw ApiException(
        'The AI service returned a ${width}×$height image, not a 2:1 '
        'equirectangular panorama. Check the image-generation model settings.',
      );
    }

    return GeneratedRoomDesign(
      imageBytes: imageBytes,
      path: data['path'] is String ? data['path'] as String : '',
      mimeType: data['mime_type'] is String
          ? data['mime_type'] as String
          : 'image/png',
    );
  }
}
