import 'package:flutter/material.dart';

class LoginFormFields extends StatelessWidget {
  final TextEditingController userCtrl;
  final TextEditingController passCtrl;
  final bool obscurePassword;
  final VoidCallback onTogglePasswordVisibility;

  const LoginFormFields ({
    super.key,
    required this.userCtrl,
    required this.passCtrl,
    required this.obscurePassword,
    required this.onTogglePasswordVisibility,
  });

  @override
  Widget build(BuildContext xontext) {
    return Column(
      children: [
        TextFormField(
          controller: userCtrl,
          decoration: const InputDecoration(
            labelText: 'เลขบัตรประชาชน / ชื่อผู้ใช้',
            prefixIcon: Icon(Icons.person_outline), 
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'กรุณากรอกชื่อผู้ใช้';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        TextFormField(
          controller: passCtrl,
          obscureText: obscurePassword,
          decoration: InputDecoration(
            labelText: 'รหัสผ่าน',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                obscurePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: onTogglePasswordVisibility,
            ), 
          ),
          validator: (v) {
            if (v == null || v.isEmpty) {
              return 'กรุณากรอกรหัสผ่าน';
            }
            if (v.length < 6) {
              return 'รหัสผ่านอย่างน้อย 6 ตัว';
            }
            return null;
          },
        ),
      ],
    );
  }
}