import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_application_1/presentation/views/group/common/group_list_page_new.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    const channel = MethodChannel('plugins.flutter.io/shared_preferences');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getAll') return <String, dynamic>{};
          return true;
        });

    try {
      await Supabase.initialize(
        url: 'https://dummy.supabase.co',
        publishableKey: 'dummy-anon-key-for-widget-testing',
      );
    } catch (_) {}
  });

  Widget buildWidget() => const MaterialApp(home: GroupListPageNew());

  group('GroupListPageNew', () {
    testWidgets('初期表示: グループ選択ドロップダウンが表示される', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pump();

      expect(find.byKey(GroupListPageNew.groupDropdownKey), findsOneWidget);
    });

    testWidgets('初期表示: グループ未選択のヒントが表示される', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pump();

      expect(find.byKey(GroupListPageNew.noGroupSelectedHintKey), findsOneWidget);
    });

    testWidgets('ドロップダウンにダミーグループ名が含まれる', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pump();

      await tester.tap(find.byKey(GroupListPageNew.groupDropdownKey));
      await tester.pumpAndSettle();

      for (final group in GroupListPageNew.dummyGroups) {
        expect(find.text(group.name).first, findsOneWidget);
      }
    });

    testWidgets('グループを選択するとヒントが消える', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pump();

      await tester.tap(find.byKey(GroupListPageNew.groupDropdownKey));
      await tester.pumpAndSettle();

      final firstGroup = GroupListPageNew.dummyGroups.first;
      await tester.tap(find.text(firstGroup.name).last);
      await tester.pumpAndSettle();

      expect(find.byKey(GroupListPageNew.noGroupSelectedHintKey), findsNothing);
    });

    testWidgets('グループを選択すると選択済みコンテンツが表示される', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pump();

      await tester.tap(find.byKey(GroupListPageNew.groupDropdownKey));
      await tester.pumpAndSettle();

      final firstGroup = GroupListPageNew.dummyGroups.first;
      await tester.tap(find.text(firstGroup.name).last);
      await tester.pumpAndSettle();

      expect(find.byKey(GroupListPageNew.groupSelectedContentKey), findsOneWidget);
    });
  });
}
