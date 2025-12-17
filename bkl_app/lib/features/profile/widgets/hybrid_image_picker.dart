import 'dart:io';
import 'package:flutter/material.dart';

// Widget แถวแนวนอน (สำหรับเอกสาร)
class HybridImagePickerRow extends StatelessWidget {
  final String label;
  final File? newFile;
  final String? oldUrl;
  final String baseUrl;
  final VoidCallback onTap;

  const HybridImagePickerRow({
    super.key,
    required this.label,
    required this.newFile,
    required this.oldUrl,
    required this.baseUrl,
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
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _buildImage(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    if (newFile != null) {
      return Image.file(newFile!, fit: BoxFit.cover);
    } else if (oldUrl != null && oldUrl!.isNotEmpty) {
      return Image.network(
        baseUrl + oldUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey),
      );
    } else {
      return const Icon(Icons.add_a_photo, color: Colors.grey);
    }
  }
}

// Widget กล่องสี่เหลี่ยม (สำหรับรูปรถ/เซฟตี้)
class HybridImagePickerBox extends StatelessWidget {
  final File? newFile;
  final String? oldUrl;
  final String baseUrl;
  final VoidCallback onTap;

  const HybridImagePickerBox({
    super.key,
    required this.newFile,
    required this.oldUrl,
    required this.baseUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey.shade100,
        ),
        child: newFile != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(newFile!, fit: BoxFit.cover),
              )
            : (oldUrl != null && oldUrl!.isNotEmpty)
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      baseUrl + oldUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  )
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo, color: Colors.grey),
                      SizedBox(height: 4),
                    ],
                  ),
      ),
    );
  }
}