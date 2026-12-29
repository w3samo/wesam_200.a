import 'package:equatable/equatable.dart';

class AttachmentModel extends Equatable {
  final int id;
  final int? tenderId;
  final int? bidId;
  final int userId;
  final String filePath;
  final String fileName;
  final String fileType;
  final int fileSize;
  final String type; // tender, bid, user, etc.
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AttachmentModel({
    required this.id,
    this.tenderId,
    this.bidId,
    required this.userId,
    required this.filePath,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    required this.type,
    this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AttachmentModel.fromJson(Map<String, dynamic> json) {
    return AttachmentModel(
      id: json['id'] as int,
      tenderId: json['tender_id'] as int?,
      bidId: json['bid_id'] as int?,
      userId: json['user_id'] as int,
      filePath: json['file_path'] as String,
      fileName: json['file_name'] as String,
      fileType: json['file_type'] as String? ??
          json['mime_type'] as String? ??
          'unknown',
      fileSize: json['file_size'] as int? ?? 0,
      type: json['type'] as String? ?? 'tender',
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tender_id': tenderId,
      'bid_id': bidId,
      'user_id': userId,
      'file_path': filePath,
      'file_name': fileName,
      'file_type': fileType,
      'file_size': fileSize,
      'type': type,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get fileExtension {
    final parts = fileName.split('.');
    return parts.length > 1 ? parts.last.toLowerCase() : '';
  }

  bool get isImage =>
      ['jpg', 'jpeg', 'png', 'gif', 'bmp'].contains(fileExtension);
  bool get isDocument => ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx']
      .contains(fileExtension);
  bool get isArchive => ['zip', 'rar', '7z'].contains(fileExtension);

  String get formattedSize {
    if (fileSize < 1024) {
      return '$fileSize ب';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} ك.ب';
    } else {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} م.ب';
    }
  }

  @override
  List<Object?> get props => [
        id,
        tenderId,
        bidId,
        userId,
        filePath,
        fileName,
        fileType,
        fileSize,
        type,
        description,
        createdAt,
        updatedAt,
      ];
}
