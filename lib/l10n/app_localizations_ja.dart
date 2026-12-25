// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get loginRequiredFields => 'メールアドレスとパスワードを入力してください';

  @override
  String get loginFailed => 'ログインに失敗しました';

  @override
  String get invalidCredentials => 'メールアドレスまたはパスワードが正しくありません';

  @override
  String get emailAlreadyRegistered => 'このメールアドレスは既に登録されています';

  @override
  String get authErrorGeneric => 'エラーが発生しました。しばらくしてから再度お試しください';

  @override
  String get signupFailed => 'アカウント作成に失敗しました';

  @override
  String get userNameRequired => 'ユーザー名を入力してください';

  @override
  String get notLoggedIn => 'ログインしていません';

  @override
  String get profileSaveFailed => '基本情報の保存に失敗しました';

  @override
  String get createProfile => 'プロフィール作成';

  @override
  String get createProfileDescription => 'プロフィール画像とユーザー名を設定します';

  @override
  String get userName => 'ユーザー名';

  @override
  String get enterUserName => 'ユーザー名を入力';

  @override
  String get profilePicture => 'プロフィール画像';

  @override
  String get uploadImage => '画像をアップロード';

  @override
  String get createAccount => 'アカウント作成';

  @override
  String get returnToLogin => 'ログイン画面へ戻る';

  @override
  String get signIn => 'ログイン';

  @override
  String get loginCatchCopy => '遅刻するものには汚名を\n間に合うものには称号を';

  @override
  String get emailAddress => 'メールアドレス';

  @override
  String get password => 'パスワード';

  @override
  String get login => 'ログイン';

  @override
  String get signupTitle => 'アカウント作成';

  @override
  String get signupCatchCopy => 'ようこそAWAKEへ。\nさっそく始めましょう';

  @override
  String get invitationCode => '招待コード';

  @override
  String get enterInvitationCode => '招待コードを入力してください';

  @override
  String get pleaseLogIn => 'ログインしてください';

  @override
  String get joinedGroup => 'グループに参加しました';

  @override
  String get errorOccurred => 'エラーが発生しました';

  @override
  String get add => '参加';

  @override
  String get createGroup => 'グループ作成';

  @override
  String get addGroup => 'グループ参加';

  @override
  String get deleteGroup => 'グループ脱退';

  @override
  String get enterGroupName => 'グループ名を入力してください';

  @override
  String get createdNewGroup => 'グループを作成しました';

  @override
  String get enterNewGroupName => '新しいグループ名を入力';

  @override
  String get create => '作成';

  @override
  String get confirmation => '確認';

  @override
  String get leaveGroupConfirmation => '本当にこのグループから脱退しますか？';

  @override
  String get cancel => 'キャンセル';

  @override
  String get delete => '脱退';

  @override
  String get leftGroup => 'グループから脱退しました';

  @override
  String get enterInvitationCodeToLeave => '脱退する招待コードを入力';

  @override
  String get deleteGroupAction => '脱退';

  @override
  String get groupName => 'グループ名';

  @override
  String get copiedInvitationCode => '招待コードをコピーしました';

  @override
  String get createOrAddOrDelete => 'グループ作成・参加・脱退';

  @override
  String get failedToGetRole => '権限情報を取得できませんでした';

  @override
  String get selectGroup => 'グループを選択';
}
