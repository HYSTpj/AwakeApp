import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_1/data/repositories/admin_event_repository.dart';
import 'package:flutter_application_1/data/repositories/auth_repository.dart';
import 'package:flutter_application_1/data/repositories/group_repository.dart';
import 'package:flutter_application_1/models/group.dart';
import 'package:flutter_application_1/presentation/viewmodels/admin_event_view_model.dart';
import 'package:flutter_application_1/presentation/viewmodels/auth_view_model.dart';
import 'package:flutter_application_1/presentation/viewmodels/group_view_model.dart';
import 'package:flutter_application_1/presentation/views/group/group_list_page.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';

class MockGroupRepository extends Mock implements GroupRepository {}
class MockAdminEventRepository extends Mock implements AdminEventRepository {}
class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockGroupRepository mockGroupRepository;
  late MockAdminEventRepository mockAdminEventRepository;
  late MockAuthRepository mockAuthRepository;
  late GroupViewModel groupViewModel;
  late AdminEventViewModel adminEventViewModel;
  late AuthViewModel authViewModel;

  final adminGroup = Group(
    id: 'group-1',
    groupName: 'チームA',
    invitationCode: 'CODE01',
    createdAt: DateTime(2026, 1, 1),
    role: 0, // 管理者
  );

  setUpAll(() async {
    const channel = MethodChannel('plugins.flutter.io/shared_preferences');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getAll') return <String, dynamic>{};
          return true;
        });
  });

  setUp(() {
    mockGroupRepository = MockGroupRepository();
    mockAdminEventRepository = MockAdminEventRepository();
    mockAuthRepository = MockAuthRepository();

    groupViewModel = GroupViewModel(mockGroupRepository);
    adminEventViewModel = AdminEventViewModel(mockAdminEventRepository);
    authViewModel = AuthViewModel(mockAuthRepository);

    when(() => mockGroupRepository.getGroups())
        .thenAnswer((_) async => [adminGroup]);
    when(() => mockAdminEventRepository.getEvents(any()))
        .thenAnswer((_) async => []);
    when(() => mockAuthRepository.currentUserId).thenReturn('user-1');
    when(() => mockAuthRepository.getCurrentProfile())
        .thenAnswer((_) async => null);
  });

  Widget buildWidget({String? initialGroupId}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<GroupViewModel>.value(value: groupViewModel),
        Provider<GroupRepository>.value(value: mockGroupRepository),
        ChangeNotifierProvider<AdminEventViewModel>.value(
          value: adminEventViewModel,
        ),
        ChangeNotifierProvider<AuthViewModel>.value(value: authViewModel),
      ],
      child: MaterialApp(
        locale: const Locale('ja'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: GroupListPage(initialGroupId: initialGroupId),
      ),
    );
  }

  group('GroupListPage - getRole 冗長呼び出しの除去', () {
    testWidgets('管理者グループ選択時: GroupRepository.getRole() が呼ばれないこと',
        (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();

      await tester.tap(find.text(adminGroup.groupName).last);
      await tester.pumpAndSettle();

      verifyNever(() => mockGroupRepository.getRole(any()));
    });

    testWidgets('initialGroupId ありで起動時: GroupRepository.getRole() が呼ばれないこと',
        (tester) async {
      await tester.pumpWidget(buildWidget(initialGroupId: adminGroup.id));
      await tester.pumpAndSettle();

      verifyNever(() => mockGroupRepository.getRole(any()));
    });
  });
}
