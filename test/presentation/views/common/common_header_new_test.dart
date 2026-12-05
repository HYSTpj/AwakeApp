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
          mode: AppMode.member,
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

  testWidgets('avatarUrlが未指定・未ログインの場合はプレースホルダー画像が表示される', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(const CommonHeaderNew(mode: AppMode.admin)),
    );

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
}
