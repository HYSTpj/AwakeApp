import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_1/data/repositories/auth_repository.dart';
import 'package:flutter_application_1/presentation/viewmodels/auth_view_model.dart';
import 'package:flutter_application_1/presentation/views/login/login_page.dart';
import 'package:flutter_application_1/presentation/views/login/screen/signup_body.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;
  late AuthViewModel viewModel;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    viewModel = AuthViewModel(mockAuthRepository);
  });

  Future<void> pumpLoginPage(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthViewModel>.value(
        value: viewModel,
        child: const MaterialApp(
          locale: Locale('ja'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LoginPage(),
        ),
      ),
    );
  }

  // ログイン画面から「アカウント作成」ボタンを押してサインアップ画面へ切り替える
  Future<void> pumpSignupView(WidgetTester tester) async {
    await pumpLoginPage(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, 'アカウント作成'));
    await tester.pump();
  }

  // --- ログイン ---

  testWidgets(
    'メール・パスワードが空の場合、LOGINボタン押下でAuthRepository.signInが呼ばれず早期リターンすること',
    (tester) async {
      await pumpLoginPage(tester);

      await tester.tap(find.widgetWithText(ElevatedButton, 'ログイン'));
      await tester.pump();

      verifyNever(
        () => mockAuthRepository.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    },
  );

  testWidgets('メールのみ空（パスワードは入力済み）の場合も、signInが呼ばれず早期リターンすること', (tester) async {
    await pumpLoginPage(tester);

    await tester.enterText(find.byType(TextField).last, 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'ログイン'));
    await tester.pump();

    verifyNever(
      () => mockAuthRepository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('パスワードのみ空（メールは入力済み）の場合も、signInが呼ばれず早期リターンすること', (tester) async {
    await pumpLoginPage(tester);

    await tester.enterText(find.byType(TextField).first, 'test@example.com');
    await tester.tap(find.widgetWithText(ElevatedButton, 'ログイン'));
    await tester.pump();

    verifyNever(
      () => mockAuthRepository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('メール・パスワードが空の場合、LOGINボタン押下でSnackBarが表示されること', (tester) async {
    await pumpLoginPage(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'ログイン'));
    await tester.pump();

    expect(find.text('メールアドレスとパスワードを入力してください'), findsOneWidget);
  });

  testWidgets('アカウント作成ボタン押下でサインアップフォームが表示されること', (tester) async {
    await pumpLoginPage(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'アカウント作成'));
    await tester.pumpAndSettle();

    expect(find.byType(SignupBody), findsOneWidget);
  });

  testWidgets('サインアップ画面でログイン画面へ戻るボタン押下でログインフォームに戻ること', (tester) async {
    await pumpSignupView(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'ログイン画面へ戻る'));
    await tester.pump();

    expect(find.byType(SignupBody), findsNothing);
    expect(find.widgetWithText(ElevatedButton, 'ログイン'), findsOneWidget);
  });

  // --- サインアップ ---

  testWidgets(
    'メール・パスワードが空の場合、アカウント作成ボタン押下でAuthRepository.signUpが呼ばれず早期リターンすること',
    (tester) async {
      await pumpSignupView(tester);

      await tester.tap(find.widgetWithText(ElevatedButton, 'アカウント作成'));
      await tester.pump();

      verifyNever(
        () => mockAuthRepository.signUp(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    },
  );

  testWidgets('メールのみ空（パスワードは入力済み）の場合も、signUpが呼ばれず早期リターンすること', (tester) async {
    await pumpSignupView(tester);

    await tester.enterText(find.byType(TextField).last, 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'アカウント作成'));
    await tester.pump();

    verifyNever(
      () => mockAuthRepository.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('パスワードのみ空（メールは入力済み）の場合も、signUpが呼ばれず早期リターンすること', (tester) async {
    await pumpSignupView(tester);

    await tester.enterText(find.byType(TextField).first, 'test@example.com');
    await tester.tap(find.widgetWithText(ElevatedButton, 'アカウント作成'));
    await tester.pump();

    verifyNever(
      () => mockAuthRepository.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('メール・パスワードが空の場合、アカウント作成ボタン押下でSnackBarが表示されること', (tester) async {
    await pumpSignupView(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'アカウント作成'));
    await tester.pump();

    expect(find.text('メールアドレスとパスワードを入力してください'), findsOneWidget);
  });
}
