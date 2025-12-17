import 'dart:io';
import 'package:flutter/material.dart';

class ImagePickerRow extends StatelessWidget {
  final String label;
  final File? imageFile;
  final VoidCallback onTap;

  const ImagePickerRow({
    super.key,
    required this.label,
    required this.imageFile,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
          InkWell(
            onTap: onTap,
            child: Container(
              width: 100,
              height: 60,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade100,
                image: imageFile != null 
                  ? DecorationImage(image: FileImage(imageFile!), fit: BoxFit.cover) 
                  : null,
              ),
              child: imageFile == null 
                ? const Icon(Icons.add_a_photo, color: Colors.grey) 
                : null,
            ),
          ),
        ],
      ),
    );
  }
}