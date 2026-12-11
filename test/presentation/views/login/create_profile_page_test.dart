import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_cropper_platform_interface/image_cropper_platform_interface.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_1/data/repositories/auth_repository.dart';
import 'package:flutter_application_1/data/repositories/group_repository.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';
import 'package:flutter_application_1/models/profile.dart';
import 'package:flutter_application_1/presentation/viewmodels/auth_view_model.dart';
import 'package:flutter_application_1/presentation/viewmodels/group_view_model.dart';
import 'package:flutter_application_1/presentation/views/login/create_profile_page.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockGroupRepository extends Mock implements GroupRepository {}

class MockImagePickerPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements ImagePickerPlatform {}

class MockImageCropperPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements ImageCropperPlatform {}

// Minimal valid 1×1 pixel PNG for image loading tests
final _minimalPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  late MockAuthRepository mockAuthRepository;
  late MockGroupRepository mockGroupRepository;
  late AuthViewModel authViewModel;
  late GroupViewModel groupViewModel;

  final testProfile = Profile(
    id: 'user-uuid-1234',
    nickname: 'TestUser',
    avatarUrl: null,
    sleepPastCount: 0,
    lateCount: 0,
    createdAt: DateTime.parse('2026-09-21T00:00:00Z'),
    updatedAt: DateTime.parse('2026-09-21T00:00:00Z'),
  );

  setUpAll(() {
    registerFallbackValue(File(''));
    registerFallbackValue(ImageSource.gallery);
    registerFallbackValue(const ImagePickerOptions());
  });

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    mockGroupRepository = MockGroupRepository();
    authViewModel = AuthViewModel(mockAuthRepository);
    groupViewModel = GroupViewModel(mockGroupRepository);
  });

  Widget createWidgetUnderTest() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>.value(value: authViewModel),
        ChangeNotifierProvider<GroupViewModel>.value(value: groupViewModel),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CreateAccountProfile(),
      ),
    );
  }

  group('CreateAccountProfile Widget Test', () {
    testWidgets('初期表示: 入力欄・各ボタンが表示されること', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('CREATE PROFILE'), findsOneWidget);
      expect(find.text('USER NAME'), findsOneWidget);
      expect(find.text('UPLOAD IMAGE'), findsOneWidget);
      expect(find.text('CREATE ACCOUNT'), findsOneWidget);
      expect(find.text('RETURN TO LOGIN'), findsOneWidget);
    });

    testWidgets('ユーザー名未入力でCREATE ACCOUNTをタップするとバリデーションエラーが表示されること', (
      tester,
    ) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'CREATE ACCOUNT'));
      await tester.pumpAndSettle();

      expect(find.text('ユーザー名を入力してください'), findsOneWidget);
      verifyNever(
        () => mockAuthRepository.updateProfile(
          nickname: any(named: 'nickname'),
          avatarImage: any(named: 'avatarImage'),
        ),
      );
    });

    testWidgets('アカウント作成成功時にupdateProfileが呼ばれグループ一覧へ遷移すること', (tester) async {
      when(
        () => mockAuthRepository.updateProfile(
          nickname: any(named: 'nickname'),
          avatarImage: any(named: 'avatarImage'),
        ),
      ).thenAnswer((_) async => testProfile);
      when(
        () => mockGroupRepository.getGroups(),
      ).thenAnswer((_) async => []);

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'TestUser');
      await tester.tap(find.widgetWithText(ElevatedButton, 'CREATE ACCOUNT'));
      await tester.pumpAndSettle();

      verify(
        () => mockAuthRepository.updateProfile(
          nickname: 'TestUser',
          avatarImage: null,
        ),
      ).called(1);
      // プロフィール作成画面が消えグループ一覧へ遷移していること
      expect(find.text('CREATE PROFILE'), findsNothing);
    });

    testWidgets('アカウント作成失敗時にスナックバーでエラーが表示されること', (tester) async {
      when(
        () => mockAuthRepository.updateProfile(
          nickname: any(named: 'nickname'),
          avatarImage: any(named: 'avatarImage'),
        ),
      ).thenThrow(Exception('Server Error'));

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'TestUser');
      await tester.tap(find.widgetWithText(ElevatedButton, 'CREATE ACCOUNT'));
      await tester.pumpAndSettle();

      expect(
        find.text('エラーが発生しました。しばらくしてから再度お試しください'),
        findsOneWidget,
      );
    });

    testWidgets('RETURN TO LOGINボタンタップで前の画面に戻ること', (tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthViewModel>.value(value: authViewModel),
            ChangeNotifierProvider<GroupViewModel>.value(value: groupViewModel),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CreateAccountProfile(),
                  ),
                ),
                child: const Text('Go to CreateProfile'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Go to CreateProfile'));
      await tester.pumpAndSettle();

      expect(find.text('CREATE PROFILE'), findsOneWidget);

      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'RETURN TO LOGIN'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'RETURN TO LOGIN'));
      await tester.pumpAndSettle();

      expect(find.text('CREATE PROFILE'), findsNothing);
      expect(find.text('Go to CreateProfile'), findsOneWidget);
    });
  });

  group('CreateAccountProfile 画像アップロード Tests', () {
    late MockImagePickerPlatform mockImagePickerPlatform;
    late MockImageCropperPlatform mockImageCropperPlatform;
    late ImagePickerPlatform originalPickerPlatform;
    late ImageCropperPlatform originalCropperPlatform;
    late File fakeImageFile;
    late Directory tempDir;

    setUp(() async {
      mockImagePickerPlatform = MockImagePickerPlatform();
      mockImageCropperPlatform = MockImageCropperPlatform();
      originalPickerPlatform = ImagePickerPlatform.instance;
      originalCropperPlatform = ImageCropperPlatform.instance;
      ImagePickerPlatform.instance = mockImagePickerPlatform;
      ImageCropperPlatform.instance = mockImageCropperPlatform;

      tempDir = await Directory.systemTemp.createTemp('create_profile_test_');
      fakeImageFile = File('${tempDir.path}/test.png');
      await fakeImageFile.writeAsBytes(_minimalPng);
    });

    tearDown(() async {
      ImagePickerPlatform.instance = originalPickerPlatform;
      ImageCropperPlatform.instance = originalCropperPlatform;
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    testWidgets('UPLOAD IMAGEタップでImagePickerが起動すること', (tester) async {
      when(
        () => mockImagePickerPlatform.getImageFromSource(
          source: any(named: 'source'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => null);

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'UPLOAD IMAGE'));
      await tester.pumpAndSettle();

      verify(
        () => mockImagePickerPlatform.getImageFromSource(
          source: any(named: 'source'),
          options: any(named: 'options'),
        ),
      ).called(1);
    });

    testWidgets('画像選択成功時にアバターの人アイコンが消えること', (tester) async {
      when(
        () => mockImagePickerPlatform.getImageFromSource(
          source: any(named: 'source'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => XFile(fakeImageFile.path));
      when(
        () => mockImageCropperPlatform.cropImage(
          sourcePath: any(named: 'sourcePath'),
          aspectRatio: any(named: 'aspectRatio'),
        ),
      ).thenAnswer((_) async => CroppedFile(fakeImageFile.path));

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.person), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'UPLOAD IMAGE'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.person), findsNothing);
    });

    testWidgets('画像選択キャンセル時にアバターが変化しないこと', (tester) async {
      when(
        () => mockImagePickerPlatform.getImageFromSource(
          source: any(named: 'source'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => null);

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'UPLOAD IMAGE'));
      await tester.pumpAndSettle();

      // ImagePickerが呼ばれるがキャンセルなのでCropperは呼ばれないこと
      verifyNever(
        () => mockImageCropperPlatform.cropImage(
          sourcePath: any(named: 'sourcePath'),
          aspectRatio: any(named: 'aspectRatio'),
        ),
      );
      expect(find.byIcon(Icons.person), findsOneWidget);
    });

    testWidgets('画像選択成功時にアバターがFileImageに変化すること', (tester) async {
      when(
        () => mockImagePickerPlatform.getImageFromSource(
          source: any(named: 'source'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => XFile(fakeImageFile.path));
      when(
        () => mockImageCropperPlatform.cropImage(
          sourcePath: any(named: 'sourcePath'),
          aspectRatio: any(named: 'aspectRatio'),
        ),
      ).thenAnswer((_) async => CroppedFile(fakeImageFile.path));

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 選択前: アバターにDecorationImageは設定されていない
      expect(
        find.byWidgetPredicate((widget) {
          if (widget is Container) {
            final d = widget.decoration;
            return d is BoxDecoration &&
                d.shape == BoxShape.circle &&
                d.image != null;
          }
          return false;
        }),
        findsNothing,
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'UPLOAD IMAGE'));
      await tester.pumpAndSettle();

      // 選択後: アバター円形ContainerにFileImageが設定されていること
      expect(
        find.byWidgetPredicate((widget) {
          if (widget is Container) {
            final d = widget.decoration;
            if (d is BoxDecoration &&
                d.shape == BoxShape.circle &&
                d.image != null) {
              return d.image!.image is FileImage;
            }
          }
          return false;
        }),
        findsOneWidget,
      );
    });

    testWidgets('トリミングキャンセル時にアバターが変化しないこと', (tester) async {
      when(
        () => mockImagePickerPlatform.getImageFromSource(
          source: any(named: 'source'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => XFile(fakeImageFile.path));
      when(
        () => mockImageCropperPlatform.cropImage(
          sourcePath: any(named: 'sourcePath'),
          aspectRatio: any(named: 'aspectRatio'),
        ),
      ).thenAnswer((_) async => null);

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'UPLOAD IMAGE'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.person), findsOneWidget);
    });
  });
}
