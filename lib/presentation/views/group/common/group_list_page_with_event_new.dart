import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common_layout_new.dart';
import '../../../../models/event.dart';
import '../../../../models/group.dart';
import '../../../viewmodels/admin_event_view_model.dart';
import '../../../viewmodels/group_view_model.dart';
import 'event_dropdown_new.dart';
import 'group_dropdown_new.dart';

/// グループ＋イベント選択画面（新UI版 / common）。
///
/// [GroupListPageNew]（グループのみ）の拡張版。
/// グループを選択するとイベント一覧を取得し、イベントも選択できるようになる。
/// 選択した groupId / eventId は [CommonLayoutNew] に渡され、
/// フッターのガード判定やヘッダー表示に利用される。
class GroupListPageWithEventNew extends StatefulWidget {
  const GroupListPageWithEventNew({super.key});

  static const Key groupDropdownKey = Key('group_list_with_event_new_group_dropdown');
  static const Key eventDropdownKey = Key('group_list_with_event_new_event_dropdown');
  static const Key noGroupSelectedHintKey = Key('group_list_with_event_new_no_group_hint');
  static const Key groupSelectedContentKey = Key('group_list_with_event_new_group_content');

  @override
  State<GroupListPageWithEventNew> createState() =>
      _GroupListPageWithEventNewState();
}

class _GroupListPageWithEventNewState
    extends State<GroupListPageWithEventNew> {
  late final GroupViewModel _groupViewModel;
  late final AdminEventViewModel _eventViewModel;

  Group? _selectedGroup;
  Event? _selectedEvent;

  bool _isShowingError = false;

  @override
  void initState() {
    super.initState();
    _groupViewModel = context.read<GroupViewModel>();
    _eventViewModel = context.read<AdminEventViewModel>();
    _groupViewModel.addListener(_onViewModelUpdated);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _groupViewModel.loadGroups(),
    );
  }

  @override
  void dispose() {
    _groupViewModel.removeListener(_onViewModelUpdated);
    super.dispose();
  }

  void _onViewModelUpdated() {
    if (!mounted) return;

    final errorMessage = _groupViewModel.state.errorMessage;
    if (errorMessage != null && !_isShowingError) {
      _isShowingError = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage)))
            .closed
            .then((_) => _isShowingError = false);
        _groupViewModel.clearError();
      });
    }

    setState(() {});
  }

  /// グループが選択されたときの処理。
  ///
  /// 以下を順番に行うこと:
  /// 1. [_selectedGroup] を [group] に更新する
  /// 2. [_selectedEvent] を null にリセットする（グループが変わればイベントも無効）
  /// 3. [_eventViewModel].loadEvents([group].id) でイベント一覧を取得する
  ///
  // TODO: 以下のメソッドを実装してください
  void _onGroupSelected(Group group) {
    // TODO: setState を使って _selectedGroup と _selectedEvent を更新する
    // TODO: _eventViewModel.loadEvents(group.id) を呼ぶ
    throw UnimplementedError('_onGroupSelected() を実装してください');
  }

  /// イベントが選択されたときの処理。
  ///
  /// [_selectedEvent] を [event] に更新するだけでよい。
  ///
  // TODO: 以下のメソッドを実装してください
  void _onEventSelected(Event event) {
    // TODO: setState を使って _selectedEvent を更新する
    throw UnimplementedError('_onEventSelected() を実装してください');
  }

  @override
  Widget build(BuildContext context) {
    return CommonLayoutNew(
      groupId: _selectedGroup?.id,
      groupName: _selectedGroup?.groupName,
      eventId: _selectedEvent?.id,
      eventTitle: _selectedEvent?.title,
      myRole: _selectedGroup?.role,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_groupViewModel.state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        _buildDropdownRow(),
        Expanded(child: _buildContent()),
      ],
    );
  }

  /// グループ選択ドロップダウンとイベント選択ドロップダウンを横並びに配置する。
  Widget _buildDropdownRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: GroupDropdownNew(
              key: GroupListPageWithEventNew.groupDropdownKey,
              groups: _groupViewModel.state.groups,
              selectedGroupId: _selectedGroup?.id,
              onGroupSelected: _onGroupSelected,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: EventDropdownNew(
              key: GroupListPageWithEventNew.eventDropdownKey,
              events: _eventViewModel.state.events,
              selectedEventId: _selectedEvent?.id,
              enabled: _selectedGroup != null,
              onEventSelected: _onEventSelected,
            ),
          ),
        ],
      ),
    );
  }

  /// グループ・イベント選択後に表示するコンテンツ領域。
  ///
  /// - グループ未選択 → [noGroupSelectedHintKey] のヒントテキストを表示
  /// - グループ選択済み → [groupSelectedContentKey] のコンテンツを表示
  ///   （将来 EventListPageNew を挿入する場所）
  ///
  // TODO: 以下のメソッドを実装してください
  Widget _buildContent() {
    // TODO: _selectedGroup が null かどうかで表示を切り替える
    //       null の場合: Center + Key(noGroupSelectedHintKey) + 「グループを選択してください」
    //       非null の場合: Center + Key(groupSelectedContentKey) + 「イベント一覧（未実装）」
    //       ヒント: group_list_page_new.dart の _NoGroupSelectedHint / _GroupSelectedContent を参考に
    throw UnimplementedError('_buildContent() を実装してください');
  }
}
