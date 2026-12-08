import 'package:flutter/material.dart';
import 'login_header.dart';
import '../common_effects.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';

const _kRadius = BorderRadius.all(Radius.circular(12));
const _kBorderWidth = 2.5;

Widget loginBody(
    BuildContext context, {
    required TextEditingController emailController,
    required TextEditingController passwordController,
    required VoidCallback onLoginPressed,
    required VoidCallback onCreateAccountPressed,
    bool isLoading = false,
    bool obscurePassword = true,
    VoidCallback? onToggleObscure,
}) {
    return Scaffold(
        backgroundColor: const Color(0xFFf8f6f6),

        body: SingleChildScrollView(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                    myHeader(context),

                    // タイトルセクション
                    Padding(
                        padding: const EdgeInsets.fromLTRB(32, 64, 32, 24),
                        child: Column(
                            children: [
                                Text(
                                    AppLocalizations.of(context)!.signIn,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 36,
                                        fontFamily: 'Noto Sans JP',
                                        fontWeight: FontWeight.w900,
                                        height: 1.25,
                                        letterSpacing: -1.80,
                                    ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                    width: 240,
                                    child: Text(
                                        AppLocalizations.of(context)!.loginCatchCopy,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                            color: Color(0xFF334155),
                                            fontSize: 14,
                                            fontFamily: 'Noto Sans JP',
                                            fontWeight: FontWeight.w700,
                                            height: 1.625,
                                        ),
                                    ),
                                ),
                            ],
                        ),
                    ),

                    // フォームセクション
                    Padding(
                        padding: const EdgeInsets.fromLTRB(32, 16, 32, 0),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [

                                // EMAIL ADDRESS
                                Text(
                                    AppLocalizations.of(context)!.emailAddress,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12,
                                        fontFamily: 'Noto Sans JP',
                                        fontWeight: FontWeight.w900,
                                        height: 1.33,
                                        letterSpacing: 1.20,
                                    ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                    height: 56,
                                    clipBehavior: Clip.antiAlias,
                                    decoration: hardShadowDecoration(
                                        color: Colors.white,
                                        borderWidth: _kBorderWidth,
                                        borderRadius: _kRadius,
                                    ),
                                    child: Center(
                                        child: TextField(
                                            controller: emailController,
                                            keyboardType: TextInputType.emailAddress,
                                            decoration: const InputDecoration(
                                                isDense: true,
                                                hintText: 'your@email.com',
                                                hintStyle: TextStyle(color: Color(0xFF94A3B8)),
                                                border: InputBorder.none,
                                                contentPadding: EdgeInsets.symmetric(horizontal: 16),
                                            ),
                                        ),
                                    ),
                                ),

                                const SizedBox(height: 24),

                                // PASSWORD
                                Text(
                                    AppLocalizations.of(context)!.password,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12,
                                        fontFamily: 'Noto Sans JP',
                                        fontWeight: FontWeight.w900,
                                        height: 1.33,
                                        letterSpacing: 1.20,
                                    ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                    height: 56,
                                    clipBehavior: Clip.antiAlias,
                                    decoration: hardShadowDecoration(
                                        color: Colors.white,
                                        borderWidth: _kBorderWidth,
                                        borderRadius: _kRadius,
                                    ),
                                    child: TextField(
                                        controller: passwordController,
                                        obscureText: obscurePassword,
                                        textAlignVertical: TextAlignVertical.center,
                                        decoration: InputDecoration(
                                            hintText: 'password',
                                            hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                                            border: InputBorder.none,
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                                            suffixIcon: onToggleObscure != null
                                                ? IconButton(
                                                    icon: Icon(
                                                        obscurePassword ? Icons.visibility_off : Icons.visibility,
                                                        color: const Color(0xFF0F172A),
                                                        size: 20,
                                                    ),
                                                    onPressed: onToggleObscure,
                                                )
                                                : null,
                                        ),
                                    ),
                                ),

                                // ログインボタン
                                Padding(
                                    padding: const EdgeInsets.only(top: 40, bottom: 24),
                                    child: Container(
                                        height: 64,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: hardShadowDecoration(
                                            color: kBrandOrange,
                                            borderWidth: _kBorderWidth,
                                            borderRadius: _kRadius,
                                            shadowOffset: const Offset(8, 8),
                                        ),
                                        child: ElevatedButton(
                                            onPressed: isLoading ? null : onLoginPressed,
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.transparent,
                                                shadowColor: Colors.transparent,
                                                shape: const RoundedRectangleBorder(borderRadius: _kRadius),
                                            ),
                                            child: Text(
                                                AppLocalizations.of(context)!.login,
                                                style: const TextStyle(
                                                    color: Color(0xFF0F172A),
                                                    fontFamily: 'Noto Sans JP',
                                                    fontWeight: FontWeight.w900,
                                                    fontSize: 20,
                                                    letterSpacing: 2,
                                                ),
                                            ),
                                        ),
                                    ),
                                ),

                                // 下部リンク（2列）
                                Padding(
                                    padding: const EdgeInsets.only(bottom: 40),
                                    child: Row(
                                        children: [
                                            Expanded(
                                                child: Container(
                                                    height: 48,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: hardShadowDecoration(
                                                        color: Colors.white,
                                                        borderWidth: _kBorderWidth,
                                                        borderRadius: _kRadius,
                                                    ),
                                                    child: ElevatedButton(
                                                        onPressed: () {},
                                                        style: ElevatedButton.styleFrom(
                                                            backgroundColor: Colors.transparent,
                                                            shadowColor: Colors.transparent,
                                                            minimumSize: Size.zero,
                                                            padding: EdgeInsets.zero,
                                                            shape: const RoundedRectangleBorder(borderRadius: _kRadius),
                                                        ),
                                                        child: const Text(
                                                            'FORGOT PASSWORD?',
                                                            textAlign: TextAlign.center,
                                                            style: TextStyle(
                                                                color: Color(0xFF0F172A),
                                                                fontFamily: 'Noto Sans JP',
                                                                fontWeight: FontWeight.w900,
                                                                fontSize: 10,
                                                                letterSpacing: 0.5,
                                                            ),
                                                        ),
                                                    ),
                                                ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                                child: Container(
                                                    height: 48,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: hardShadowDecoration(
                                                        color: Colors.white,
                                                        borderWidth: _kBorderWidth,
                                                        borderRadius: _kRadius,
                                                    ),
                                                    child: ElevatedButton(
                                                        onPressed: onCreateAccountPressed,
                                                        style: ElevatedButton.styleFrom(
                                                            backgroundColor: Colors.transparent,
                                                            shadowColor: Colors.transparent,
                                                            minimumSize: Size.zero,
                                                            padding: EdgeInsets.zero,
                                                            shape: const RoundedRectangleBorder(borderRadius: _kRadius),
                                                        ),
                                                        child: Text(
                                                            AppLocalizations.of(context)!.createAccount,
                                                            textAlign: TextAlign.center,
                                                            style: const TextStyle(
                                                                color: Color(0xFF0F172A),
                                                                fontFamily: 'Noto Sans JP',
                                                                fontWeight: FontWeight.w900,
                                                                fontSize: 10,
                                                                letterSpacing: 0.5,
                                                            ),
                                                        ),
                                                    ),
                                                ),
                                            ),
                                        ],
                                    ),
                                ),
                            ],
                        ),
                    ),
                ],
            ),
        ),
    );
}
