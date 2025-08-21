import 'dart:convert';
import 'package:image_picker/image_picker.dart';

class Helpers {
  static Future<String?> imageToBase64(XFile? imageFile) async {
    if (imageFile == null) return null;

    try {
      final bytes = await imageFile.readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      return null;
    }
  }

  static String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  static String formatDateTime(DateTime date) {
    return '${formatDate(date)} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  static String getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return 'assets/images/placeholder.jpg';
    }

    if (imagePath.startsWith('http')) {
      return imagePath;
    } else {
      return 'https://adamix.net/medioambiente/$imagePath';
    }
  }
}
