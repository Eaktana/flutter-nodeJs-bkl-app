import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final dynamic body;

  ApiException(this.statusCode, this.message, {this.body});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  // Singleton
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  /// ✅ แนะนำ: ไม่มี / ท้ายสุด
  final String baseUrl = "http://10.0.2.2:3000";

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  String? _token;

  // -------------------------
  // Token
  // -------------------------
  Future<void> setToken(String token, {bool persist = true}) async {
    _token = token;
    if (persist) {
      await _storage.write(key: 'auth_token', value: token);
    } else {
      await _storage.delete(key: 'auth_token');
    }
  }

  Future<String?> getToken() async {
    if (_token != null) return _token;
    _token = await _storage.read(key: 'auth_token');
    return _token;
  }

  Future<void> clearToken() async {
    _token = null;
    await _storage.delete(key: 'auth_token');
  }

  // -------------------------
  // Uri + Headers
  // -------------------------
  Uri _uri(String endpoint, {Map<String, String>? query}) {
    final clean = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final uri = Uri.parse('$baseUrl$clean');
    return (query == null) ? uri : uri.replace(queryParameters: query);
  }

  Future<Map<String, String>> getHeaders({bool isMultipart = false}) async {
    return _headers(isMultipart: isMultipart);
  }

  Future<Map<String, String>> _headers({bool isMultipart = false}) async {
    final token = await getToken();

    // 🔴 เพิ่มบรรทัดนี้: เช็กว่ามี Token หรือไม่ และหน้าตาเป็นยังไง
    print('================================================');
    print(
      '🔎 DEBUG TOKEN: ${token == null ? "NULL (ไม่มีค่า)" : "มีค่า (${token.substring(0, 10)}...)"}',
    );
    print('================================================');

    final headers = <String, String>{'Accept': 'application/json'};

    if (!isMultipart) {
      headers['Content-Type'] = 'application/json';
    }

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // -------------------------
  // RAW (optional)
  // -------------------------
  Future<http.Response> getRaw(
    String endpoint, {
    Map<String, String>? query,
  }) async {
    final headers = await _headers();
    return http.get(_uri(endpoint, query: query), headers: headers);
  }

  // -------------------------
  // REST - JSON
  // -------------------------
  Future<dynamic> getJson(String endpoint, {Map<String, String>? query}) async {
    final res = await getRaw(endpoint, query: query);
    return _process(res);
  }

  Future<dynamic> postJson(
    String endpoint,
    Map<String, dynamic> body, {
    Map<String, String>? query,
  }) async {
    final headers = await _headers();
    final res = await http.post(
      _uri(endpoint, query: query),
      headers: headers,
      body: jsonEncode(body),
    );
    return _process(res);
  }

  Future<dynamic> putJson(
    String endpoint,
    Map<String, dynamic> body, {
    Map<String, String>? query,
  }) async {
    final headers = await _headers();
    final res = await http.put(
      _uri(endpoint, query: query),
      headers: headers,
      body: jsonEncode(body),
    );
    return _process(res);
  }

  Future<dynamic> patchJson(
    String endpoint,
    Map<String, dynamic> body, {
    Map<String, String>? query,
  }) async {
    final headers = await _headers();
    final res = await http.patch(
      _uri(endpoint, query: query),
      headers: headers,
      body: jsonEncode(body),
    );
    return _process(res);
  }

  Future<dynamic> deleteJson(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    final headers = await _headers();

    // http.delete รองรับ body ใน package:http (แต่บาง backend ไม่รับ body)
    final res = await http.delete(
      _uri(endpoint, query: query),
      headers: headers,
      body: (body == null) ? null : jsonEncode(body),
    );
    return _process(res);
  }

  // -------------------------
  // Multipart (Upload)
  // -------------------------
  /// fields = text fields
  /// files = list of files
  /// fileFieldName = ชื่อ field สำหรับไฟล์เดี่ยว/หลายไฟล์ (default: "files")
  /// filesAsArray = ถ้า backend รับเป็น "files[]" ให้เปิดเป็น true
  Future<dynamic> postMultipart(
    String endpoint, {
    Map<String, String>? fields,
    List<File> files = const [],
    String fileFieldName = 'files',
    bool filesAsArray = false,
    Map<String, String>? query,
  }) async {
    final request = http.MultipartRequest('POST', _uri(endpoint, query: query));

    final headers = await _headers(isMultipart: true);
    request.headers.addAll(headers);

    if (fields != null) {
      request.fields.addAll(fields);
    }

    if (files.isNotEmpty) {
      for (final f in files) {
        final name = filesAsArray ? '$fileFieldName[]' : fileFieldName;
        request.files.add(await http.MultipartFile.fromPath(name, f.path));
      }
    }

    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);
    return _process(res);
  }

  /// ใช้กับ PUT multipart (เช่น update profile)
  Future<dynamic> putMultipart(
    String endpoint, {
    Map<String, String>? fields,
    List<File> files = const [],
    String fileFieldName = 'files',
    bool filesAsArray = false,
    Map<String, String>? query,
  }) async {
    final request = http.MultipartRequest('PUT', _uri(endpoint, query: query));

    final headers = await _headers(isMultipart: true);
    request.headers.addAll(headers);

    if (fields != null) {
      request.fields.addAll(fields);
    }

    if (files.isNotEmpty) {
      for (final f in files) {
        final name = filesAsArray ? '$fileFieldName[]' : fileFieldName;
        request.files.add(await http.MultipartFile.fromPath(name, f.path));
      }
    }

    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);
    return _process(res);
  }

  // -------------------------
  // Response handling
  // -------------------------
  dynamic _process(http.Response response) {
    final status = response.statusCode;
    final raw = response.body;

    dynamic data;
    if (raw.isNotEmpty) {
      try {
        data = jsonDecode(raw);
      } catch (_) {
        data = raw;
      }
    }

    if (status >= 200 && status < 300) {
      if (status == 204) return null;
      return data ?? {};
    }

    // 401
    if (status == 401) {
      throw ApiException(
        status,
        'Unauthorized: กรุณาเข้าสู่ระบบใหม่',
        body: data,
      );
    }

    // พยายามอ่าน error จาก backend
    String msg = 'Error $status';
    if (data is Map) {
      msg = (data['error'] ?? data['message'] ?? msg).toString();
    }

    throw ApiException(status, msg, body: data);
  }
}
