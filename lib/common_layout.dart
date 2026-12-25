import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'presentation/views/group/group_list_page.dart';
import 'presentation/views/event/admin/create_event_page.dart';
import 'presentation/views/event/checkin/member_check_in_page.dart';
import 'presentation/views/ranking/ranking_page.dart';
import 'presentation/views/event/event_selection_home_page.dart';
import 'presentation/views/profile/profile_page.dart';
import 'presentation/viewmodels/auth_view_model.dart';

class CommonLayout extends StatefulWidget {
  final Widget body; // 各画面の代入する中身
  final Widget? floatingActionButton; // それぞれのページで使うボタン
  final String? groupId;
  final String? groupName;
  final String? eventId;
  final String? eventTitle;
  final int? myRole;

  const CommonLayout({
    super.key,
    required this.body,
    this.floatingActionButton,
    this.groupId,
    this.groupName,
    this.eventId,
    this.eventTitle,
    this.myRole,
  });


  @override
  State<CommonLayout> createState() => _CommonLayoutState();
}

class _CommonLayoutState extends State<CommonLayout> {
  static const _bottomNavigationItems = <BottomNavigationBarItem>[
    BottomNavigationBarItem(
      icon: Padding(
        padding: EdgeInsets.only(top: 25),
        child: Icon(Icons.group),
      ),
      label: 'group',
    ),
    BottomNavigationBarItem(
      icon: Padding(
        padding: EdgeInsets.only(top: 25),
        child: Icon(Icons.calendar_month),
      ),
      label: 'event',
    ),
    BottomNavigationBarItem(
      icon: Padding(
        padding: EdgeInsets.only(top: 25),
        child: Icon(Icons.qr_code),
      ),
      label: 'check-in',
    ),
  ];

  static const Color _themeColor = Colors.deepOrangeAccent;
  static const Color _backgroundColor = Color(0xFFF8F6F6);
  static const Color _borderColor = Color(0xFF1A1C1C);

  @override
  void initState() {
    super.initState();
    // プロフィールがまだ読み込まれていない場合は初回のみ読み込み
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authVm = context.read<AuthViewModel>();
      if (authVm.state.user == null && !authVm.state.isProfileLoading) {
        authVm.loadCurrentProfile();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 4.0),
        child: Container(
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: _borderColor, width: 4),
            ),
          ),
          child: _buildAppBar(context),
        ),
      ),
      body: widget.body,
      floatingActionButton: widget.floatingActionButton,
      floatingActionButtonLocation:
          FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      leadingWidth: 100,
      leading: _buildLeftIcons(context),
      title: const Text(
        'AWAKE',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      actions: _buildRightIcons(context),
      backgroundColor: _themeColor,
      foregroundColor: Colors.black,
      elevation: 0,
    );
  }
  Widget _buildLeftIcons(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.flag, color: Colors.black),
          onPressed: () {
            _onLeaderPressed(context);
          },
        ),
        IconButton(
          icon: const Icon(Icons.schedule, color: Colors.black),
          onPressed: () {
            _onMemberPressed(context);
          },
        ),
      ],
    );
  }

  ///AppBarの右側
  List<Widget> _buildRightIcons(BuildContext context) {
    // AuthViewModel を購読してアバター情報を取得
    final authViewModel = context.watch<AuthViewModel>();
    final user = authViewModel.state.user;
    final avatarUrl = user?.avatarUrl;

    return [
      Padding(
        padding: const EdgeInsets.only(right: 16),
        child: GestureDetector(
          onTap: () => _onProfilePressed(context),
          child: _buildAvatar(avatarUrl),
        ),
      ),
    ];
  }

  /// アバター表示用（画像エラー時も確実にフォールバックアイコンを表示）
  Widget _buildAvatar(String? avatarUrl) {
    const double radius = 18.0;

    if (avatarUrl == null || avatarUrl.isEmpty) {
      return Container(
        width: radius * 2,
        height: radius * 2,
        foregroundDecoration: const BoxDecoration(
          shape: BoxShape.circle,
          border: Border.fromBorderSide(
            BorderSide(color: _borderColor, width: 3),
          ),
        ),
        child: const CircleAvatar(
          radius: radius,
          backgroundColor: Colors.grey,
          child: Icon(Icons.person, color: Colors.white, size: 22),
        ),
      );
    }

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: const BoxDecoration(
        color: Colors.grey,
        shape: BoxShape.circle,
      ),
      foregroundDecoration: const BoxDecoration(
        shape: BoxShape.circle,
        border: Border.fromBorderSide(
          BorderSide(color: _borderColor, width: 3),
        ),
      ),
      child: ClipOval(
        child: Image.network(
          avatarUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(Icons.person, color: Colors.white, size: 22),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            );
          },
        ),
      ),
    );
  }


  Widget _buildBottomNavigationBar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _themeColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _borderColor, width: 4),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.black.withValues(alpha: 0.5),
          items: _bottomNavigationItems,
          onTap: (index) => _onNavigationTap(context, index),
        ),
      ),
    );
  }

  void _onNavigationTap(BuildContext context, int index) {
    if (index != 0) {
      if (widget.groupId == null || widget.myRole == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select group.')),
        );
        return;
      }
    }
    Widget? nextPage;
    switch (index) {
      case 0:
        nextPage = GroupListPage(initialGroupId: widget.groupId);
        break;
      case 1:

        if (widget.myRole == 0) {
            nextPage = CreateEventPage(
              groupId: widget.groupId!,
              myRole: widget.myRole!
          );
        } else {
          // 利用者の時
          if (widget.eventId == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please select event.')),
            );
          }else {
            nextPage = MemberCheckInPage(
              eventId: widget.eventId!,
              eventTitle: widget.eventTitle ?? '',
              groupId: widget.groupId!,
              groupName: widget.groupName ?? 'Group',
              myRole: widget.myRole!,
            );
          }
        }
        break;
      case 2:
        nextPage = const RankingPreview();
        break;
    }
    if (nextPage != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => nextPage!),
      );
    }
  }

  void _onLeaderPressed(BuildContext context) {
    // グループが選ばれていないとき
    if (widget.myRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select group.')),
      );
      return;
    }

    // 管理者のときだけ遷移を許可
    if (widget.myRole == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => GroupListPage(initialGroupId: widget.groupId)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('閲覧権限がありません（管理者のみ利用可能）')),
      );
    }
  }

  void _onMemberPressed(BuildContext context) {
    if (widget.groupId == null || widget.myRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select group.')),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => EventSelectionHome(
          groupId: widget.groupId!,
          groupName: widget.groupName ?? 'Group',
          myRole: widget.myRole!,
        ),
      ),
    );
  }

  // プロフィールボタンが押された時の処理
  void _onProfilePressed(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfilePage(),
      ),
    );

    debugPrint('プロフィールページへ遷移');
  }
}
