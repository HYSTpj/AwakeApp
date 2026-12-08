import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_application_1/presentation/views/common/app_mode.dart';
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
    return MaterialApp(home: Scaffold(body: child));
  }

  testWidgets('AWAKEのタイトルが表示される', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(const CommonHeaderNew(mode: AppMode.admin)),
    );

    expect(find.text('AWAKE'), findsOneWidget);
  });

  testWidgets('プロフィールボタンをタップするとコールバックが呼ばれる', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      buildTestableWidget(
        CommonHeaderNew(
          mode: AppMode.admin,
          onProfileTap: () => tapped = true,
        ),
      ),
    );

    await tester.tap(find.byKey(CommonHeaderNew.profileButtonKey));
    expect(tapped, isTrue);
  });

  testWidgets('ModeSwitchをタップするとモード変更コールバックが呼ばれる', (tester) async {
    AppMode? selected;
    await tester.pumpWidget(
      buildTestableWidget(
        CommonHeaderNew(
          mode: AppMode.admin,
          onModeChanged: (mode) => selected = mode,
        ),
      ),
    );

    await tester.tap(find.byKey(CommonHeaderNew.memberSwitchKey));
    expect(selected, AppMode.member);
  });

  testWidgets('avatarUrlが未指定・未ログインの場合はプレースホルダー画像が表示される',
      (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(const CommonHeaderNew(mode: AppMode.admin)),
    );
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<AssetImage>());
    expect(
      (image.image as AssetImage).assetName,
      'assets/icons/common_layout/profile_placeholder.png',
    );
  });

  testWidgets('avatarUrlが空文字の場合はプレースホルダー画像が表示される', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        const CommonHeaderNew(mode: AppMode.admin, avatarUrl: ''),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/icons/common_layout/profile_placeholder.png',
    );
  });

  BoxDecoration buttonDecoration(WidgetTester tester, Key key) {
    final container = tester.widget<Container>(
      find
          .descendant(of: find.byKey(key), matching: find.byType(Container))
          .first,
    );
    return container.decoration! as BoxDecoration;
  }

  group('メンバーモード', () {
    testWidgets('メンバーボタンがオレンジ色で表示される', (tester) async {
      await tester.pumpWidget(buildTestableWidget(
        const CommonHeaderNew(mode: AppMode.member, avatarUrl: ''),
      ));
      expect(buttonDecoration(tester, CommonHeaderNew.memberSwitchKey).color,
          const Color(0xFFFF7A1A));
    });

    testWidgets('メンバーボタンがアクティブ時にグロウ（影2つ）を持つ', (tester) async {
      await tester.pumpWidget(buildTestableWidget(
        const CommonHeaderNew(mode: AppMode.member, avatarUrl: ''),
      ));
      expect(
          buttonDecoration(tester, CommonHeaderNew.memberSwitchKey)
              .boxShadow
              ?.length,
          2);
    });

    testWidgets('管理者ボタンが非アクティブ色（グレー）で表示される', (tester) async {
      await tester.pumpWidget(buildTestableWidget(
        const CommonHeaderNew(mode: AppMode.member, avatarUrl: ''),
      ));
      expect(buttonDecoration(tester, CommonHeaderNew.adminSwitchKey).color,
          const Color(0xFFD1D5DA));
    });

    testWidgets('管理者ボタンが非アクティブ時にグロウなし（影1つ）', (tester) async {
      await tester.pumpWidget(buildTestableWidget(
        const CommonHeaderNew(mode: AppMode.member, avatarUrl: ''),
      ));
      expect(
          buttonDecoration(tester, CommonHeaderNew.adminSwitchKey)
              .boxShadow
              ?.length,
          1);
    });
  });

  group('管理者モード', () {
    testWidgets('管理者ボタンが青色で表示される', (tester) async {
      await tester.pumpWidget(buildTestableWidget(
        const CommonHeaderNew(mode: AppMode.admin, avatarUrl: ''),
      ));
      expect(buttonDecoration(tester, CommonHeaderNew.adminSwitchKey).color,
          const Color(0xFF2563EB));
    });

    testWidgets('管理者ボタンがアクティブ時にグロウ（影2つ）を持つ', (tester) async {
      await tester.pumpWidget(buildTestableWidget(
        const CommonHeaderNew(mode: AppMode.admin, avatarUrl: ''),
      ));
      expect(
          buttonDecoration(tester, CommonHeaderNew.adminSwitchKey)
              .boxShadow
              ?.length,
          2);
    });

    testWidgets('メンバーボタンが非アクティブ色（グレー）で表示される', (tester) async {
      await tester.pumpWidget(buildTestableWidget(
        const CommonHeaderNew(mode: AppMode.admin, avatarUrl: ''),
      ));
      expect(buttonDecoration(tester, CommonHeaderNew.memberSwitchKey).color,
          const Color(0xFFD1D5DA));
    });

    testWidgets('メンバーボタンが非アクティブ時にグロウなし（影1つ）', (tester) async {
      await tester.pumpWidget(buildTestableWidget(
        const CommonHeaderNew(mode: AppMode.admin, avatarUrl: ''),
      ));
      expect(
          buttonDecoration(tester, CommonHeaderNew.memberSwitchKey)
              .boxShadow
              ?.length,
          1);
    });
  });

  testWidgets('管理者スイッチをタップすると onModeChanged(AppMode.admin) が呼ばれる',
      (tester) async {
    AppMode? received;
    await tester.pumpWidget(buildTestableWidget(
      CommonHeaderNew(
        mode: AppMode.member,
        onModeChanged: (m) => received = m,
      ),
    ));
    await tester.tap(find.byKey(CommonHeaderNew.adminSwitchKey));
    expect(received, AppMode.admin);
  });
}
