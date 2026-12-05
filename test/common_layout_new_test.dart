import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_application_1/common_layout_new.dart';
import 'package:flutter_application_1/presentation/views/common/common_footer_new.dart';
import 'package:flutter_application_1/presentation/views/common/common_header_new.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    const channel = MethodChannel('plugins.flutter.io/shared_preferences');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getAll') {
            return <String, dynamic>{};
          }
          return true;
        });

    try {
      await Supabase.initialize(
        url: 'https://dummy.supabase.co',
        publishableKey: 'dummy-anon-key-for-widget-testing',
      );
    } catch (_) {}
  });

  Widget buildTestableWidget(Widget child) {
    return MaterialApp(home: child);
  }

  testWidgets('bodyとヘッダー・フッターが表示される', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        const CommonLayoutNew(body: Text('dummy body')),
      ),
    );

    expect(find.text('dummy body'), findsOneWidget);
    expect(find.text('AWAKE'), findsOneWidget);
    expect(find.byKey(CommonFooterNew.plusButtonKey), findsOneWidget);
  });

  testWidgets('showFooterがfalseのときフッターが表示されない', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        const CommonLayoutNew(body: Text('dummy body'), showFooter: false),
      ),
    );

    expect(find.byKey(CommonFooterNew.plusButtonKey), findsNothing);
  });

  testWidgets('グループ未選択でフッターをタップするとガードメッセージが表示される', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(const CommonLayoutNew(body: Text('dummy body'))),
    );

    await tester.tap(find.byKey(CommonFooterNew.plusButtonKey));
    await tester.pump();

    expect(find.text('Please select group.'), findsOneWidget);
  });

  testWidgets('グループ選択済みでフッターをタップすると未実装メッセージが表示される', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        const CommonLayoutNew(
          body: Text('dummy body'),
          groupId: 'group-1',
        ),
      ),
    );

    await tester.tap(find.byKey(CommonFooterNew.plusButtonKey));
    await tester.pump();

    expect(find.textContaining('は未実装です'), findsOneWidget);
  });

  testWidgets('メンバーロールでは管理者モードへの切替が拒否される', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        const CommonLayoutNew(body: Text('dummy body'), myRole: 1),
      ),
    );

    await tester.tap(find.byKey(CommonHeaderNew.adminSwitchKey));
    await tester.pump();

    expect(find.text('閲覧権限がありません（管理者のみ利用可能）'), findsOneWidget);
  });
}
