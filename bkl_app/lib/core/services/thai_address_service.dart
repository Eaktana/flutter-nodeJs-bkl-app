import 'api_client.dart';

class ThaiAddressService {
  final ApiClient _apiClient = ApiClient();

  // ดึงข้อมูลจังหวัด
  Future<List<dynamic>> getProvinces() async {
    // ใช้ path 'thai/provinces' (เอา / นำหน้าออกเพื่อให้เหมือนกันทุกอัน)
    final dynamic data = await _apiClient.getJson('thai/provinces');
    
    if (data is List) return data;
    
    throw Exception('Invalid response format for provinces.');
  }

  // ดึงข้อมูลอำเภอ
  Future<List<dynamic>> getDistricts(int provinceId) async {
    final dynamic data = await _apiClient.getJson('thai/districts?provinceId=$provinceId');
    
    if (data is List) return data;
    throw Exception('Invalid response format for districts.');
  }

  // ดึงข้อมูลตำบล
  Future<List<dynamic>> getSubdistricts(int districtId) async {
    final dynamic data = await _apiClient.getJson('thai/subdistricts?districtId=$districtId');

    if (data is List) return data;
    throw Exception('Invalid response format for subdistricts.');
  }

  // ดึงรหัสไปรษณีย์
  Future<String?> getZipcode(int subDistrictId) async {
    // ✅ แก้คำผิด: subDistricId -> subDistrictId (ต้องมี t) ให้ตรงกับ Backend
    final dynamic data = await _apiClient.getJson('thai/zipcode?subDistrictId=$subDistrictId');

    if (data is Map && data.containsKey('zipCode')) {
      return data['zipCode']?.toString(); 
    }
    throw Exception('Invalid response format for zipcode.');
  }
}