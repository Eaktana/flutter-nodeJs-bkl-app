import 'package:flutter/material.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/register_screen.dart';

class LoginControlsRow extends StatelessWidget {
  final bool rememberMe;
  final ValueChanged<bool?> onRememberMeChanged;
  final String? errorMessage;
  final VoidCallback onLoginPressed;
  final bool isLoading;

  const LoginControlsRow ({
    super.key,
    required this.rememberMe,
    required this.onRememberMeChanged,
    required this.errorMessage,
    required this.onLoginPressed,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              height: 24,
              width: 24,
              child: Checkbox(
                  value: rememberMe, 
                  onChanged: onRememberMeChanged,
              ),
            ),
            const SizedBox(width: 8),
            const Text('จดจำฉัน'),
            const Spacer(),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ForgotPasswordScreen(),
                  ),
                );
              }, 
              child: const Text('ลืมรหัสผ่าน?'),
            ) 
          ],
        ),

        if (errorMessage != null) ...[
          const SizedBox(height: 12),
          Text(
            errorMessage!,
            style: const TextStyle(color: Colors.red),
            textAlign:  TextAlign.center,
          ),
        ],

        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: isLoading ? null : onLoginPressed, 
            child: isLoading
                ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeAlign: 2,
                    color: Colors.white,
                  ),
                )
                : const Text('เข้าสู่ระบบ'),
            ), 
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('ยังไม่มีบัญชี?'),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RegisterScreen()),
                );
              },
              child: const Text('ลงทะเบียน'),
            ),
          ],
        )
      ],
    );
  }
}