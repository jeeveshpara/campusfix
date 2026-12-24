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

abstract class Idea
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Idea._({
    this.id,
    required this.title,
    required this.category,
    required this.createdAt,
  });

  factory Idea({
    int? id,
    required String title,
    required String category,
    required DateTime createdAt,
  }) = _IdeaImpl;

  factory Idea.fromJson(Map<String, dynamic> jsonSerialization) {
    return Idea(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      category: jsonSerialization['category'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String title;

  String category;

  DateTime createdAt;

  /// Returns a shallow copy of this [Idea]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Idea copyWith({
    int? id,
    String? title,
    String? category,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Idea',
      if (id != null) 'id': id,
      'title': title,
      'category': category,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Idea',
      if (id != null) 'id': id,
      'title': title,
      'category': category,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _IdeaImpl extends Idea {
  _IdeaImpl({
    int? id,
    required String title,
    required String category,
    required DateTime createdAt,
  }) : super._(
         id: id,
         title: title,
         category: category,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Idea]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Idea copyWith({
    Object? id = _Undefined,
    String? title,
    String? category,
    DateTime? createdAt,
  }) {
    return Idea(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
