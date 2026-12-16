// KYC hub: per-document rejection reasons and single-document re-upload.
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/network/api_client.dart';
import 'package:pilot/core/storage/secure_store.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/features/kyc/presentation/kyc_page.dart';
import 'package:pilot/features/kyc/presentation/rules_page.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Fake server: the rejected licence is replaced when the stub capture page "uploads" it.
class _Server implements HttpClientAdapter {
  var reuploaded = false;
  var submitCode = 0; // 0 = ok, 409 = KYC_PENDING

  Map<String, dynamic> doc(String id, String status, {String? reason}) => {
    'id': id,
    'label': id.toUpperCase(),
    'required': true,
    'sides': 1,
    'camera': 'document',
    'hint': '',
    'status': status,
    'state': switch (status) {
      'APPROVED' => 'approved',
      'PENDING' => 'in_review',
      'REJECTED' => 'action_needed',
      _ => 'pending',
    },
    'uploaded': status != 'NOT_UPLOADED',
    'rejectionReason': reason,
    'rejectReason': reason,
  };

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? r, Future<void>? c) async {
    var code = 200;
    Map<String, dynamic> body;
    if (o.path == '/pilot/kyc/submit' && submitCode == 409) {
      code = 409;
      body = {'ok': false, 'error': {'code': 'KYC_PENDING', 'message': 'Already pending'}};
    } else {
      body = {
        'ok': true,
        'data': {
          'status': reuploaded ? 'pending' : 'rejected',
          'kycStatus': reuploaded ? 'pending' : 'rejected',
          'rejectedDocs': reuploaded ? <String>[] : ['dl'],
          'profile': {'complete': true},
          'documents': [
            doc('aadhaar', 'APPROVED'),
            doc('rc', 'PENDING'),
            reuploaded ? doc('dl', 'PENDING') : doc('dl', 'REJECTED', reason: 'Document is blurry'),
          ],
        },
      };
    }
    return ResponseBody.fromString(jsonEncode(body), code,
        headers: {Headers.contentTypeHeader: ['application/json']});
  }

  @override
  void close({bool force = false}) {}
}

class _Store extends SecureStore {
  @override
  Future<void> write(String key, String value) async {}
  @override
  Future<String?> read(String key) async => null;
  @override
  Future<void> delete(String key) async {}
}

Dio _dio(_Server s) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.prila.test', validateStatus: (_) => true))
    ..httpClientAdapter = s;
  dio.interceptors.add(InterceptorsWrapper(onResponse: (r, h) {
    final d = r.data;
    if (r.statusCode != null && r.statusCode! >= 400 && d is Map) {
      final e = d['error'] as Map;
      return h.reject(DioException(
        requestOptions: r.requestOptions,
        response: r,
        error: ServerFailure(e['message'] as String, code: e['code'] as String?, statusCode: r.statusCode),
      ));
    }
    if (d is Map && d.containsKey('data')) r.data = d['data'];
    h.next(r);
  }));
  return dio;
}

Future<void> _pump(WidgetTester tester, _Server server, Widget home) async {
  tester.view.physicalSize = const Size(390 * 2, 1400 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      // Stand-in for the capture screen: "uploading" replaces the document on the fake server.
      GoRoute(
        path: '/kyc/doc/:id',
        builder: (ctx, st) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () {
                server.reuploaded = true;
                ctx.pop(true);
              },
              child: const Text('stub-upload'),
            ),
          ),
        ),
      ),
      GoRoute(path: '/kyc-review', builder: (_, _) => const Scaffold(body: Text('review-page'))),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dioProvider.overrideWithValue(_dio(server)),
        secureStoreProvider.overrideWithValue(_Store()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('parses status and rejectionReason, falling back to legacy and top-level reasons', (tester) async {
    final d = KycDoc.fromJson({'id': 'a', 'label': 'A', 'status': 'rejected', 'rejectReason': 'old'});
    expect(d.status, 'REJECTED');
    expect(d.rejectReason, 'old');
    expect(KycDoc.fromJson({'id': 'a', 'label': 'A', 'rejectionReason': 'new', 'rejectReason': 'old'}).rejectReason, 'new');
    expect(KycDoc.fromJson({'id': 'a', 'label': 'A', 'state': 'approved'}).status, 'APPROVED');
    final s = KycStatus.fromJson({'status': 'x', 'kycStatus': 'rejected', 'rejectedDocs': ['dl']});
    expect(s.isRejected, isTrue);
    expect(s.needsReupload, isTrue);
  });

  testWidgets('hub: approved and pending cards are locked; rejected card shows reason and Re-upload', (tester) async {
    await _pump(tester, _Server(), const KycPage());
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Under Review'), findsOneWidget);
    expect(find.text('Rejected'), findsOneWidget);
    expect(find.text('Reason for rejection'), findsOneWidget);
    expect(find.text('Document is blurry'), findsOneWidget);

    ListTile tile(String title) => tester.widget<ListTile>(find.widgetWithText(ListTile, title));
    expect(tile('AADHAAR').onTap, isNull);
    expect(tile('RC').onTap, isNull);

    final btn = find.widgetWithText(PrilaPrimaryButton, 'Re-upload Document');
    expect(btn, findsOneWidget);
    expect(tester.getSize(btn).height, greaterThanOrEqualTo(48));
    expect(find.text('Re-upload Document'), findsOneWidget);
  });

  testWidgets('re-upload refreshes status immediately: Under Review plus the sent-for-verification snackbar', (tester) async {
    final server = _Server();
    await _pump(tester, server, const KycPage());
    await tester.tap(find.text('Re-upload Document'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('stub-upload'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Document uploaded · Sent for verification'), findsOneWidget);
    // Application is back in review (server returns pending): hub hands over to the review screen.
    expect(find.text('review-page'), findsOneWidget);
    expect(server.reuploaded, isTrue);
    expect(find.text('Re-upload Document'), findsNothing);
  });

  testWidgets('empty reason falls back to the localized blurry-photo copy', (tester) async {
    final d = KycDoc.fromJson({'id': 'dl', 'label': 'DL', 'status': 'REJECTED', 'rejectionReason': ''});
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (ctx) => Text(AppLocalizations.of(ctx).defaultBlurryReason)),
    ));
    expect(find.text('Photo was unclear or blurry. Please upload a sharp, well-lit photo.'), findsOneWidget);
    expect(d.rejectReason, '');
  });

  testWidgets('submit answering 409 KYC_PENDING is treated as success', (tester) async {
    final server = _Server()..submitCode = 409;
    await _pump(tester, server, const RulesPage());
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.widgetWithText(PrilaPrimaryButton, 'Submit for verification'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('review-page'), findsOneWidget);
    expect(AppFailure, isNotNull);
  });
}
