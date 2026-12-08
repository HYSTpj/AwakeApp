import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';

// ViewModel
import '../../viewmodels/auth_view_model.dart';

// 画面遷移先
import '../group/group_list_page.dart';
import 'signup_page.dart'; // アカウント作成画面への遷移に必要
import 'screen/login_body.dart'; // ログイン画面のUIを定義したファイル

// ログイン機能
class LoginPage extends StatefulWidget {
  final String? message;

  const LoginPage({super.key, this.message});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.message == null) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(widget.message!)));
    });
  }

  @override
  void dispose() {
    // メールアドレス用のコントローラー破棄
    emailController.dispose();
    // パスワード用のコントローラー破棄
    passwordController.dispose();
    // 親クラスの破棄処理
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // isLoading の変化で再描画されるよう state を購読する
    final isLoading = context.watch<AuthViewModel>().state.isLoading;

    // Scaffoldを消して直接loginBodyを呼び出す
    return loginBody(
      context,
      emailController: emailController,
      passwordController: passwordController,
      isLoading: isLoading,
      obscurePassword: _obscurePassword,
      onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
      onLoginPressed: () async {
        // 再描画が間に合わず連打で呼ばれた場合、誤った失敗メッセージを出さず黙って無視する
        if (context.read<AuthViewModel>().state.isLoading) return;

        final email = emailController.text.trim();
        final password = passwordController.text;

        if (email.isEmpty || password.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.loginRequiredFields,
              ),
            ),
          );
          return;
        }

        // AuthViewModel 経由でログイン実行
        final authViewModel = context.read<AuthViewModel>();
        final success = await authViewModel.signIn(
          email: email,
          password: password,
        );

        if (!context.mounted) return;

        if (success) {
          debugPrint("ログイン成功");
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const GroupListPage()),
          );
        } else {
          final errorMsg =
            authViewModel.state.errorMessage ??
            AppLocalizations.of(context)!.loginFailed;
          debugPrint("ログイン失敗: $errorMsg");
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(errorMsg)));
        }
      },
      onCreateAccountPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CreateAccountPage()),
        );
      },
    );
  }
}
