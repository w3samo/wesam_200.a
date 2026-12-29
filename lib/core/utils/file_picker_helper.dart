import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

class FilePickerHelper {
  static Future<List<FilePickerResult?>> pickFiles({
    bool allowMultiple = false,
    List<String>? allowedExtensions,
  }) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: allowMultiple,
        type: FileType.custom,
        allowedExtensions: allowedExtensions ??
            [
              'pdf',
              'doc',
              'docx',
              'jpg',
              'jpeg',
              'png',
              'xls',
              'xlsx',
              'zip',
              'rar'
            ],
      );

      if (result != null) {
        if (allowMultiple) {
          return [result];
        } else {
          return [result];
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  static String getFileName(PlatformFile file) {
    return file.name;
  }

  static int getFileSize(PlatformFile file) {
    return file.size;
  }

  static Future<String?> getFilePath(PlatformFile file) async {
    // على Web، path يكون null، لذلك نستخدم name
    if (kIsWeb) {
      return file.name;
    } else {
      return file.path;
    }
  }

  static Future<List<int>?> getFileBytes(PlatformFile file) async {
    if (file.bytes != null) {
      return file.bytes;
    }
    return null;
  }

  static Future<File?> getFile(PlatformFile file) async {
    if (kIsWeb) {
      // على Web لا نستطيع إنشاء File مباشرة
      return null;
    } else {
      if (file.path != null) {
        return File(file.path!);
      }
      return null;
    }
  }
}

// نموذج بيانات الملف
class PickedFile {
  final String name;
  final int size;
  final String? path; // null على Web
  final List<int>? bytes; // مهم على Web
  final String extension;

  PickedFile({
    required this.name,
    required this.size,
    this.path,
    this.bytes,
    required this.extension,
  });

  factory PickedFile.fromPlatformFile(PlatformFile file) {
    final nameParts = file.name.split('.');
    final extension = nameParts.length > 1 ? nameParts.last.toLowerCase() : '';

    return PickedFile(
      name: file.name,
      size: file.size,
      path: file.path,
      bytes: file.bytes,
      extension: extension,
    );
  }

  bool get isWeb => kIsWeb;
  bool get isImage => ['jpg', 'jpeg', 'png', 'gif', 'bmp'].contains(extension);
  bool get isDocument =>
      ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx'].contains(extension);

  String get formattedSize {
    if (size < 1024) {
      return '$size ب';
    } else if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(1)} ك.ب';
    } else {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} م.ب';
    }
  }
}
