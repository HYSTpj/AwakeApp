import 'package:flutter/material.dart';

import 'presentation/views/common/app_mode.dart';
import 'presentation/views/common/common_footer_new.dart';
import 'presentation/views/common/common_header_new.dart';

/// 新UI版の共通レイアウト（ヘッダー/フッター）。
///
/// Phase1（UI実装 / #227, #228）向けのため、データ接続・ViewModelには依存せず、
/// 全てコンストラクタ引数で渡されたダミー値で表示する。各画面の新UI版が
/// 実装され次第（#229以降）、本ファイルの各ガード判定後の遷移先を実際の
/// Navigator呼び出しに差し替える想定（#209）。
class CommonLayoutNew extends StatefulWidget {
  final Widget body;
  final Widget? floatingActionButton;
  final bool showFooter;
  final String? groupId;
  final String? groupName;
  final String? eventId;
  final String? eventTitle;
  // 0: 管理者, それ以外: メンバー
  final int? myRole;
  final String? avatarUrl;

  const CommonLayoutNew({
    super.key,
    required this.body,
    this.floatingActionButton,
    this.showFooter = true,
    this.groupId,
    this.groupName,
    this.eventId,
    this.eventTitle,
    this.myRole,
    this.avatarUrl,
  });

  @override
  State<CommonLayoutNew> createState() => _CommonLayoutNewState();
}

class _CommonLayoutNewState extends State<CommonLayoutNew> {
  static const Color _backgroundColor = Color(0xFFF8F6F6);

  late AppMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.myRole == 0 ? AppMode.admin : AppMode.member;
  }

  @override
  void didUpdateWidget(covariant CommonLayoutNew oldWidget) {
    super.didUpdateWidget(oldWidget);
    // myRoleが変わった場合に追従させないと、権限変更後も古いモードのヘッダー/
    // フッターが表示されたままになる（initStateは最初の1回しか呼ばれないため）。
    if (oldWidget.myRole != widget.myRole) {
      _mode = widget.myRole == 0 ? AppMode.admin : AppMode.member;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      // フッターのピル以外の余白部分を透明にし、bodyの内容が透けて見えるようにする。
      extendBody: true,
      appBar: CommonHeaderNew(
        mode: _mode,
        avatarUrl: widget.avatarUrl,
        onModeChanged: _onModeChanged,
        onProfileTap: () => _comingSoon(context, 'プロフィール画面（#232）'),
      ),
      body: widget.body,
      floatingActionButton: widget.floatingActionButton,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: widget.showFooter
          ? CommonFooterNew(
              mode: _mode,
              onHomeTap: () => _onGroupGuarded(context, 'ホーム画面（#233/#242）'),
              onEventCreateTap: () =>
                  _onGroupGuarded(context, 'イベント作成画面（#233/#243）'),
              onForumTap: () => _comingSoon(context, 'フォーラム機能'),
              onRankingTap: () => _onGroupGuarded(context, 'ランキング画面（#250）'),
              onPlusTap: () => _onGroupGuarded(context, '投稿作成画面（#249）'),
            )
          : null,
    );
  }

  void _onModeChanged(AppMode mode) {
    if (_mode == mode) return;

    // 管理者モードへの切替は管理者ロール（myRole == 0）のときのみ許可する。
    if (mode == AppMode.admin && widget.myRole != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('閲覧権限がありません（管理者のみ利用可能）')),
      );
      return;
    }

    setState(() => _mode = mode);
  }

  // 遷移先の新UI版画面がまだ無いため、グループ未選択時と同じガード判定のみ
  // 行い、実際の遷移は対応するissueの実装時にNavigator呼び出しへ差し替える。
  void _onGroupGuarded(BuildContext context, String destination) {
    if (widget.groupId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select group.')));
      return;
    }
    _comingSoon(context, destination);
  }

  void _comingSoon(BuildContext context, String destination) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$destination は未実装です')));
  }
}
