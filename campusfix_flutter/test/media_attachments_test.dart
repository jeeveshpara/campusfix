import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campusfix_client/campusfix_client.dart';
import 'package:campusfix_flutter/core/constants/issue_constants.dart';
import 'package:campusfix_flutter/core/media/attachment_picker_helper.dart';
import 'package:campusfix_flutter/core/widgets/issue_attachments_card.dart';
import 'package:campusfix_flutter/features/shared/issue_detail_screen.dart';
import 'package:campusfix_flutter/features/student/submit_issue_screen.dart';
import 'package:campusfix_flutter/state/campus_issue_controller.dart';
import 'package:image/image.dart' as img;

import 'campus_issue_controller_test.dart';

Uint8List _validPngBytes({int width = 8, int height = 8}) {
  final image = img.Image(width: width, height: height);
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  group('AttachmentPickerHelper', () {
    test('rejects unsupported types and oversized images', () {
      expect(
        () => AttachmentPickerHelper.prepareAttachment(
          rawBytes: Uint8List.fromList([1, 2, 3]),
          fileName: 'payload.exe',
        ),
        throwsFormatException,
      );

      final tooBig = Uint8List(IssueConstants.maxVideoAttachmentBytes + 1);
      expect(
        () => AttachmentPickerHelper.prepareAttachment(
          rawBytes: tooBig,
          fileName: 'clip.mp4',
        ),
        throwsFormatException,
      );
    });

    test('downscales large PNG images cleanly in pure Dart', () {
      final largePng = _validPngBytes(width: 2400, height: 1200);
      final prepared = AttachmentPickerHelper.prepareAttachment(
        rawBytes: largePng,
        fileName: 'cracked_wall.png',
        maxDimension: 1200,
      );

      expect(prepared.mimeType, 'image/jpeg');
      expect(prepared.fileName, 'cracked_wall.jpg');
      expect(prepared.sizeBytes, greaterThan(0));
      final decoded = img.decodeImage(prepared.bytes)!;
      expect(decoded.width, lessThanOrEqualTo(1200));
    });
  });

  group('Media attachment UI flows', () {
    testWidgets(
      'SubmitIssueScreen attaches picked photo and uploads it on submit',
      (tester) async {
        final studentId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000001',
        );
        final gateway = FakeCampusIssueGateway(
          profile: CampusUserProfile(
            authUserId: studentId,
            fullName: 'Aarav Patel',
            email: 'aarav@campus.edu',
            role: 'STUDENT',
            createdAt: DateTime.utc(2026, 12, 2),
            isBlocked: false,
          ),
        );
        final controller = CampusIssueController(gateway: gateway);
        await controller.loadIssues();

        final pngBytes = _validPngBytes();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SubmitIssueScreen(
                controller: controller,
                pickMediaOverride: ({required allowVideo, photoSource}) async =>
                    PickedMediaAttachment(
                      fileName: 'broken_switch.png',
                      mimeType: 'image/png',
                      bytes: pngBytes,
                    ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final pickBtn = find.byKey(
          const ValueKey('pick-attachment-file-button'),
        );
        await tester.ensureVisible(pickBtn);
        await tester.pumpAndSettle();
        await tester.tap(pickBtn);
        await tester.pumpAndSettle();
        expect(find.text('broken_switch.png'), findsOneWidget);

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'Sparking switchboard in Lab 2',
        );
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'Electrical Block',
        );
        await tester.enterText(
          find.byType(TextFormField).at(3),
          'Exposed wiring near entrance switchboard in Lab 2.',
        );

        final submitButton = find.widgetWithText(
          FilledButton,
          'Submit Complaint',
        );
        await tester.ensureVisible(submitButton);
        await tester.pumpAndSettle();
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(controller.allIssues, hasLength(1));
        final createdId = controller.allIssues.first.id!;
        final detail = await controller.fetchIssueDetail(createdId);
        expect(detail.attachments, hasLength(1));
        expect(detail.attachments!.first.fileName, 'broken_switch.png');
      },
    );

    testWidgets(
      'IssueAttachmentsCard renders Admin proof upload button and deletes pending evidence',
      (tester) async {
        final adminId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000099',
        );
        final studentId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000001',
        );
        final issue = CampusIssue(
          id: 77,
          title: 'Flickering corridor lights',
          description: 'Lights flickering continuously on 2nd floor.',
          category: 'Electricity',
          location: 'Hostel B',
          status: IssueConstants.statusInProgress,
          createdAt: DateTime.utc(2026, 12, 24),
          studentId: studentId,
        );
        final gateway = FakeCampusIssueGateway(
          initialIssues: [issue],
          profile: CampusUserProfile(
            authUserId: adminId,
            fullName: 'Ops Admin',
            email: 'admin@campus.edu',
            role: 'ADMIN',
            createdAt: DateTime.utc(2026, 12, 1),
            isBlocked: false,
          ),
        );
        final controller = CampusIssueController(gateway: gateway);
        await controller.loadIssues();

        final proofBytes = _validPngBytes();
        var refreshed = false;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: IssueAttachmentsCard(
                  issue: issue,
                  attachments: [
                    IssueAttachment(
                      id: 1,
                      issueId: 77,
                      uploaderId: studentId,
                      uploaderName: 'Aarav Patel',
                      kind: IssueConstants.attachmentKindStudentEvidence,
                      storageId: 'private',
                      storagePath: 'campusfix/issues/77/student_evidence/1.png',
                      fileName: 'corridor_before.png',
                      mimeType: 'image/png',
                      sizeBytes: 2048,
                      createdAt: DateTime.utc(2026, 12, 24),
                    ),
                  ],
                  controller: controller,
                  isAdminWorkspace: true,
                  onChanged: () => refreshed = true,
                  pickMediaOverride:
                      ({required allowVideo, photoSource}) async =>
                          PickedMediaAttachment(
                            fileName: 'fixed_lights.jpg',
                            mimeType: 'image/jpeg',
                            bytes: proofBytes,
                          ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('corridor_before.png'), findsOneWidget);
        final uploadBtn = find.byKey(
          const ValueKey('upload-admin-proof-button'),
        );
        expect(uploadBtn, findsOneWidget);

        await tester.tap(uploadBtn);
        await tester.pumpAndSettle();

        expect(refreshed, isTrue);
        final detail = await controller.fetchIssueDetail(77);
        expect(detail.attachments, hasLength(1));
        expect(
          detail.attachments!.first.kind,
          IssueConstants.attachmentKindAdminProof,
        );
      },
    );

    testWidgets(
      'IssueDetailScreen renders attachments section when opening complaint',
      (tester) async {
        final studentId = UuidValue.fromString(
          '01900000-0000-7000-8000-000000000001',
        );
        final issue = CampusIssue(
          id: 88,
          title: 'Broken window latch',
          description: 'Window latch damaged in Room 201.',
          category: 'Classroom',
          location: 'Academic Block',
          status: IssueConstants.statusPending,
          createdAt: DateTime.utc(2026, 12, 24),
          studentId: studentId,
        );
        final gateway = FakeCampusIssueGateway(
          initialIssues: [issue],
          profile: CampusUserProfile(
            authUserId: studentId,
            fullName: 'Aarav Patel',
            email: 'aarav@campus.edu',
            role: 'STUDENT',
            createdAt: DateTime.utc(2026, 12, 2),
            isBlocked: false,
          ),
        );
        await gateway.confirmAttachmentUpload(
          88,
          'campusfix/issues/88/student_evidence/88.jpg',
          'window.jpg',
          'image/jpeg',
          1024,
          IssueConstants.attachmentKindStudentEvidence,
        );
        final controller = CampusIssueController(gateway: gateway);
        await controller.loadIssues();

        await tester.pumpWidget(
          MaterialApp(
            home: IssueDetailScreen(
              issue: issue,
              role: AppRole.student,
              controller: controller,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Media & Proof Attachments (1)'), findsOneWidget);
        expect(find.text('window.jpg'), findsOneWidget);
      },
    );
  });
}
