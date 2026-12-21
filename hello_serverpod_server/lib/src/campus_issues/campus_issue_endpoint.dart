import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class CampusIssueEndpoint extends Endpoint {
  Future<CampusIssue> create(
    Session session,
    String title,
    String description,
    String category,
    String location,
  ) async {
    final cleanTitle = title.trim();
    final cleanDescription = description.trim();
    final cleanCategory = category.trim();
    final cleanLocation = location.trim();

    if (cleanTitle.isEmpty ||
        cleanDescription.isEmpty ||
        cleanCategory.isEmpty ||
        cleanLocation.isEmpty) {
      throw Exception('All complaint fields are required.');
    }

    final issue = CampusIssue(
      title: cleanTitle,
      description: cleanDescription,
      category: cleanCategory,
      location: cleanLocation,
      status: 'Pending',
      createdAt: DateTime.now(),
    );

    return await CampusIssue.db.insertRow(session, issue);
  }

  Future<List<CampusIssue>> list(Session session) async {
    return await CampusIssue.db.find(session);
  }
}
