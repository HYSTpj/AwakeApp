import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_application_1/data/repositories/group_repository.dart';
import 'package:flutter_application_1/models/group.dart';
import 'package:flutter_application_1/presentation/viewmodels/group_view_model.dart';
import 'package:flutter_application_1/presentation/views/group/common/group_list_page_new.dart';

class MockGroupRepository extends Mock implements GroupRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockGroupRepository mockGroupRepository;
  late GroupViewModel viewModel;

  final testGroupA = Group(
    id: 'group-1',
    groupName: 'チームA',
    invitationCode: 'CODE01',
    createdAt: DateTime(2026, 1, 1),
    role: 0,
  );
  final testGroupB = Group(
    id: 'group-2',
    groupName: 'チームB',
    invitationCode: 'CODE02',
    createdAt: DateTime(2026, 1, 1),
    role: 1,
  );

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

  setUp(() {
    mockGroupRepository = MockGroupRepository();
    viewModel = GroupViewModel(mockGroupRepository);
    when(() => mockGroupRepository.getGroups())
        .thenAnswer((_) async => [testGroupA, testGroupB]);
  });

  Widget buildWidget() {
    return ChangeNotifierProvider<GroupViewModel>.value(
      value: viewModel,
      child: const MaterialApp(home: GroupListPageNew()),
    );
  }

  group('GroupListPageNew', () {
    testWidgets('初期表示: loadGroups が呼ばれること', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      verify(() => mockGroupRepository.getGroups()).called(1);
    });

    testWidgets('初期表示: グループ選択ドロップダウンが表示される', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.byKey(GroupListPageNew.groupDropdownKey), findsOneWidget);
    });

    testWidgets('初期表示: グループ未選択のヒントが表示される', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.byKey(GroupListPageNew.noGroupSelectedHintKey), findsOneWidget);
    });

    testWidgets('ドロップダウンに取得したグループ名が含まれる', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(GroupListPageNew.groupDropdownKey));
      await tester.pumpAndSettle();

      expect(find.text(testGroupA.groupName).first, findsOneWidget);
      expect(find.text(testGroupB.groupName).first, findsOneWidget);
    });

    testWidgets('グループを選択するとヒントが消える', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(GroupListPageNew.groupDropdownKey));
      await tester.pumpAndSettle();

      await tester.tap(find.text(testGroupA.groupName).last);
      await tester.pumpAndSettle();

      expect(find.byKey(GroupListPageNew.noGroupSelectedHintKey), findsNothing);
    });

    testWidgets('グループを選択すると選択済みコンテンツが表示される', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(GroupListPageNew.groupDropdownKey));
      await tester.pumpAndSettle();

      await tester.tap(find.text(testGroupA.groupName).last);
      await tester.pumpAndSettle();

      expect(find.byKey(GroupListPageNew.groupSelectedContentKey), findsOneWidget);
    });

    testWidgets('getGroups 失敗時: SnackBar にエラーメッセージが表示される', (tester) async {
      when(() => mockGroupRepository.getGroups())
          .thenThrow(Exception('network error'));

      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
    });
  });
}
