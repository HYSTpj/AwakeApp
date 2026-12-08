import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_mode.dart';

/// Figma の「確定版ホーム画面」ヘッダーに対応する共通ヘッダー（新UI版）。
///
/// [mode] によって ModeSwitch（管理者/メンバー切替）の強調表示が変わる。
/// アバター画像は[avatarUrl]を渡せばその値を優先表示し（テスト・プレビュー用）、
/// 省略時はSupabaseの`profiles.avatar_url`から現在のユーザーの画像を取得する。
/// ナビゲーション（遷移）はタップ時のコールバックとして呼び出し元に委譲する。
class CommonHeaderNew extends StatelessWidget implements PreferredSizeWidget {
  const CommonHeaderNew({
    super.key,
    required this.mode,
    this.avatarUrl,
    this.onModeChanged,
    this.onProfileTap,
  });

  final AppMode mode;
  final String? avatarUrl;
  final ValueChanged<AppMode>? onModeChanged;
  final VoidCallback? onProfileTap;

  static const Color _background = Color(0xFFEC5B13);
  static const Color _borderColor = Colors.black;

  static const Key memberSwitchKey = Key('common_header_new_member_switch');
  static const Key adminSwitchKey = Key('common_header_new_admin_switch');
  static const Key profileButtonKey = Key('common_header_new_profile_button');

  static const double preferredHeight = 64;

  @override
  Size get preferredSize => const Size.fromHeight(preferredHeight);

  @override
  Widget build(BuildContext context) {
    // Scaffold は appBar に対して preferredSize.height + ステータスバー分の
    // 高さを確保するが、その分の余白は appBar ウィジェット自身が consume する
    // 必要がある（Scaffoldが自動で中身を下にずらしてくれるわけではない）。
    final topInset = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      height: 64 + topInset,
      padding: EdgeInsets.only(top: 24 + topInset, right: 10, bottom: 16),
      decoration: const BoxDecoration(
        color: _background,
        border: Border(bottom: BorderSide(color: _borderColor, width: 3)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          const Positioned(
            left: 0,
            right: 0,
            top: -9,
            child: Center(child: _AppNameLabel()),
          ),
          Positioned(
            left: 10,
            top: -28,
            child: _ModeSwitch(mode: mode, onChanged: onModeChanged),
          ),
          Positioned(
            right: 0,
            top: -21,
            child: _ProfileSettingButton(
              key: profileButtonKey,
              avatarUrl: avatarUrl,
              onTap: onProfileTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _AppNameLabel extends StatelessWidget {
  const _AppNameLabel();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'AWAKE',
      style: TextStyle(
        color: Color(0xFF0F172A),
        fontSize: 16,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.4,
      ),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, this.onChanged});

  final AppMode mode;
  final ValueChanged<AppMode>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF6B7280),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black, width: 3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeSwitchButton(
            key: CommonHeaderNew.memberSwitchKey,
            active: mode == AppMode.member,
            activeColor: const Color(0xFFFF7A1A),
            assetName: 'assets/icons/common_layout/icon_sunrise.svg',
            iconSize: 24,
            onTap: () => onChanged?.call(AppMode.member),
          ),
          const SizedBox(width: 12),
          _ModeSwitchButton(
            key: CommonHeaderNew.adminSwitchKey,
            active: mode == AppMode.admin,
            activeColor: const Color(0xFF2563EB),
            assetName: 'assets/icons/common_layout/icon_glasses.svg',
            iconSize: 24,
            iconWidth: 26,
            onTap: () => onChanged?.call(AppMode.admin),
          ),
        ],
      ),
    );
  }
}

class _ModeSwitchButton extends StatelessWidget {
  const _ModeSwitchButton({
    super.key,
    required this.active,
    required this.activeColor,
    required this.assetName,
    required this.iconSize,
    this.iconWidth,
    this.onTap,
  });

  final bool active;
  final Color activeColor;
  final String assetName;
  final double iconSize;
  final double? iconWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: active ? activeColor : const Color(0xFFD1D5DA),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.black, width: 3),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.85),
                    blurRadius: 14,
                  ),
                  const BoxShadow(color: Colors.black, offset: Offset(4, 4)),
                ]
              : const [BoxShadow(color: Colors.black, offset: Offset(4, 4))],
        ),
        padding: const EdgeInsets.all(3),
        child: Center(
          child: Opacity(
            opacity: active ? 1 : 0.4,
            child: SvgPicture.asset(
              assetName,
              width: iconWidth ?? iconSize,
              height: iconSize,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileSettingButton extends StatefulWidget {
  const _ProfileSettingButton({super.key, this.avatarUrl, this.onTap});

  final String? avatarUrl;
  final VoidCallback? onTap;

  @override
  State<_ProfileSettingButton> createState() => _ProfileSettingButtonState();
}

class _ProfileSettingButtonState extends State<_ProfileSettingButton> {
  Future<Map<String, dynamic>?>? _avatarFuture;

  @override
  void initState() {
    super.initState();
    _initAvatarFuture();
  }

  @override
  void didUpdateWidget(_ProfileSettingButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // avatarUrl の有無が変わった場合のみ Future を作り直す
    if (oldWidget.avatarUrl != widget.avatarUrl) {
      _initAvatarFuture();
    }
  }

  void _initAvatarFuture() {
    // avatarUrl が明示指定されている場合は Supabase に問い合わせない
    if (widget.avatarUrl != null) {
      _avatarFuture = null;
      return;
    }
    final client = Supabase.instance.client;
    final currentUser = client.auth.currentUser;
    if (currentUser == null) {
      _avatarFuture = null;
      return;
    }
    _avatarFuture = client
        .from('profiles')
        .select('avatar_url')
        .eq('id', currentUser.id)
        .maybeSingle();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        child: Container(
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.fromBorderSide(
              BorderSide(color: Colors.black, width: 3),
            ),
            boxShadow: [BoxShadow(color: Colors.black, offset: Offset(4, 4))],
          ),
          child: ClipOval(child: _buildAvatar()),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final url = widget.avatarUrl;
    if (url != null) {
      if (url.isEmpty) return _placeholderAvatar();
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholderAvatar(),
      );
    }

    if (_avatarFuture == null) return _placeholderAvatar();

    return FutureBuilder<Map<String, dynamic>?>(
      future: _avatarFuture,
      builder: (context, snapshot) {
        final fetchedUrl = snapshot.data?['avatar_url'] as String?;
        if (fetchedUrl == null || fetchedUrl.isEmpty) {
          return _placeholderAvatar();
        }
        return Image.network(
          fetchedUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _placeholderAvatar(),
        );
      },
    );
  }

  Widget _placeholderAvatar() {
    return Image.asset(
      'assets/icons/common_layout/profile_placeholder.png',
      fit: BoxFit.cover,
    );
  }
}
