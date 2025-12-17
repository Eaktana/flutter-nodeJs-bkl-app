import 'dart:io';
import 'package:flutter/material.dart';

class EditHelperData {
  String prefix = 'นาย';
  TextEditingController name = TextEditingController();
  TextEditingController phone = TextEditingController();
  
  File? newIdCardImage;      // รูปใหม่ (ถ้ามีการเลือก)
  String? existingImageUrl;  // URL รูปเดิม (จาก Server)
  
  void dispose() {
    name.dispose();
    phone.dispose();
  }
}