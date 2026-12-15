import 'package:flutter/material.dart';

import '../../../../models/group.dart';

/// グループ選択ドロップダウン（新UI版）。
/// [GroupListPageWithEventNew] の左半分として使用する。
class GroupDropdownNew extends StatelessWidget {
  const GroupDropdownNew({
    super.key,
    required this.groups,
    required this.selectedGroupId,
    this.onGroupSelected,
  });

  final List<Group> groups;
  final String? selectedGroupId;
  final ValueChanged<Group>? onGroupSelected;

  // グループリストに現在の選択値が存在しない場合は未選択に戻す
  String? get _dropdownValue =>
      groups.any((g) => g.id == selectedGroupId) ? selectedGroupId : null;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black, width: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _dropdownValue,
          isExpanded: true,
          itemHeight: null,
          menuWidth: MediaQuery.of(context).size.width - 48,
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(12),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: Colors.black,
            size: 24,
          ),
          hint: const Text(
            'GROUP NAME',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1C1C),
              letterSpacing: 0.5,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          items: groups.map((group) {
            return DropdownMenuItem<String>(
              value: group.id,
              child: Text(
                group.groupName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1C1C),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value == null) return;
            final group = groups.firstWhere((g) => g.id == value);
            onGroupSelected?.call(group);
          },
        ),
      ),
    );
  }
}
