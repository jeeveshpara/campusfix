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
import 'dart:async' as _ida;
import 'package:hello_serverpod_client/src/protocol/campus_issues/campus_issue.dart'
    as _i1au6o95;
import 'package:hello_serverpod_client/src/protocol/ideas/idea.dart'
    as _iygbz4re;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// {@category Endpoint}
class EndpointCampusIssue extends _isc.EndpointRef {
  EndpointCampusIssue(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'campusIssue';

  _ida.Future<_i1au6o95.CampusIssue> create(
    String title,
    String description,
    String category,
    String location,
  ) => caller.callServerEndpoint<_i1au6o95.CampusIssue>(
    'campusIssue',
    'create',
    {
      'title': title,
      'description': description,
      'category': category,
      'location': location,
    },
  );

  _ida.Future<List<_i1au6o95.CampusIssue>> list() =>
      caller.callServerEndpoint<List<_i1au6o95.CampusIssue>>(
        'campusIssue',
        'list',
        {},
      );
}

/// A small database-backed API for collecting and discovering project ideas.
/// {@category Endpoint}
class EndpointIdea extends _isc.EndpointRef {
  EndpointIdea(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'idea';

  /// Stores an idea and returns the saved database row.
  _ida.Future<_iygbz4re.Idea> create(
    String title,
    String category,
  ) => caller.callServerEndpoint<_iygbz4re.Idea>(
    'idea',
    'create',
    {
      'title': title,
      'category': category,
    },
  );

  /// Lists the most recently created ideas.
  _ida.Future<List<_iygbz4re.Idea>> list() =>
      caller.callServerEndpoint<List<_iygbz4re.Idea>>(
        'idea',
        'list',
        {},
      );

  /// Returns a saved idea, creating a seed idea on an empty database.
  _ida.Future<_iygbz4re.Idea> random() =>
      caller.callServerEndpoint<_iygbz4re.Idea>(
        'idea',
        'random',
        {},
      );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointCampusIssue campusIssue = EndpointCampusIssue(this);

  late final EndpointIdea idea = EndpointIdea(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'campusIssue': campusIssue,
    'idea': idea,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
