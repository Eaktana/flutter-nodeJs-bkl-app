import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import 'api_client.dart';

class ProfileService {
  final ApiClient _apiClient = ApiClient();

  // Logger instance
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      printTime: false,
    ),
  );

  // ===============================
  // ดึงข้อมูลโปรไฟล์
  // ===============================
  Future<Map<String, dynamic>> getProfile() async {
    try {
      _logger.i('Fetching profile...');
      final res = await _apiClient.getJson('/driver/profile');
      _logger.i('Profile fetched successfully');
      return res;
    } catch (e, s) {
      _logger.e('Get profile failed', error: e, stackTrace: s);
      rethrow;
    }
  }

  // ===============================
  // อัปเดตโปรไฟล์
  // ===============================
  Future<void> updateProfile({
    required String prefix,
    required String fullName,
    required String phone,
    required DateTime dob,
    required String addressDetail,
    required String addressMoo,
    required String addressSoi,
    required int subdistrictId,
    required String contactPrefix,
    required String contactName,
    required String contactPhone,
    required String contactRel,

    // รูปเอกสารหลัก
    File? newImgLicense,
    File? newImgIdCard,
    File? newImgFace,
    File? newImgCarReg,

    // รูปรถ 4 ด้าน
    required List<File?> newImgCarSides,

    // รูป Safety
    required List<File?> newImgSafety,

    // เด็กรถ
    required List<Map<String, String>> helpers,
    required List<File?> helperImages,

    // รูปเดิม
    required Map<String, dynamic> existingDocs,
  }) async {
    final uri = Uri.parse('${_apiClient.baseUrl}/driver/profile');
    final request = http.MultipartRequest('PUT', uri);

    try {
      _logger.i('Updating profile...');

      // Headers
      final headers = await _apiClient.getHeaders(isMultipart: true);
      request.headers.addAll(headers);

      // ==========================================
      // 1. Text Fields (Mapping ให้ตรงกับ Prisma Schema)
      // ==========================================
      request.fields.addAll({
        'prefix': prefix,
        'name': fullName, // Backend ใช้ 'name'
        'phone': phone,
        'dateOfBirth': dob.toIso8601String(), // Backend ใช้ 'dateOfBirth'
        'addressDetail': addressDetail,
        'addressBuilding': addressMoo, // Backend ใช้ 'addressBuilding'
        'addressStreet': addressSoi,   // Backend ใช้ 'addressStreet'
        'subdistrictId': subdistrictId.toString(),
        'emergencyContactPrefix': contactPrefix, // Backend ใช้ 'emergencyContact...'
        'emergencyContactName': contactName,
        'emergencyContactPhone': contactPhone,
        'emergencyContactRelation': contactRel,
        'helpers': jsonEncode(helpers),
        'existingDocsJson': jsonEncode(existingDocs),
      });

      // ==========================================
      // 2. Image Files (Mapping ให้ตรงกับ Multer)
      // ==========================================
      
      // === รูปหลัก ===
      await _addFile(request, 'driverLicenseImage', newImgLicense); // แก้ชื่อ Key
      await _addFile(request, 'driverIdCardImage', newImgIdCard);   // แก้ชื่อ Key
      await _addFile(request, 'driverFaceImage', newImgFace);       // แก้ชื่อ Key
      await _addFile(request, 'vehicleRegistrationImage', newImgCarReg); // แก้ชื่อ Key

      // === รูปรถ 4 ด้าน ===
      // ชื่อ Key ต้องเรียงตามลำดับที่ Backend คาดหวัง หรือตาม UI
      final sideKeys = [
        'vehicleFrontImage', 
        'vehicleBackImage', 
        'vehicleLeftImage', 
        'vehicleRightImage'
      ];
      for (int i = 0; i < sideKeys.length && i < newImgCarSides.length; i++) {
        await _addFile(request, sideKeys[i], newImgCarSides[i]);
      }

      // === รูป Safety ===
      final safetyKeys = [
        'safetyVestImage', 
        'safetyShoesImage', 
        'wheelChockImage'
      ];
      for (int i = 0; i < safetyKeys.length && i < newImgSafety.length; i++) {
        await _addFile(request, safetyKeys[i], newImgSafety[i]);
      }

      // === รูปเด็กรถ ===
      // (ถ้า Backend รับแบบ Array ชื่อ 'helperImages' ให้แก้ตรงนี้เป็น 'helperImages' แทน 'helperImg_$i')
      // แต่ถ้ารับเป็น loop field แยก ก็ใช้แบบเดิมได้ครับ
      for (int i = 0; i < helperImages.length; i++) {
        await _addFile(request, 'helperImg_$i', helperImages[i]);
      }

      // Send
      final response = await request.send();
      final body = await response.stream.bytesToString();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _logger.i('Profile updated successfully');
      } else {
        _logger.w(
          'Profile update failed [${response.statusCode}]',
          error: body,
        );
        throw Exception(body);
      }
    } catch (e, s) {
      _logger.e('Update profile error', error: e, stackTrace: s);
      rethrow;
    }
  }

  // ===============================
  // Helper: add multipart file
  // ===============================
  Future<void> _addFile(
    http.MultipartRequest request,
    String field,
    File? file,
  ) async {
    if (file != null) {
      request.files.add(await http.MultipartFile.fromPath(field, file.path));
      _logger.d('Attached file: $field');
    }
  }
}