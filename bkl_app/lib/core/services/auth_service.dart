// services/auth_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart'; // อย่าลืมลง dependency นี้ใน pubspec.yaml
import 'api_client.dart';

class AuthService {
  final ApiClient _client = ApiClient();

  // ==========================================
  // Login
  // ==========================================
  Future<bool> login(String username, String password, {bool rememberMe = false}) async {
    try {
      final response = await _client.postJson('/auth/login', {
        'username': username,
        'password': password,
      });

      // ✅ จุดสำคัญ: เมื่อ Login สำเร็จ ต้องสั่งให้ ApiClient จำ Token
      if (response['token'] != null) {
        await _client.setToken(response['token'], persist: rememberMe);
        return true;
      }
      return false;
    } catch (e) {
      rethrow;
    }
  }

  // ==========================================
  // Logout
  // ==========================================
  Future<void> logout() async {
    await _client.clearToken();
  }

  // Check Login Status
  Future<bool> isLoggedIn() async {
    final token = await _client.getToken();
    return token != null;
  }

  // ==========================================
  // Register
  // ==========================================
  Future<void> register({
    required String username,
    required String password,
    required String prefix,
    required String fullName,
    required String phone,
    required DateTime dob,
    
    required String addressDetail,
    String? addressMoo,
    String? addressSoi,
    required int subdistrictId,

    required String emergencyContactPrefix,
    required String emergencyContactName,
    required String emergencyContactPhone,
    required String emergencyContactRelation,

    // Images
    required File imgLicense,
    required File imgIdCard,
    required File imgFace,
    
    required File imgCarReg,
    required List<File> imgCarSides, // [Front, Back, Left, Right]
    
    required List<File> imgSafety,   // [Vest, Shoes, Chock]
    
    List<Map<String, String>>? helpers,
    List<File?>? helperImages,
  }) async {
    
    // หมายเหตุ: เช็ค baseUrl ใน api_client.dart ให้ถูกต้อง (Android: 10.0.2.2, iOS: localhost)
    final uri = Uri.parse('${_client.baseUrl}/auth/register'); 
    
    final request = http.MultipartRequest('POST', uri);

    // --- 1. ข้อมูล Text Fields ---
    request.fields.addAll({
      'username': username,
      'password': password,
      'prefix': prefix,
      'name': fullName, // เช็คว่า Backend ใช้ 'name' หรือ 'fullName'
      'phone': phone,
      'dateOfBirth': dob.toIso8601String(),
      
      'addressDetail': addressDetail,
      if (addressMoo != null) 'addressBuilding': 'หมู่ $addressMoo', 
      if (addressSoi != null) 'addressStreet': addressSoi,
      
      'subdistrictId': subdistrictId.toString(),
      
      'emergencyContactPrefix': emergencyContactPrefix,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'emergencyContactRelation': emergencyContactRelation,
      
      'acceptTerms': 'true',
      'helpers': helpers != null ? jsonEncode(helpers) : "[]",
    });

    // --- 2. ข้อมูลรูปภาพ ---
    
    // Helper function สำหรับเพิ่มรูป
    Future<void> addImg(String key, File f) async {
      request.files.add(await http.MultipartFile.fromPath(
        key, 
        f.path, 
        contentType: MediaType('image', 'jpeg')
      ));
    }

    // 2.1 เอกสารคนขับ
    await addImg('driverLicenseImage', imgLicense); 
    await addImg('driverIdCardImage', imgIdCard);   // ✅ แก้จาก driverCardImage เป็น driverIdCardImage (เช็ค Backend อีกที)
    await addImg('driverFaceImage', imgFace);       

    // 2.2 เอกสารรถ
    await addImg('vehicleRegistrationImage', imgCarReg); 

    if (imgCarSides.length >= 4) {
      await addImg('vehicleFrontImage', imgCarSides[0]); 
      await addImg('vehicleBackImage', imgCarSides[1]);  
      await addImg('vehicleLeftImage', imgCarSides[2]);  
      await addImg('vehicleRightImage', imgCarSides[3]); 
    }

    // 2.3 อุปกรณ์ความปลอดภัย
    if (imgSafety.length >= 3) {
      await addImg('safetyVestImage', imgSafety[0]);     
      await addImg('safetyShoesImage', imgSafety[1]);    
      await addImg('wheelChockImage', imgSafety[2]);     
    }

    // 2.4 ผู้ช่วย (Helpers)
    if (helperImages != null) {
      for (int i = 0; i < helperImages.length; i++) {
        if (helperImages[i] != null) {
          // ตรวจสอบชื่อ key นี้กับ Backend loop (เช่น helperImg_$i หรือ helperIdCardImage_$i)
          await addImg('helperIdCardImage_$i', helperImages[i]!); 
        }
      }
    }

    // --- 3. ส่ง Request ---
    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // ✅ Login อัตโนมัติหลังสมัครเสร็จ
        if (data['token'] != null) {
          await _client.setToken(data['token']);
        }
      } else {
        // Handle Error
        dynamic data;
        try {
           data = jsonDecode(response.body);
        } catch (_) {
           data = {'message': response.body};
        }
        throw Exception(data['message'] ?? 'Registration failed (${response.statusCode})');
      }
    } catch (e) {
      rethrow;
    }
  }
}