import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../constants/issue_constants.dart';

/// Client-side validated and compressed media payload ready for direct upload.
class PickedMediaAttachment {
  const PickedMediaAttachment({
    required this.fileName,
    required this.mimeType,
    required this.bytes,
  });

  final String fileName;
  final String mimeType;
  final Uint8List bytes;

  int get sizeBytes => bytes.length;
  bool get isImage => mimeType.startsWith('image/');
  bool get isVideo => mimeType.startsWith('video/');
}

/// Cross-platform media picker and pure-Dart image compressor (Web + Android).
abstract final class AttachmentPickerHelper {
  static final ImagePicker _imagePicker = ImagePicker();

  static const Set<String> _imageExtensions = {'jpg', 'jpeg', 'png', 'webp'};
  static const Set<String> _videoExtensions = {'mp4', 'mov', 'webm'};

  /// Picks an image using `image_picker` (camera or photo gallery).
  static Future<PickedMediaAttachment?> pickPhotoFromDevice({
    required ImageSource source,
  }) async {
    final file = await _imagePicker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final name = file.name.trim().isNotEmpty
        ? file.name
        : 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return prepareAttachment(rawBytes: bytes, fileName: name);
  }

  /// Picks an image or short video across Web and Android using `file_picker`.
  static Future<PickedMediaAttachment?> pickMediaFile({
    bool allowVideo = true,
  }) async {
    final allowed = <String>[
      ..._imageExtensions,
      if (allowVideo) ..._videoExtensions,
    ];
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: allowed,
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) {
      throw const FormatException(
        'Could not read bytes from the selected file. Please choose a non-empty local file.',
      );
    }
    return prepareAttachment(rawBytes: bytes, fileName: picked.name);
  }

  /// Infers MIME type, downscales oversized images in pure Dart, and validates
  /// the final size against backend CampusFix attachment limits.
  static PickedMediaAttachment prepareAttachment({
    required Uint8List rawBytes,
    required String fileName,
    bool compressImages = true,
    int maxDimension = 1600,
    int jpegQuality = 82,
  }) {
    if (rawBytes.isEmpty) {
      throw const FormatException('Selected file is empty.');
    }

    final cleanName = _sanitizeFileName(fileName);
    var mimeType = inferMimeType(cleanName);
    if (mimeType == null) {
      throw const FormatException(
        'Unsupported file type. Choose JPG, PNG, WebP, MP4, MOV, or WebM.',
      );
    }

    var finalBytes = rawBytes;
    var finalName = cleanName;

    if (compressImages && mimeType.startsWith('image/')) {
      final compressed = _compressImageBytes(
        rawBytes,
        mimeType: mimeType,
        fileName: cleanName,
        maxDimension: maxDimension,
        jpegQuality: jpegQuality,
      );
      finalBytes = compressed.bytes;
      mimeType = compressed.mimeType;
      finalName = compressed.fileName;
    }

    final isVideo = mimeType.startsWith('video/');
    final maxBytes = isVideo
        ? IssueConstants.maxVideoAttachmentBytes
        : IssueConstants.maxImageAttachmentBytes;
    if (finalBytes.length > maxBytes) {
      final limitMb = maxBytes ~/ (1024 * 1024);
      throw FormatException(
        '${isVideo ? 'Video' : 'Image'} exceeds the ${limitMb}MB upload limit.',
      );
    }

    return PickedMediaAttachment(
      fileName: finalName,
      mimeType: mimeType,
      bytes: finalBytes,
    );
  }

  static ({Uint8List bytes, String mimeType, String fileName})
  _compressImageBytes(
    Uint8List rawBytes, {
    required String mimeType,
    required String fileName,
    required int maxDimension,
    required int jpegQuality,
  }) {
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      return (bytes: rawBytes, mimeType: mimeType, fileName: fileName);
    }

    final needsResize =
        decoded.width > maxDimension || decoded.height > maxDimension;
    if (!needsResize && rawBytes.length <= 450 * 1024) {
      return (bytes: rawBytes, mimeType: mimeType, fileName: fileName);
    }

    final resized = needsResize
        ? img.copyResize(
            decoded,
            width: decoded.width >= decoded.height ? maxDimension : null,
            height: decoded.height > decoded.width ? maxDimension : null,
            maintainAspect: true,
          )
        : decoded;

    final encoded = Uint8List.fromList(
      img.encodeJpg(resized, quality: jpegQuality),
    );
    if (encoded.length >= rawBytes.length && !needsResize) {
      return (bytes: rawBytes, mimeType: mimeType, fileName: fileName);
    }

    final dotIndex = fileName.lastIndexOf('.');
    final stem = dotIndex > 0 ? fileName.substring(0, dotIndex) : fileName;
    return (
      bytes: encoded,
      mimeType: 'image/jpeg',
      fileName: '$stem.jpg',
    );
  }

  static String? inferMimeType(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot == -1 || dot == fileName.length - 1) return null;
    final ext = fileName.substring(dot + 1).toLowerCase();
    return switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      'mp4' => 'video/mp4',
      'mov' => 'video/quicktime',
      'webm' => 'video/webm',
      _ => null,
    };
  }

  static String _sanitizeFileName(String raw) {
    final trimmed = raw.trim().split(RegExp(r'[/\\]')).last.trim();
    if (trimmed.isEmpty) return 'attachment.jpg';
    return trimmed.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  }

  static String formatBytes(int sizeBytes) {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
