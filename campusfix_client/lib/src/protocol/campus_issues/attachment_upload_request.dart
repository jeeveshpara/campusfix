/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class AttachmentUploadRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AttachmentUploadRequest._({
    required this.storageId,
    required this.storagePath,
    required this.uploadDescription,
    required this.expiresAt,
    required this.maxFileSize,
  });

  factory AttachmentUploadRequest({
    required String storageId,
    required String storagePath,
    required String uploadDescription,
    required DateTime expiresAt,
    required int maxFileSize,
  }) = _AttachmentUploadRequestImpl;

  factory AttachmentUploadRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AttachmentUploadRequest(
      storageId: jsonSerialization['storageId'] as String,
      storagePath: jsonSerialization['storagePath'] as String,
      uploadDescription: jsonSerialization['uploadDescription'] as String,
      expiresAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      maxFileSize: jsonSerialization['maxFileSize'] as int,
    );
  }

  String storageId;

  String storagePath;

  String uploadDescription;

  DateTime expiresAt;

  int maxFileSize;

  /// Returns a shallow copy of this [AttachmentUploadRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AttachmentUploadRequest copyWith({
    String? storageId,
    String? storagePath,
    String? uploadDescription,
    DateTime? expiresAt,
    int? maxFileSize,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AttachmentUploadRequest',
      'storageId': storageId,
      'storagePath': storagePath,
      'uploadDescription': uploadDescription,
      'expiresAt': expiresAt.toJson(),
      'maxFileSize': maxFileSize,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AttachmentUploadRequest',
      'storageId': storageId,
      'storagePath': storagePath,
      'uploadDescription': uploadDescription,
      'expiresAt': expiresAt.toJson(),
      'maxFileSize': maxFileSize,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AttachmentUploadRequestImpl extends AttachmentUploadRequest {
  _AttachmentUploadRequestImpl({
    required String storageId,
    required String storagePath,
    required String uploadDescription,
    required DateTime expiresAt,
    required int maxFileSize,
  }) : super._(
         storageId: storageId,
         storagePath: storagePath,
         uploadDescription: uploadDescription,
         expiresAt: expiresAt,
         maxFileSize: maxFileSize,
       );

  /// Returns a shallow copy of this [AttachmentUploadRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AttachmentUploadRequest copyWith({
    String? storageId,
    String? storagePath,
    String? uploadDescription,
    DateTime? expiresAt,
    int? maxFileSize,
  }) {
    return AttachmentUploadRequest(
      storageId: storageId ?? this.storageId,
      storagePath: storagePath ?? this.storagePath,
      uploadDescription: uploadDescription ?? this.uploadDescription,
      expiresAt: expiresAt ?? this.expiresAt,
      maxFileSize: maxFileSize ?? this.maxFileSize,
    );
  }
}
