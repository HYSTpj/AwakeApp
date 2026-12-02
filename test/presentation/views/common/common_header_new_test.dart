import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/presentation/views/common/app_mode.dart';
import 'package:flutter_application_1/presentation/views/common/common_header_new.dart';

void main() {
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

  testWidgets('avatarUrlが無い場合はプレースホルダー画像が表示される', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(const CommonHeaderNew(mode: AppMode.admin)),
    );

    final imageFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/icons/common_layout/profile_placeholder.png',
    );
    expect(imageFinder, findsOneWidget);
  });
}
