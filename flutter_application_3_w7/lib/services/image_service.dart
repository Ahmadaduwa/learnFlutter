import 'dart:io';

class ImageService {
  /// Check if image file exists and is valid
  static bool isValidImagePath(String path) {
    if (path.isEmpty) return false;
    
    try {
      final file = File(path);
      return file.existsSync();
    } catch (e) {
      return false;
    }
  }

  /// Get error message for image loading
  static String getImageError(String path) {
    if (path.isEmpty) {
      return 'No image selected';
    }
    
    final file = File(path);
    if (!file.existsSync()) {
      return 'Image file not found: $path';
    }
    
    return 'Failed to load image';
  }
}
