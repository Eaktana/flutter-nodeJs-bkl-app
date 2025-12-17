import 'dart:io';
import 'package:flutter/material.dart';

class RegisterHelperData {
  String prefix = 'นาย';
  TextEditingController name = TextEditingController();
  TextEditingController phone = TextEditingController();
  File? idCardImage;

  void dispose() {
    name.dispose();
    phone.dispose();
  }
}