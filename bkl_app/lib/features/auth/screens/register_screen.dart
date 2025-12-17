import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart'; 
import 'package:path/path.dart' as p;

import '../../../core/services/thai_address_service.dart';
import '../../../core/services/auth_service.dart';

import '../models/register_helper_data.dart';

import '../widgets/register_account_section.dart'; 
import '../widgets/register_driver_info_section.dart'; 
import '../widgets/register_address_section.dart'; 
import '../widgets/register_doc_image_section.dart';
import '../widgets/register_helper_section.dart'; 
import '../widgets/register_contact_section.dart';

import '../../../utils/app_logger.dart';


class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  final ThaiAddressService _addressService = ThaiAddressService();

  // --- 1. ข้อมูลบัญชี ---
  final _idCardCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  // --- 2. ข้อมูลคนขับ ---
  final List<String> _prefixes = ['นาย', 'นาง', 'นางสาว'];
  String? _driverPrefix; 
  final _driverNameCtrl = TextEditingController();
  final _driverPhoneCtrl = TextEditingController();
  DateTime? _driverDob;

  // --- 3. ที่อยู่ ---
  final _addrDetailCtrl = TextEditingController();
  final _addrMooCtrl = TextEditingController();
  final _addrSoiCtrl = TextEditingController();
  List<dynamic> _provinces = [];
  List<dynamic> _districts = [];
  List<dynamic> _subdistricts = [];
  int? _selectedProvinceId;
  int? _selectedDistrictId;
  int? _selectedSubdistrictId;
  String _zipCode = ''; 

  // --- 4,5,6. รูปภาพ ---
  File? _imgLicense;
  File? _imgIdCard;
  File? _imgFace;
  File? _imgCarReg;
  final List<File?> _imgCarSides = List.filled(4, null); 
  final List<File?> _imgSafety = List.filled(3, null); 

  // --- 7. เด็กรถ ---
  final List<RegisterHelperData> _helpers = [];

  // --- 8. ฉุกเฉิน ---
  String? _contactPrefix; 
  final _contactNameCtrl = TextEditingController();
  final _contactPhoneCtrl = TextEditingController();
  final _contactRelCtrl = TextEditingController();

  // --- 9. อื่นๆ ---
  bool _acceptTerms = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchProvinces();
  }

  @override
  void dispose() {
    _idCardCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    _driverNameCtrl.dispose();
    _driverPhoneCtrl.dispose();
    _addrDetailCtrl.dispose();
    _addrMooCtrl.dispose();
    _addrSoiCtrl.dispose();
    _contactNameCtrl.dispose();
    _contactPhoneCtrl.dispose();
    _contactRelCtrl.dispose();
    for (var h in _helpers) {
      h.dispose();
    }
    super.dispose();
  }

  // --- API Logic ---
  Future<void> _fetchProvinces() async {
    try {
      final provinces = await _addressService.getProvinces();
      
      if (!mounted) return;
      // 💡 แก้ไข: ใช้ provinces แทน res
      setState(() => _provinces = provinces);

      // 💡 แก้ไข: ใช้ provinces.length แทน res.length
      logger.d('[Register] Provinces loadded: ${provinces.length}');
    } catch (e, s) {
      logger.e('[Regiser] Fetch provinces failed', error: e, stackTrace: s);
    }
  }

  Future<void> _fetchDistricts(int provinceId) async {
    try {

      final res = await _addressService.getDistricts(provinceId);
      if (!mounted) return;
      setState(() {
        _districts = res;
        _selectedDistrictId = null;
        _subdistricts = [];
        _selectedSubdistrictId = null;
        _zipCode = ''; 

      logger.d('[Districts] Districts loadded: ${res.length} (provinceId=$provinceId)');
      });
    } catch (e, s) {
      logger.e('[Districts] Fetch districts failed (provinceId=$provinceId)', error: e, stackTrace: s);
    }
  }

  Future<void> _fetchSubdistricts(int districtId) async {
    try {
      final res = await _addressService.getSubdistricts(districtId);
      if (!mounted) return;
      setState(() {
        _subdistricts = res;
        _selectedSubdistrictId = null;
        _zipCode = ''; 
      });
      logger.d('[Subdistricts] Subdistricts loadded: ${res.length} (districtId=$districtId)');
    } catch (e, s) {
      logger.e('[Subdistricts] Fetch Subdistricts failed (districtId=$districtId)', error: e, stackTrace: s);
    }
  }

  // --- Helper Functions ---
  Future<void> _pickImage(Future<void> Function(File) onPick) async {
    final picker = ImagePicker();
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('เลือกจากอัลบั้ม'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('ถ่ายรูป'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final img = await picker.pickImage(source: source, imageQuality: 100);
    if (img == null) return;

    await onPick(File(img.path));
  }

  Future<File?> compressImage(File file) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final extension = p.extension(file.path);
      final newName = "reg_img_${DateTime.now().millisecondsSinceEpoch}$extension";
      final outPath = p.join(tempDir.path, newName);

      var result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path, 
        outPath,
        
        minWidth: 1280, 
        minHeight: 1280,
        quality: 80,
        format: CompressFormat.jpeg,
      );

      return result != null ? File(result.path) : null;
    } catch (e, s) {
      logger.e('[Register] Compression failed', error: e, stackTrace: s);
      return null;
    }
  }

  void _onPickDocument(String fieldName) {
    _pickImage((originalFile) async {
      final file = await compressImage(originalFile);
      if (file == null) return;

      if (!mounted) return;
      setState(() {
        if (fieldName == 'imgLicense') {
          _imgLicense = file;
        } else if (fieldName == 'imgIdCard') {
          _imgIdCard = file;
        } else if (fieldName == 'imgFace') {
          _imgFace = file;
        } else if (fieldName == 'imgCarReg') {
          _imgCarReg = file;
        } else if (fieldName.startsWith('imgCarSide')) {
          final index = int.parse(fieldName.substring(10));
          if (index >= 0 && index < _imgCarSides.length) _imgCarSides[index] = file;
        } else if (fieldName.startsWith('imgSafety')) {
          final index = int.parse(fieldName.substring(9));
          if (index >= 0 && index < _imgSafety.length) _imgSafety[index] = file;
        }
      });
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1950),
      initialDate: DateTime(1990),
      lastDate: DateTime.now(),
      locale: const Locale('th', 'TH'),
    );
    if (picked != null) setState(() => _driverDob = picked);
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('เงื่อนไขการให้บริการ'),
        content: const SingleChildScrollView(
          child: Text('... (รายละเอียดเงื่อนไข) ...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('ตกลง')),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _onRegister() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_driverPrefix == null) return _showError('กรุณาเลือกคำนำหน้าคนขับ');
    if (_driverDob == null) return _showError('กรุณาระบุวันเกิด');
    if (_selectedSubdistrictId == null) return _showError('กรุณาระบุที่อยู่ให้ครบถ้วน');
    if (_contactPrefix == null) return _showError('กรุณาเลือกคำนำหน้าผู้ติดต่อฉุกเฉิน');
    
    if (_imgLicense == null || _imgIdCard == null || _imgFace == null || _imgCarReg == null) {
      return _showError('กรุณาอัปโหลดรูปภาพเอกสารให้ครบถ้วน');
    }
    if (_imgCarSides.contains(null)) return _showError('กรุณาอัปโหลดรูปตัวรถให้ครบ 4 ด้าน');
    if (_imgSafety.contains(null)) return _showError('กรุณาอัปโหลดรูปอุปกรณ์ป้องกันให้ครบ 3 อย่าง');
    if (!_acceptTerms) return _showError('กรุณายอมรับเงื่อนไขการให้บริการ');
    for (var h in _helpers) {
      if (h.idCardImage == null) return _showError('กรุณาใส่รูปบัตรประชาชนเด็กรถทุกคน');
    }

    setState(() => _loading = true);

    try {
      List<Map<String, String>> helpersPayload = _helpers.map((h) {
        return {"prefix": h.prefix, "name": h.name.text, "phone": h.phone.text};
      }).toList();
      List<File?> helperImages = _helpers.map((h) => h.idCardImage).toList();

      await _authService.register(
        username: _idCardCtrl.text,
        password: _passCtrl.text,
        prefix: _driverPrefix!,
        fullName: _driverNameCtrl.text,
        phone: _driverPhoneCtrl.text,
        dob: _driverDob!,
        addressDetail: _addrDetailCtrl.text, 
        addressMoo: _addrMooCtrl.text,
        addressSoi: _addrSoiCtrl.text,
        subdistrictId: _selectedSubdistrictId!,
        
        imgLicense: _imgLicense!,
        imgIdCard: _imgIdCard!,
        imgFace: _imgFace!,
        
        imgCarReg: _imgCarReg!,
        imgCarSides: _imgCarSides.whereType<File>().toList(),
        imgSafety: _imgSafety.whereType<File>().toList(),

        // --- จุดที่ต้องแก้ (เปลี่ยนจาก contact... เป็น emergencyContact...) ---
        emergencyContactPrefix: _contactPrefix!,       // แก้จาก contactPrefix
        emergencyContactName: _contactNameCtrl.text,   // แก้จาก contactName
        emergencyContactPhone: _contactPhoneCtrl.text, // แก้จาก contactPhone
        emergencyContactRelation: _contactRelCtrl.text,// แก้จาก contactRel
        // ---------------------------------------------------------------

        helpers: helpersPayload, 
        helperImages: helperImages,
      );
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ลงทะเบียนสำเร็จ! กรุณาเข้าสู่ระบบ')),
      );
      Navigator.pop(context);
    } catch (e, s) {
      logger.e('[Register] Register failed', error: e, stackTrace: s);
      _showError('เกิดข้อผิดพลาด: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    
    return Scaffold(
      appBar: AppBar(title: const Text('ลงทะเบียนพนักงานขับรถ')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RegisterAccountSection(
                idCardCtrl: _idCardCtrl,
                passCtrl: _passCtrl,
                confirmPassCtrl: _confirmPassCtrl,
                obscurePass: _obscurePass,
                obscureConfirm: _obscureConfirm,
                togglePass: () => setState(() => _obscurePass = !_obscurePass),
                toggleConfirm: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
              const SizedBox(height: 24),
              
              RegisterDriverInfoSection(
                prefixes: _prefixes,
                driverPrefix: _driverPrefix,
                driverNameCtrl: _driverNameCtrl,
                driverPhoneCtrl: _driverPhoneCtrl,
                driverDob: _driverDob,
                onPrefixChanged: (v) => setState(() => _driverPrefix = v),
                onSelectDate: _selectDate,
              ),
              const SizedBox(height: 24),

              RegisterAddressSection(
                addrDetailCtrl: _addrDetailCtrl,
                addrMooCtrl: _addrMooCtrl,
                addrSoiCtrl: _addrSoiCtrl,
                provinces: _provinces,
                districts: _districts,
                subdistricts: _subdistricts,
                selectedProvinceId: _selectedProvinceId,
                selectedDistrictId: _selectedDistrictId,
                selectedSubdistrictId: _selectedSubdistrictId,
                zipCode: _zipCode,
                onProvinceChanged: (val) {
                  setState(() => _selectedProvinceId = val);
                  if (val != null) _fetchDistricts(val);
                },
                onDistrictChanged: (val) {
                  setState(() => _selectedDistrictId = val);
                  if (val != null) _fetchSubdistricts(val);
                },
                onSubdistrictChanged: (val) {
                  setState(() {
                    _selectedSubdistrictId = val;
                    final sub = _subdistricts.firstWhere((s) => s['id'] == val, orElse: () => <String, dynamic>{});
                    _zipCode = sub['zipCode']?.toString() ?? '';
                  });
                },
              ),
              const SizedBox(height: 24),

              RegisterDocImageSection(
                imgLicense: _imgLicense,
                imgIdCard: _imgIdCard,
                imgFace: _imgFace,
                imgCarReg: _imgCarReg,
                imgCarSides: _imgCarSides,
                imgSafety: _imgSafety,
                onPickImage: (fieldName, onSetState) => _onPickDocument(fieldName),


              ),

              RegisterHelperSection(
                helpers: _helpers,
                prefixes: _prefixes,
                onAddHelper: () => setState(() => _helpers.add(RegisterHelperData())),
                onRemoveHelper: (index) {
                  setState(() {
                    _helpers[index].dispose();
                    _helpers.removeAt(index);
                  });
                },
                onPickHelperImage: (index, file) => setState(() => _helpers[index].idCardImage = file),
                onPrefixChanged: (index, prefix) => setState(() => _helpers[index].prefix = prefix!),
              ),
              const SizedBox(height: 24),

              RegisterContactSection(
                prefixes: _prefixes,
                contactPrefix: _contactPrefix,
                contactNameCtrl: _contactNameCtrl,
                contactPhoneCtrl: _contactPhoneCtrl,
                contactRelCtrl: _contactRelCtrl,
                onPrefixChanged: (v) => setState(() => _contactPrefix = v),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Checkbox(
                    value: _acceptTerms,
                    onChanged: (v) => setState(() => _acceptTerms = v ?? false),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: _showTermsDialog,
                      child: RichText(
                        text: TextSpan(
                          text: 'ฉันยอมรับ ',
                          style: const TextStyle(color: Colors.black),
                          children: [
                            TextSpan(
                              text: 'เงื่อนไขและข้อตกลงการใช้งาน',
                              style: TextStyle(
                                color: cs.primary,
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _loading ? null : _onRegister,
                  child: _loading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text('ลงทะเบียน', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}