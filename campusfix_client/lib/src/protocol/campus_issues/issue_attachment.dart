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
import 'package:campusfix_client/src/protocol/protocol.dart' as _iwem53fa;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class IssueAttachment
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  IssueAttachment._({
    this.id,
    required this.issueId,
    this.uploaderId,
    this.uploader,
    this.uploaderName,
    required this.kind,
    required this.storageId,
    required this.storagePath,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.createdAt,
  });

  factory IssueAttachment({
    int? id,
    required int issueId,
    _isc.UuidValue? uploaderId,
    _iacc.AuthUser? uploader,
    String? uploaderName,
    required String kind,
    required String storageId,
    required String storagePath,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
    required DateTime createdAt,
  }) = _IssueAttachmentImpl;

  factory IssueAttachment.fromJson(Map<String, dynamic> jsonSerialization) {
    return IssueAttachment(
      id: jsonSerialization['id'] as int?,
      issueId: jsonSerialization['issueId'] as int,
      uploaderId: jsonSerialization['uploaderId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['uploaderId'],
            ),
      uploader: jsonSerialization['uploader'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['uploader'],
            ),
      uploaderName: jsonSerialization['uploaderName'] as String?,
      kind: jsonSerialization['kind'] as String,
      storageId: jsonSerialization['storageId'] as String,
      storagePath: jsonSerialization['storagePath'] as String,
      fileName: jsonSerialization['fileName'] as String,
      mimeType: jsonSerialization['mimeType'] as String,
      sizeBytes: jsonSerialization['sizeBytes'] as int,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int issueId;

  _isc.UuidValue? uploaderId;

  _iacc.AuthUser? uploader;

  String? uploaderName;

  String kind;

  String storageId;

  String storagePath;

  String fileName;

  String mimeType;

  int sizeBytes;

  DateTime createdAt;

  /// Returns a shallow copy of this [IssueAttachment]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  IssueAttachment copyWith({
    int? id,
    int? issueId,
    _isc.UuidValue? uploaderId = const _isc.$UndefinedUuidValue(),
    _iacc.AuthUser? uploader = const _UndefinedIssueAttachment$uploader(),
    String? uploaderName,
    String? kind,
    String? storageId,
    String? storagePath,
    String? fileName,
    String? mimeType,
    int? sizeBytes,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IssueAttachment',
      if (id != null) 'id': id,
      'issueId': issueId,
      if (uploaderId != null) 'uploaderId': uploaderId?.toJson(),
      if (uploader != null) 'uploader': uploader?.toJson(),
      if (uploaderName != null) 'uploaderName': uploaderName,
      'kind': kind,
      'storageId': storageId,
      'storagePath': storagePath,
      'fileName': fileName,
      'mimeType': mimeType,
      'sizeBytes': sizeBytes,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'IssueAttachment',
      if (id != null) 'id': id,
      'issueId': issueId,
      if (uploaderId != null) 'uploaderId': uploaderId?.toJson(),
      if (uploader != null) 'uploader': uploader?.toJson(),
      if (uploaderName != null) 'uploaderName': uploaderName,
      'kind': kind,
      'storageId': storageId,
      'storagePath': storagePath,
      'fileName': fileName,
      'mimeType': mimeType,
      'sizeBytes': sizeBytes,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedIssueAttachment$uploader extends _isc.UndefinedSentinel
    implements _iacc.AuthUser {
  const _UndefinedIssueAttachment$uploader();
}

class _IssueAttachmentImpl extends IssueAttachment {
  _IssueAttachmentImpl({
    int? id,
    required int issueId,
    _isc.UuidValue? uploaderId,
    _iacc.AuthUser? uploader,
    String? uploaderName,
    required String kind,
    required String storageId,
    required String storagePath,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
    required DateTime createdAt,
  }) : super._(
         id: id,
         issueId: issueId,
         uploaderId: uploaderId,
         uploader: uploader,
         uploaderName: uploaderName,
         kind: kind,
         storageId: storageId,
         storagePath: storagePath,
         fileName: fileName,
         mimeType: mimeType,
         sizeBytes: sizeBytes,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [IssueAttachment]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  IssueAttachment copyWith({
    Object? id = _Undefined,
    int? issueId,
    _isc.UuidValue? uploaderId = const _isc.$UndefinedUuidValue(),
    _iacc.AuthUser? uploader = const _UndefinedIssueAttachment$uploader(),
    Object? uploaderName = _Undefined,
    String? kind,
    String? storageId,
    String? storagePath,
    String? fileName,
    String? mimeType,
    int? sizeBytes,
    DateTime? createdAt,
  }) {
    return IssueAttachment(
      id: id is int? ? id : this.id,
      issueId: issueId ?? this.issueId,
      uploaderId: uploaderId is _isc.UndefinedSentinel
          ? this.uploaderId
          : uploaderId,
      uploader: uploader is _isc.UndefinedSentinel
          ? this.uploader?.copyWith()
          : uploader,
      uploaderName: uploaderName is String? ? uploaderName : this.uploaderName,
      kind: kind ?? this.kind,
      storageId: storageId ?? this.storageId,
      storagePath: storagePath ?? this.storagePath,
      fileName: fileName ?? this.fileName,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
