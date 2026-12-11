import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../common_layout_new.dart';
import '../../../../models/group.dart';
import '../../../viewmodels/group_view_model.dart';

/// グループ一覧画面（新UI版 / common）。
///
/// 将来のイベント選択対応:
/// - [_selectedEventId] / [_selectedEventTitle] を setState で更新する
/// - [CommonLayoutNew] にはすでに eventId / eventTitle を渡す口がある
class GroupListPageNew extends StatefulWidget {
  const GroupListPageNew({super.key});

  static const Key groupDropdownKey = Key('group_list_new_dropdown');
  static const Key noGroupSelectedHintKey = Key('group_list_new_no_group_hint');
  static const Key groupSelectedContentKey = Key('group_list_new_group_content');

  @override
  State<GroupListPageNew> createState() => _GroupListPageNewState();
}

class _GroupListPageNewState extends State<GroupListPageNew> {
  late final GroupViewModel _viewModel;

  Group? _selectedGroup;

  // 将来のイベント選択で使用する
  String? _selectedEventId;
  String? _selectedEventTitle;

  bool _isShowingError = false;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<GroupViewModel>();
    _viewModel.addListener(_onViewModelUpdated);
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewModel.loadGroups());
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelUpdated);
    super.dispose();
  }

  void _onViewModelUpdated() {
    if (!mounted) return;

    final errorMessage = _viewModel.state.errorMessage;
    if (errorMessage != null && !_isShowingError) {
      _isShowingError = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage)))
            .closed
            .then((_) => _isShowingError = false);
        _viewModel.clearError();
      });
    }

    // groups / isLoading の変化を画面に反映するために再描画をトリガーする
    setState(() {});
  }

  void _onGroupSelected(String groupId) {
    final group = _viewModel.state.groups.firstWhere((g) => g.id == groupId);
    setState(() {
      _selectedGroup = group;
      // グループ切替時はイベント選択をリセットする
      _selectedEventId = null;
      _selectedEventTitle = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CommonLayoutNew(
      groupId: _selectedGroup?.id,
      groupName: _selectedGroup?.groupName,
      eventId: _selectedEventId,
      eventTitle: _selectedEventTitle,
      myRole: _selectedGroup?.role,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_viewModel.state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        _GroupDropdown(
          selectedGroupId: _selectedGroup?.id,
          groups: _viewModel.state.groups,
          onSelected: _onGroupSelected,
        ),
        Expanded(
          child: _selectedGroup == null
              ? _NoGroupSelectedHint()
              : _GroupSelectedContent(groupName: _selectedGroup!.groupName),
        ),
      ],
    );
  }
}

class _GroupDropdown extends StatelessWidget {
  const _GroupDropdown({
    required this.selectedGroupId,
    required this.groups,
    required this.onSelected,
  });

  final String? selectedGroupId;
  final List<Group> groups;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: GroupListPageNew.groupDropdownKey,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black, size: 28),
          hint: const Text(
            'グループ名',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1C1C),
              letterSpacing: 0.5,
            ),
          ),
          items: groups.map((group) {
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
                      Clipboard.setData(ClipboardData(text: group.invitationCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('招待コードをコピーしました')),
                      );
                    },
                    child: const Icon(Icons.content_copy, color: Colors.black, size: 20),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) onSelected(value);
          },
        ),
      ),
    );
  }
}

class _NoGroupSelectedHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      key: GroupListPageNew.noGroupSelectedHintKey,
      child: const Text('グループを選択してください'),
    );
  }
}

/// グループ選択後のコンテンツ領域。
/// 将来 EventListPageNew を挿入する場所。
class _GroupSelectedContent extends StatelessWidget {
  const _GroupSelectedContent({required this.groupName});

  final String groupName;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: GroupListPageNew.groupSelectedContentKey,
      child: Text('イベント一覧（未実装）: $groupName'),
    );
  }
}
