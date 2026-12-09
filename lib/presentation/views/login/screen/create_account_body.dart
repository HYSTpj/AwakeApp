import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';
import '../common_effects.dart';
import 'loading_button_label.dart';
import 'login_header.dart';

Widget createAccountBody(
  BuildContext context,
  {required VoidCallback onUploadImagePressed,
   required VoidCallback onCreateAccountPressed,
   required VoidCallback onReturnToLoginPressed,
   required TextEditingController userNameController,
   required dynamic pickedImage,
   required bool isLoading,}
  ) {
  return Scaffold(
    backgroundColor: const Color(0xFFf8f6f6),
    body: SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, 
          children: [
            myHeader(context),  // ロゴとタイトルのヘッダー

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Text(
                    AppLocalizations.of(context)!.createProfile,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 32, 
                      fontFamily: 'Noto Sans JP',
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context)!.createProfileDescription,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'USER NAME',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 8),

                  // ユーザーネーム入力欄
                  Container(
                    width: double.infinity,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFF6B7280)),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: const [
                        BoxShadow(color: Colors.black, offset: Offset(4, 4)),
                      ],
                    ),
                    child: TextField(
                      controller: userNameController,
                      enabled: !isLoading,
                      maxLength: 30,
                      decoration: const InputDecoration(
                        hintText: 'Enter your username',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                        counterText: '',
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'PROFILE PICTURE',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // プロフィール画像（丸）
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black, width: 2),
                      boxShadow: const [
                        BoxShadow(color: Colors.black, offset: Offset(4, 4)),
                      ],
                      image: pickedImage != null
                          ? DecorationImage(
                              image: kIsWeb
                                  ? MemoryImage(pickedImage as Uint8List)
                                  : FileImage(pickedImage as File)
                                        as ImageProvider,
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: pickedImage == null 
                        ? const Icon(Icons.person, size: 64, color: Colors.grey) 
                        : null,
                  ),

                  const SizedBox(height: 32),

                  // UPLOAD IMAGEボタン
                  Container(
                    width: double.infinity,
                    height: 48,
                    padding: EdgeInsets.zero,
                    decoration: hardShadowDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ElevatedButton(
                      onPressed: isLoading ? null : onUploadImagePressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'UPLOAD IMAGE',
                        style: TextStyle(
                          color: Colors.black,
                          fontFamily: 'Noto Sans JP',
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),

                  // CREATE ACCOUNTボタン
                  Container(
                    width: double.infinity,
                    height: 52,
                    decoration: hardShadowDecoration(
                      showBorder: false,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ElevatedButton(
                      onPressed: isLoading ? null : onCreateAccountPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kBrandOrange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: const BorderSide(color: Colors.black, width: 1),
                        ),
                        elevation: 0,
                      ),
                      child: LoadingButtonLabel(
                        isLoading: isLoading,
                        label: AppLocalizations.of(context)!.createAccount,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // RETURN TO LOGINボタン
                  Container(
                    width: double.infinity,
                    height: 48,
                    decoration: hardShadowDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : onReturnToLoginPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.returnToLogin,
                        style: TextStyle(
                          color: Colors.black,
                          fontFamily: 'Noto Sans JP',
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
