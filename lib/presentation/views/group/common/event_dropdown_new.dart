import 'package:flutter/material.dart';

import '../../../../models/event.dart';

/// イベント選択ドロップダウン（新UI版）。
/// [GroupListPageWithEventNew] の右半分として使用する。
/// グループが未選択の場合は [enabled] = false で操作不可になる。
class EventDropdownNew extends StatelessWidget {
  const EventDropdownNew({
    super.key,
    required this.events,
    required this.selectedEventId,
    this.enabled = true,
    this.onEventSelected,
  });

  final List<Event> events;
  final String? selectedEventId;
  final bool enabled;
  final ValueChanged<Event>? onEventSelected;

  // イベントリストに現在の選択値が存在しない場合は未選択に戻す
  String? get _dropdownValue =>
      events.any((e) => e.id == selectedEventId) ? selectedEventId : null;

  /// ドロップダウンに表示する選択肢リストを組み立てる。
  ///
  /// - [enabled] が false のときは空リストを返す（操作不可のため）
  /// - [Event] ごとに [DropdownMenuItem] を生成すること
  /// - イベント名が長い場合は 2 行に折り返せるよう maxLines: 2 を指定すること
  ///
  // TODO: 以下のメソッドを実装してください
  List<DropdownMenuItem<String>> _buildItems() {
    if (!enabled) return [];

    // TODO: events を DropdownMenuItem<String> のリストに変換して return する
    //       各 DropdownMenuItem の value は event.id、child は event.title を表示する Text
    //       ヒント: group_dropdown_new.dart の items の作り方を参考にしてください
    throw UnimplementedError('_buildItems() を実装してください');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: enabled ? Colors.white : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: enabled ? Colors.black : const Color(0xFFCBD5E1),
          width: 4,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _dropdownValue,
          isExpanded: true,
          itemHeight: null,
          menuWidth: MediaQuery.of(context).size.width - 48,
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(12),
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: enabled ? Colors.black : const Color(0xFFCBD5E1),
            size: 24,
          ),
          hint: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.calendar_today,
                color: enabled
                    ? const Color(0xFF1A1C1C)
                    : const Color(0xFFCBD5E1),
                size: 14,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'EVENT NAME',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: enabled
                        ? const Color(0xFF1A1C1C)
                        : const Color(0xFFCBD5E1),
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          items: _buildItems(),
          onChanged: !enabled
              ? null
              : (value) {
                  if (value == null) return;
                  final event = events.firstWhere((e) => e.id == value);
                  onEventSelected?.call(event);
                },
        ),
      ),
    );
  }
}
