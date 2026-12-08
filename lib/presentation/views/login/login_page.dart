import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';

// ViewModel
import '../../viewmodels/auth_view_model.dart';

// 画面遷移先
import '../group/group_list_page.dart';
import 'create_profile_page.dart';
import 'screen/login_body.dart';
import 'screen/signup_body.dart';

// ログイン機能
class LoginPage extends StatefulWidget {
  final String? message;

  const LoginPage({super.key, this.message});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final signupPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureSignupPassword = true;
  bool _showSignup = false;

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
    emailController.dispose();
    loginPasswordController.dispose();
    signupPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final isLoading = authViewModel.state.isLoading;

    if (_showSignup) {
      return SignupBody(
        emailController: emailController,
        passwordController: signupPasswordController,
        isLoading: isLoading,
        obscurePassword: _obscureSignupPassword,
        onToggleObscure: () => setState(() => _obscureSignupPassword = !_obscureSignupPassword),
        onReturnToLoginPressed: () => setState(() => _showSignup = false),
        onRegisterPressed: () async {
          if (context.read<AuthViewModel>().state.isLoading) return;

          final email = emailController.text.trim();
          final password = signupPasswordController.text;

          if (email.isEmpty || password.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('メールアドレスとパスワードを入力してください')),
            );
            return;
          }

          final vm = context.read<AuthViewModel>();
          final success = await vm.signUp(email: email, password: password);

          if (!context.mounted) return;

          if (success) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const CreateAccountProfile()),
            );
          } else if (vm.state.isEmailConfirmationPending) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('サインアップについて'),
                content: const Text(
                  '確認メールが届いた場合はリンクからログインしてください。'
                  '届かない場合は、既存アカウントでログインしてください。',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          } else {
            final errorMsg = vm.state.errorMessage ?? 'アカウント作成に失敗しました';
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg)));
          }
        },
      );
    }

    return loginBody(
      context,
      emailController: emailController,
      passwordController: loginPasswordController,
      isLoading: isLoading,
      obscurePassword: _obscurePassword,
      onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
      onLoginPressed: () async {
        if (context.read<AuthViewModel>().state.isLoading) return;

        final email = emailController.text.trim();
        final password = loginPasswordController.text;

        if (email.isEmpty || password.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.loginRequiredFields),
            ),
          );
          return;
        }

        final vm = context.read<AuthViewModel>();
        final success = await vm.signIn(email: email, password: password);

        if (!context.mounted) return;

        if (success) {
          debugPrint("ログイン成功");
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const GroupListPage()),
          );
        } else {
          final errorMsg = vm.state.errorMessage ?? AppLocalizations.of(context)!.loginFailed;
          debugPrint("ログイン失敗: $errorMsg");
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg)));
        }
      },
      onCreateAccountPressed: () => setState(() => _showSignup = true),
    );
  }
}
