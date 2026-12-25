import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../auth/campus_fix_auth.dart';
import '../generated/protocol.dart';

/// A small database-backed API for collecting and discovering project ideas.
class IdeaEndpoint extends Endpoint {
  static const _seedIdeas = [
    ('Neighborhood plant swap', 'community'),
    ('Five-minute recipe generator', 'food'),
    ('Local event buddy finder', 'social'),
    ('Weekend micro-adventure planner', 'travel'),
  ];

  /// Stores an idea and returns the saved database row.
  Future<Idea> create(Session session, String title, String category) async {
    requireSuperAdminUserId(session);
    final cleanedTitle = title.trim();
    final cleanedCategory = category.trim();
    if (cleanedTitle.isEmpty || cleanedCategory.isEmpty) {
      throw ArgumentError('Title and category are required.');
    }

    return Idea.db.insertRow(
      session,
      Idea(
        title: cleanedTitle,
        category: cleanedCategory,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Lists the most recently created ideas.
  Future<List<Idea>> list(Session session) {
    requireSuperAdminUserId(session);
    return Idea.db.find(session);
  }

  /// Returns a saved idea, creating a seed idea on an empty database.
  Future<Idea> random(Session session) async {
    requireSuperAdminUserId(session);
    final ideas = await Idea.db.find(session);
    if (ideas.isNotEmpty) {
      return ideas[Random.secure().nextInt(ideas.length)];
    }

    final seed = _seedIdeas[Random.secure().nextInt(_seedIdeas.length)];
    return create(session, seed.$1, seed.$2);
  }
}
