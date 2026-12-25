import 'package:material_ui/material_ui.dart';

import '../../../../common_layout.dart';
import '../../../widgets/return_button.dart';
import 'create_group_page.dart';
import 'add_group_page.dart';
import 'delete_group_page.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';

/// グループ作成、参加、脱退を選択するページ
class CreateOrAddOrDeletePage extends StatelessWidget {
  const CreateOrAddOrDeletePage({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonLayout(  // 共通レイアウトを使用
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 16),
            // 戻るボタン
            ReturnButton(onTap: () {
              Navigator.pop(context);
              debugPrint('1画面戻る');
            }),

            const Spacer(), // 真ん中に押し出す

            // グループ新規作成ボタン
            _createButton(context),

            const SizedBox(height: 50,),  // ボタン同士の隙間

            // グループ参加ボタン
            _addButton(context),

            const SizedBox(height: 50,),  // ボタン同士の隙間

            // グループ脱退ボタン
            _deleteButton(context),

            const Spacer(), // 真ん中に押し出す
          ],
        )
      ),
    );
  }

  /// 共通のボタンスタイル
  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      foregroundColor: Colors.black,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Colors.black, width: 2),
      ),
    );
  }

  // グループ作成ボタン
  Widget _createButton(BuildContext context) {
    return SizedBox(
      width: 400,
      height: 100,
      child: ElevatedButton(
        onPressed: () async {                                
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateGroupPage(),
            ),
          );

          // 削除が成功して戻ってきた場合、この選択画面も閉じて一覧画面へ戻る
          if (result == true && context.mounted) {
            Navigator.pop(context, true);
          }
          debugPrint('グループ作成画面へ移動');
        },
        style: _buttonStyle(),
        child: Text(
          AppLocalizations.of(context)!.createGroup,
          style: TextStyle(fontSize: 24),
        )
      ),
    );
  }

  // グループ参加ボタン
  Widget _addButton(BuildContext context) {
    return SizedBox(
      width: 400,
      height: 100,
      child: ElevatedButton(
        onPressed: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (context) => const AddGroupPage(),
            ),
          );

          // 削除が成功して戻ってきた場合、この選択画面も閉じて一覧画面へ戻る
          if (result == true && context.mounted) {
            Navigator.pop(context, true);
          }
          debugPrint('グループ参加画面へ移動');
        },
        style: _buttonStyle(),
        child: Text(
          AppLocalizations.of(context)!.addGroup,
          style: TextStyle(fontSize: 24),
        )
      ),
    );
  }

  // グループ脱退ボタン
  Widget _deleteButton(BuildContext context) {
    return SizedBox(
      width: 400,
      height: 100,
      child: ElevatedButton(
        onPressed: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (context) => const DeleteGroupPage(),
            ),
          );

          // 削除が成功して戻ってきた場合、この選択画面も閉じて一覧画面へ戻る
          if (result == true && context.mounted) {
            Navigator.pop(context, true);
          }
        },
        style: _buttonStyle(),
        child: Text(
          AppLocalizations.of(context)!.deleteGroup,
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}