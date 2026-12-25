import 'dart:io';

import 'package:serverpod_cloud_storage/serverpod_cloud_storage.dart';

import 'src/auth/campus_fix_auth.dart';
import 'src/cache_busting.dart';
import 'src/campus_issues/campus_fix_ops_service.dart';
import 'src/campus_issues/sla_monitor_future_call.dart';
import 'src/generated/serverpod.dart';
import 'src/organizations/tenant_service.dart';
import 'src/web/routes/app_config_route.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // Initialize Serverpod. The generated Serverpod class is already connected
  // with your project's generated code.
  final pod = Serverpod(args);

  // Configure Serverpod 4.2 JWT + Email IDP authentication and RBAC.
  configureCampusFixAuth(pod);

  // Serve all files in the web/static relative directory under /web.
  // These are used by the default web page.
  pod.webServer.addRoute(
    StaticRoute.withCacheBusting(cacheBustingConfig),
    cacheBustingConfig.mountPrefix,
  );

  // Setup the app config route.
  // We build this configuration based on the servers api url and serve it to
  // the flutter app.
  pod.webServer.addRoute(
    AppConfigRoute(apiConfig: pod.config.apiServer),
    '/assets/assets/config.json',
  );

  // Checks if the flutter web app has been built and serves it if it has.
  final appDir = Directory(Uri(path: 'web/app').toFilePath());
  if (appDir.existsSync()) {
    // Serve the flutter web app under /.
    pod.webServer.addRoute(
      FlutterRoute(
        appDir,
        // If building the Flutter app with WASM, set the below parameter to
        // true and add the --wasm flag to the flutter build command.
        enableWasmHeaders: false,
      ),
      '/',
    );
  } else {
    // If the flutter web app has not been built, serve the build app page.
    final defaultRoute = StaticRoute.file(
      File(
        Uri(path: 'web/pages/build_flutter_app.html').toFilePath(),
      ),
    );

    pod.webServer.addMiddleware(
      FallbackMiddleware(
        fallback: defaultRoute,
        on: (response) => response.statusCode == 404,
      ).call,
      '/',
    );

    pod.webServer.addRoute(
      defaultRoute,
      '/**',
    );
  }

  // Configure cloud storage.
  // This setup works with Serverpod Cloud without extra configuration.
  // If you want to use a custom provider for cloud storage, replace these
  // with your preferred provider.
  pod.addCloudStorage(
    await ServerpodCloudProvider.private(
      fallback: () => DatabaseCloudStorage('private'),
    ),
  );
  pod.addCloudStorage(
    await ServerpodCloudProvider.public(
      fallback: () => DatabaseCloudStorage('public'),
    ),
  );

  // Start the server.
  await pod.start();

  // Promote any existing accounts whose emails match the server admin allowlist.
  await syncAllAllowlistedAdminScopes(pod);

  // Seed default departments/SLA policies and schedule recurring SLA monitor.
  await _initializeOpsAndSlaMonitor(pod);
}

Future<void> _initializeOpsAndSlaMonitor(Serverpod pod) async {
  final session = await pod.createSession();
  try {
    final defaultOrg = await TenantService.ensureDefaultOrganization(session);
    await CampusFixOpsService.ensureDefaults(
      session,
      organizationId: defaultOrg.id,
    );
  } catch (error, stackTrace) {
    session.log(
      'Skipping M8 default department/SLA seeding: $error',
      level: LogLevel.warning,
      exception: error,
      stackTrace: stackTrace,
    );
    return;
  } finally {
    await session.close();
  }

  try {
    await pod.futureCalls.cancel(SlaMonitorFutureCall.recurringIdentifier);
    await pod.futureCalls
        .callRecurring(identifier: SlaMonitorFutureCall.recurringIdentifier)
        .every(const Duration(minutes: 15))
        .slaMonitor
        .scanOverdue();
  } catch (error, stackTrace) {
    final logSession = await pod.createSession();
    try {
      logSession.log(
        'Unable to schedule CampusFix SLA monitor: $error',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
    } finally {
      await logSession.close();
    }
  }
}
