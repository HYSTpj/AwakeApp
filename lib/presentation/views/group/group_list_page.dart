import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/group_repository.dart';
import '../../../../models/group.dart';
import '../../viewmodels/group_view_model.dart';
import '../../../common_layout.dart';
import 'create_add_delete_page.dart';
import '../event/admin/event_list_page.dart';
import '../event/event_selection_home_page.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';

class GroupListPage extends StatefulWidget {
  final String? initialGroupId;

  const GroupListPage({super.key, this.initialGroupId});

  @override
  State<GroupListPage> createState() => _GroupListPageState();
}

class _GroupListPageState extends State<GroupListPage> {
  late final GroupViewModel _viewModel;
  String? selectedGroupId;
  String? selectedGroupName;
  int? myRole;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<GroupViewModel>();
    _viewModel.addListener(_onViewModelUpdated);
    // initState はビルドフェーズ中に実行されるため、loadGroups() 内の
    // notifyListeners() を同期的に呼ぶと祖先の Provider が dirty になり
    // 「setState() or markNeedsBuild() called during build」を引き起こす。
    // 現在のフレーム描画後まで初回ロードを遅らせることで回避する。
    WidgetsBinding.instance.addPostFrameCallback((_) => _initGroups());
  }

  Future<void> _initGroups() async {
    await _viewModel.loadGroups();
    // initialGroupId が渡されている場合は初期選択
    if (widget.initialGroupId != null && mounted) {
      final groups = _viewModel.state.groups;
      if (groups.any((g) => g.id == widget.initialGroupId)) {
        final role = await _fetchUserRole(widget.initialGroupId!);
        if (mounted && role != null) {
          final g = groups.firstWhere(
            (element) => element.id == widget.initialGroupId,
          );
          setState(() {
            selectedGroupId = widget.initialGroupId;
            selectedGroupName = g.groupName;
            myRole = role;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelUpdated);
    super.dispose();
  }

  bool _isShowingError = false;

  void _onViewModelUpdated() {
    if (!mounted) return;

    final errorMessage = _viewModel.state.errorMessage;
    if (errorMessage != null && !_isShowingError) {
      _isShowingError = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
        _viewModel.clearError();
        _isShowingError = false;
      });
    }

    setState(() {});
  }

  Future<int?> _fetchUserRole(String groupId) async {
    try {
      final role = await context.read<GroupRepository>().getRole(groupId);
      return role;
    } catch (e) {
      debugPrint('ロール取得エラー: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {

    final groups = _viewModel.state.groups;
    final isLoading = _viewModel.state.isLoading;

    return CommonLayout(
      groupId: selectedGroupId,
      groupName: selectedGroupName,
      myRole: myRole,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black, width: 4),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedGroupId,
                      isExpanded: true,
                      dropdownColor: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.black,
                        size: 28,
                      ),
                      hint: Text(
                        AppLocalizations.of(context)!.groupName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1C1C),
                          letterSpacing: 0.5,
                        ),
                      ),
                      selectedItemBuilder: (BuildContext context) {
                        return [
                          ...groups.map((Group group) {
                            return Text(
                              group.groupName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1C1C),
                                letterSpacing: 0.5,
                              ),
                            );
                          }),
                          const Text(
                            'CREATE OR ADD OR DELETE',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFFF5C00),
                            ),
                          ),
                        ];
                      },
                      items: [
                        ...groups.map((Group group) {
                          return DropdownMenuItem<String>(
                            value: group.id,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  group.groupName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1A1C1C),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(text: group.invitationCode),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          AppLocalizations.of(context)!.copiedInvitationCode
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Icon(
                                    Icons.content_copy,
                                    color: Colors.black,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        DropdownMenuItem<String>(
                          value: 'create_add_delete',
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.createOrAddOrDelete,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFFF5C00),
                                ),
                              ),
                              Icon(Icons.add_box, color: Color(0xFFFF5C00)),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (String? value) async {
                        if (value == null) return;

                        if (value == 'create_add_delete') {
                          final result = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const CreateOrAddOrDeletePage(),
                            ),
                          );

                          if (result == true) {
                            await _viewModel.loadGroups();
                            if (!mounted) return;
                            setState(() {
                              selectedGroupId = null;
                              selectedGroupName = null;
                              myRole = null;
                            });
                          }
                        } else {
                          final int? role = await _fetchUserRole(value);
                          if (!context.mounted) return;

                          // ロールが取得できない場合は管理者(0)に偽装せずエラー表示
                          if (role == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context)!.failedToGetRole
                                )
                              ),
                            );
                            return;
                          }

                          final targetGroup = groups.firstWhere(
                            (g) => g.id == value,
                          );

                          // 一般メンバー（role == 1）
                          if (role == 1) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EventSelectionHome(
                                  groupId: value,
                                  groupName: targetGroup.groupName,
                                  myRole: role,
                                ),
                              ),
                            );
                            return;
                          }

                          // 管理者の場合はその場で選択
                          setState(() {
                            selectedGroupId = value;
                            selectedGroupName = targetGroup.groupName;
                            myRole = role;
                          });

                          debugPrint("グループ $value (役割: $myRole) を選択");
                        }
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: selectedGroupId == null
                      ? Center(
                          child: Text(
                            AppLocalizations.of(context)!.selectGroup
                            )
                        )
                      : EventListPage(
                          groupId: selectedGroupId!,
                          myRole: myRole ?? 1,
                        ),
                ),
              ],
            ),
    );
  }
}
