import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_application_1/data/repositories/admin_event_repository.dart';
import 'package:flutter_application_1/data/repositories/group_repository.dart';
import 'package:flutter_application_1/models/event.dart';
import 'package:flutter_application_1/models/group.dart';
import 'package:flutter_application_1/presentation/viewmodels/admin_event_view_model.dart';
import 'package:flutter_application_1/presentation/viewmodels/group_view_model.dart';
import 'package:flutter_application_1/presentation/views/group/common/group_list_page_with_event_new.dart';

class MockGroupRepository extends Mock implements GroupRepository {}
class MockAdminEventRepository extends Mock implements AdminEventRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockGroupRepository mockGroupRepository;
  late MockAdminEventRepository mockEventRepository;
  late GroupViewModel groupViewModel;
  late AdminEventViewModel eventViewModel;

  // ---- テスト用ダミーデータ ----

  final testGroup = Group(
    id: 'group-1',
    groupName: 'チームA',
    invitationCode: 'CODE01',
    createdAt: DateTime(2026, 1, 1),
    role: 0,
  );

  final testEvent = Event(
    id: 'event-1',
    groupId: 'group-1',
    title: '朝ミーティング',
    destinationName: '渋谷駅',
    arrivalTime: DateTime(2026, 12, 20, 9, 0),
    password: null,
    qrcodeId: null,
    status: '0',
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
  );

  // ---- 環境セットアップ ----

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
    mockEventRepository = MockAdminEventRepository();
    groupViewModel = GroupViewModel(mockGroupRepository);
    eventViewModel = AdminEventViewModel(mockEventRepository);

    when(() => mockGroupRepository.getGroups())
        .thenAnswer((_) async => [testGroup]);
    when(() => mockEventRepository.getEvents(any()))
        .thenAnswer((_) async => [testEvent]);
  });

  Widget buildWidget() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<GroupViewModel>.value(value: groupViewModel),
        ChangeNotifierProvider<AdminEventViewModel>.value(value: eventViewModel),
      ],
      child: const MaterialApp(home: GroupListPageWithEventNew()),
    );
  }

  group('GroupListPageWithEventNew', () {
    // TODO: テストケース①
    // 「初期表示: グループドロップダウンが表示される」
    // ヒント: group_list_page_new_test.dart の書き方を参考に
    testWidgets('初期表示: グループドロップダウンが表示される', (tester) async {
      // TODO: ここを実装してください
      // 1. buildWidget() をポンプする
      // 2. pumpAndSettle() で非同期処理を待つ
      // 3. GroupListPageWithEventNew.groupDropdownKey が存在することを expect する
      throw UnimplementedError();
    });

    // TODO: テストケース②
    // 「初期表示: イベントドロップダウンは操作不可（グループ未選択）」
    testWidgets('初期表示: イベントドロップダウンは操作不可', (tester) async {
      // TODO: ここを実装してください
      // ヒント: EventDropdownNew は enabled=false のとき onChanged が null になる
      //         DropdownButton の onChanged が null かどうかを確認するか、
      //         dropdownKey を tap してもイベント名が出ないことを確認する
      throw UnimplementedError();
    });

    // TODO: テストケース③
    // 「グループを選択するとイベント取得が呼ばれる」
    testWidgets('グループを選択すると loadEvents が呼ばれる', (tester) async {
      // TODO: ここを実装してください
      // 1. buildWidget() → pumpAndSettle()
      // 2. groupDropdownKey をタップしてドロップダウンを開く
      // 3. testGroup.groupName をタップして選択
      // 4. pumpAndSettle()
      // 5. verify(() => mockEventRepository.getEvents(testGroup.id)).called(1)
      throw UnimplementedError();
    });

    // TODO: テストケース④
    // 「グループ選択後: イベントドロップダウンが操作可能になる」
    testWidgets('グループ選択後: イベントドロップダウンが操作可能になる', (tester) async {
      // TODO: ここを実装してください
      throw UnimplementedError();
    });

    // TODO: テストケース⑤
    // 「イベントを選択するとコンテンツエリアが表示される」
    testWidgets('グループ・イベントを選択するとコンテンツが表示される', (tester) async {
      // TODO: ここを実装してください
      // 1. グループ選択 → pumpAndSettle()
      // 2. eventDropdownKey をタップ
      // 3. testEvent.title をタップして選択
      // 4. GroupListPageWithEventNew.groupSelectedContentKey が存在することを expect
      throw UnimplementedError();
    });
  });
}
