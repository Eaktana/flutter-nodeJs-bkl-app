import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../shared/widgets/base_section_header.dart';

class RegisterAccountSection extends StatelessWidget {
  final TextEditingController idCardCtrl;
  final TextEditingController passCtrl;
  final TextEditingController confirmPassCtrl;
  final bool obscurePass;
  final bool obscureConfirm;
  final VoidCallback togglePass;
  final VoidCallback toggleConfirm;

  const RegisterAccountSection({
    super.key,
    required this.idCardCtrl,
    required this.passCtrl,
    required this.confirmPassCtrl,
    required this.obscurePass,
    required this.obscureConfirm,
    required this.togglePass,
    required this.toggleConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BaseSectionHeader('1. ข้อมูลบัญชี'),
        TextFormField(
          controller: idCardCtrl,
          keyboardType: TextInputType.number,
          maxLength: 13,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'เลขบัตรประชาชน (Username)*',
            prefixIcon: Icon(Icons.badge),
            counterText: "",
          ),
          validator: (v) => (v == null || v.length != 13) ? 'กรุณากรอก 13 หลัก' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: passCtrl,
          obscureText: obscurePass,
          decoration: InputDecoration(
            labelText: 'รหัสผ่าน*',
            prefixIcon: const Icon(Icons.lock),
            suffixIcon: IconButton(
              icon: Icon(obscurePass ? Icons.visibility_off : Icons.visibility),
              onPressed: togglePass,
            ),
          ),
          validator: (v) {
            if(v == null || v.length < 6) {
              return 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร';
            }
            if(!v.contains(RegExp(r'[0-9]'))) {
              return 'ต้องมีตัวเลข (0-9) อย่างน้อย 1 ตัว';
            }
            if(!v.contains(RegExp(r'[a-z]'))) {
              return 'ต้องมีตัวเลข (a-z) อย่างน้อย 1 ตัว';
            }
            if(!v.contains(RegExp(r'[0-9]'))) {
              return 'ต้องมีตัวเลข (A-Z) อย่างน้อย 1 ตัว';
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: confirmPassCtrl,
          obscureText: obscureConfirm,
          decoration: InputDecoration(
            labelText: 'ยืนยันรหัสผ่าน*',
            prefixIcon: const Icon(Icons.lock_reset),
            suffixIcon: IconButton(
              icon: Icon(obscureConfirm ? Icons.visibility_off : Icons.visibility),
              onPressed: toggleConfirm,
            ),
          ),
          validator: (v) => v != passCtrl.text ? 'รหัสผ่านไม่ตรงกัน' : null,
        ),
      ],
    );
  }
}