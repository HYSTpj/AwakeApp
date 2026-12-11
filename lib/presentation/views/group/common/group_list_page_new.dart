import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../common_layout_new.dart';

/// グループ一覧画面（新UI版 / common）。
///
/// Phase1（#233）のため、ダミーデータで表示する。
/// ViewModelおよびデータ接続は対象外。
///
/// 将来のイベント選択対応:
/// - [_selectedEventId] / [_selectedEventTitle] を setState で更新する
/// - [CommonLayoutNew] にはすでに eventId / eventTitle を渡す口がある
class GroupListPageNew extends StatefulWidget {
  const GroupListPageNew({super.key});

  static const Key groupDropdownKey = Key('group_list_new_dropdown');
  static const Key noGroupSelectedHintKey = Key('group_list_new_no_group_hint');
  static const Key groupSelectedContentKey = Key('group_list_new_group_content');

  static const List<DummyGroup> dummyGroups = [
    DummyGroup(id: 'group-1', name: 'チームA', invitationCode: 'DUMMY01'),
    DummyGroup(id: 'group-2', name: 'チームB', invitationCode: 'DUMMY02'),
  ];

  @override
  State<GroupListPageNew> createState() => _GroupListPageNewState();
}

class _GroupListPageNewState extends State<GroupListPageNew> {
  String? _selectedGroupId;
  String? _selectedGroupName;

  // 将来のイベント選択で使用する
  String? _selectedEventId;
  String? _selectedEventTitle;

  void _onGroupSelected(String groupId) {
    final group = GroupListPageNew.dummyGroups.firstWhere((g) => g.id == groupId);
    setState(() {
      _selectedGroupId = group.id;
      _selectedGroupName = group.name;
      // グループ切替時はイベント選択をリセットする
      _selectedEventId = null;
      _selectedEventTitle = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CommonLayoutNew(
      groupId: _selectedGroupId,
      groupName: _selectedGroupName,
      eventId: _selectedEventId,
      eventTitle: _selectedEventTitle,
      myRole: 0, // ダミー: 管理者
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Column(
      children: [
        _GroupDropdown(
          selectedGroupId: _selectedGroupId,
          groups: GroupListPageNew.dummyGroups,
          onSelected: _onGroupSelected,
        ),
        Expanded(
          child: _selectedGroupId == null
              ? _NoGroupSelectedHint()
              : _GroupSelectedContent(groupName: _selectedGroupName!),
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
  final List<DummyGroup> groups;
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
                    group.name,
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

/// ダミーグループデータ。
class DummyGroup {
  const DummyGroup({
    required this.id,
    required this.name,
    required this.invitationCode,
  });

  final String id;
  final String name;
  final String invitationCode;
}
