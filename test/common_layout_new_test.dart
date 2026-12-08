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

  testWidgets('myRoleが後から変わると表示モードも追従する', (tester) async {
    Color adminSwitchColor() {
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byKey(CommonHeaderNew.adminSwitchKey),
              matching: find.byType(Container),
            )
            .first,
      );
      return (container.decoration! as BoxDecoration).color!;
    }

    await tester.pumpWidget(
      buildTestableWidget(
        const CommonLayoutNew(body: Text('dummy body'), myRole: 0),
      ),
    );
    expect(adminSwitchColor(), const Color(0xFF2563EB)); // 管理者モードが選択中

    // 同じウィジェットツリーのままmyRoleだけをメンバーに変更する（再生成ではなくdidUpdateWidget経由）。
    await tester.pumpWidget(
      buildTestableWidget(
        const CommonLayoutNew(body: Text('dummy body'), myRole: 1),
      ),
    );

    expect(adminSwitchColor(), const Color(0xFFD1D5DA)); // メンバーモードに追従している
  });
}
