import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../../core/services/profile_service.dart';
import '../../../core/services/thai_address_service.dart';
import '../../../core/services/api_client.dart';

import '../models/edit_helper_data.dart';

import '../widgets/edit_driver_section.dart';
import '../widgets/edit_address_section.dart';
import '../widgets/edit_document_section.dart';
import '../widgets/edit_helper_section.dart';
import '../widgets/edit_contact_section.dart';

class EditScreen extends StatefulWidget {
  final Map<String, dynamic> initialProfileData;
  const EditScreen({super.key, required this.initialProfileData});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final ProfileService _profileService = ProfileService();
  final ThaiAddressService _addressService = ThaiAddressService();
  final String baseUrl = ApiClient().baseUrl;

  // 1. Driver
  final List<String> _prefixes = ['นาย', 'นาง', 'นางสาว'];
  String? _driverPrefix;
  final _driverNameCtrl = TextEditingController();
  final _driverPhoneCtrl = TextEditingController();
  DateTime? _driverDob;

  // 2. Address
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

  // 3. Images (Hybrid)
  File? _newImgLicense;   String? _oldImgLicense;
  File? _newImgIdCard;    String? _oldImgIdCard;
  File? _newImgFace;      String? _oldImgFace;
  File? _newImgCarReg;    String? _oldImgCarReg;
  
  final List<File?> _newImgCarSides = [null, null, null, null];
  final List<String?> _oldImgCarSides = [null, null, null, null];
  
  final List<File?> _newImgSafety = [null, null, null];
  final List<String?> _oldImgSafety = [null, null, null];

  // 4. Helper
  final List<EditHelperData> _helpers = [];

  // 5. Contact
  String? _contactPrefix;
  final _contactNameCtrl = TextEditingController();
  final _contactPhoneCtrl = TextEditingController();
  final _contactRelCtrl = TextEditingController();

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _populateData();
  }

  @override
  void dispose() {
    _driverNameCtrl.dispose(); _driverPhoneCtrl.dispose();
    _addrDetailCtrl.dispose(); _addrMooCtrl.dispose(); _addrSoiCtrl.dispose();
    _contactNameCtrl.dispose(); _contactPhoneCtrl.dispose(); _contactRelCtrl.dispose();
    for (var h in _helpers) {
      h.dispose();
    }
    super.dispose();
  }

  // --- Logic ---
  Future<void> _populateData() async {
    setState(() => _loading = true);
    try {
      final p = widget.initialProfileData;
      final docs = p['documents'] ?? {};

      _driverPrefix = p['prefix'];
      _driverNameCtrl.text = p['fullName'] ?? '';
      _driverPhoneCtrl.text = p['phone'] ?? '';
      if (p['dob'] != null) { try { _driverDob = DateTime.parse(p['dob']); } catch(_) {} }

      _contactPrefix = p['contactPrefix'];
      _contactNameCtrl.text = p['contactName'] ?? '';
      _contactPhoneCtrl.text = p['contactPhone'] ?? '';
      _contactRelCtrl.text = p['contactRel'] ?? '';

      _oldImgLicense = docs['imgLicense'];
      _oldImgIdCard = docs['imgIdCard'];
      _oldImgFace = docs['imgFace'];
      _oldImgCarReg = docs['imgCarReg'];
      
      _oldImgCarSides[0] = docs['imgCarFront']; _oldImgCarSides[1] = docs['imgCarBack'];
      _oldImgCarSides[2] = docs['imgCarLeft']; _oldImgCarSides[3] = docs['imgCarRight'];
      
      _oldImgSafety[0] = docs['imgSafetyVest']; _oldImgSafety[1] = docs['imgSafetyShoes'];
      _oldImgSafety[2] = docs['imgSafetyChock'];

      if (p['helpers'] != null) {
        for (var h in p['helpers']) {
          var helper = EditHelperData();
          helper.prefix = h['prefix'] ?? 'นาย';
          helper.name.text = h['name'] ?? ''; 
          helper.phone.text = h['phone'] ?? '';
          helper.existingImageUrl = h['imgIdCard'];
          _helpers.add(helper);
        }
      }

      _addrDetailCtrl.text = p['addressDetail'] ?? '';
      _addrMooCtrl.text = p['addressMoo'] ?? '';
      _addrSoiCtrl.text = p['addressSoi'] ?? '';

      await _fetchProvinces(); 
      _selectedProvinceId = p['provinceId'];
      if (_selectedProvinceId != null) {
        await _fetchDistricts(_selectedProvinceId!);
        _selectedDistrictId = p['districtId'];
        if (_selectedDistrictId != null) {
          await _fetchSubdistricts(_selectedDistrictId!);
          _selectedSubdistrictId = p['subdistrictId'];
          if (_selectedSubdistrictId != null && _subdistricts.isNotEmpty) {
             final sub = _subdistricts.firstWhere((s) => s['id'] == _selectedSubdistrictId, orElse: () => <String, dynamic>{});
             _zipCode = sub['zipCode']?.toString() ?? '';
          }
        }
      }
    } catch (e) {
      debugPrint('Error populating: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _fetchProvinces() async {
    final res = await _addressService.getProvinces(); 
    setState(() => _provinces = res);
  }
  Future<void> _fetchDistricts(int provinceId) async {
    final res = await _addressService.getDistricts(provinceId);
    setState(() => _districts = res);
  }
  Future<void> _fetchSubdistricts(int districtId) async {
    final res = await _addressService.getSubdistricts(districtId);
    setState(() => _subdistricts = res);
  }

  Future<File?> compressImage(File file) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final extension = p.extension(file.path);
      final newName = "edit_img_${DateTime.now().millisecondsSinceEpoch}$extension";
      final outPath = p.join(tempDir.path, newName);

      var result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        outPath,
        minWidth: 1024,
        minHeight: 1024,
        quality: 80,
        format: CompressFormat.jpeg,
      );
      return result != null ? File(result.path) : null;
    } catch (e) {
      debugPrint('Compression Error: $e');
      return null;
    }
  }

  Future<void> _pickImage(Function(File) onPick) async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(children: [
          ListTile(leading: const Icon(Icons.photo_library), title: const Text('เลือกจากอัลบั้ม'), onTap: () => Navigator.pop(context, ImageSource.gallery)),
          ListTile(leading: const Icon(Icons.camera_alt), title: const Text('ถ่ายรูป'), onTap: () => Navigator.pop(context, ImageSource.camera)),
        ]),
      ),
    );

    if (source != null) {
      final img = await picker.pickImage(source: source, imageQuality: 100);
      if (img != null) {
        File? compressedFile = await compressImage(File(img.path));
        if (compressedFile != null) {
          onPick(compressedFile);
        }
      }
    }
  }

  // --- 🔥 แก้ไข 1: รับแค่ Key (String) และสั่ง setState ตรงนี้เลย ---
  void _onPickDocument(String fieldName) {
    _pickImage((file) {
      setState(() {
        if (fieldName == 'imgLicense') _newImgLicense = file;
        else if (fieldName == 'imgIdCard') _newImgIdCard = file;
        else if (fieldName == 'imgFace') _newImgFace = file;
        else if (fieldName == 'imgCarReg') _newImgCarReg = file;
        
        // แยก Index จาก String เช่น imgCarSide_0
        else if (fieldName.startsWith('imgCarSide_')) {
          final index = int.parse(fieldName.split('_')[1]);
          if (index >= 0) _newImgCarSides[index] = file;
        } 
        else if (fieldName.startsWith('imgSafety_')) {
          final index = int.parse(fieldName.split('_')[1]);
          if (index >= 0) _newImgSafety[index] = file;
        }
      });
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _driverDob ?? DateTime(1990),
      firstDate: DateTime(1950), lastDate: DateTime.now(),
      locale: const Locale('th', 'TH'),
    );
    if (picked != null) setState(() => _driverDob = picked);
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      Map<String, dynamic> existingDocs = {};
      if (_newImgLicense == null) existingDocs['imgLicense'] = _oldImgLicense;
      if (_newImgIdCard == null) existingDocs['imgIdCard'] = _oldImgIdCard;
      if (_newImgFace == null) existingDocs['imgFace'] = _oldImgFace;
      if (_newImgCarReg == null) existingDocs['imgCarReg'] = _oldImgCarReg;
      
      existingDocs['imgCarFront'] = _newImgCarSides[0] == null ? _oldImgCarSides[0] : null;
      existingDocs['imgCarBack'] = _newImgCarSides[1] == null ? _oldImgCarSides[1] : null;
      existingDocs['imgCarLeft'] = _newImgCarSides[2] == null ? _oldImgCarSides[2] : null;
      existingDocs['imgCarRight'] = _newImgCarSides[3] == null ? _oldImgCarSides[3] : null;

      existingDocs['imgSafetyVest'] = _newImgSafety[0] == null ? _oldImgSafety[0] : null;
      existingDocs['imgSafetyShoes'] = _newImgSafety[1] == null ? _oldImgSafety[1] : null;
      existingDocs['imgSafetyChock'] = _newImgSafety[2] == null ? _oldImgSafety[2] : null;

      List<Map<String, String>> helpersPayload = _helpers.map((h) {
        return {"prefix": h.prefix, "name": h.name.text, "phone": h.phone.text, "imgIdCard": h.existingImageUrl ?? ""};
      }).toList();
      List<File?> helperNewImages = _helpers.map((h) => h.newIdCardImage).toList();

      await _profileService.updateProfile(
        prefix: _driverPrefix!, fullName: _driverNameCtrl.text, phone: _driverPhoneCtrl.text, dob: _driverDob!,
        addressDetail: _addrDetailCtrl.text, addressMoo: _addrMooCtrl.text, addressSoi: _addrSoiCtrl.text, subdistrictId: _selectedSubdistrictId!,
        contactPrefix: _contactPrefix!, contactName: _contactNameCtrl.text, contactPhone: _contactPhoneCtrl.text, contactRel: _contactRelCtrl.text,
        helpers: helpersPayload, helperImages: helperNewImages,
        newImgLicense: _newImgLicense, newImgIdCard: _newImgIdCard, newImgFace: _newImgFace, newImgCarReg: _newImgCarReg,
        newImgCarSides: _newImgCarSides, newImgSafety: _newImgSafety,
        existingDocs: existingDocs,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('บันทึกข้อมูลเรียบร้อย')));
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString().replaceAll("Exception:", "")}')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _provinces.isEmpty) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text('แก้ไขข้อมูลส่วนตัว')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              EditDriverSection(
                prefixes: _prefixes, driverPrefix: _driverPrefix, nameCtrl: _driverNameCtrl,
                phoneCtrl: _driverPhoneCtrl, dob: _driverDob,
                onPrefixChanged: (v) => setState(() => _driverPrefix = v),
                onSelectDate: _selectDate,
              ),
              const SizedBox(height: 24),
              EditAddressSection(
                detailCtrl: _addrDetailCtrl, mooCtrl: _addrMooCtrl, soiCtrl: _addrSoiCtrl,
                provinces: _provinces, districts: _districts, subdistricts: _subdistricts,
                selectedProvinceId: _selectedProvinceId, selectedDistrictId: _selectedDistrictId, selectedSubdistrictId: _selectedSubdistrictId,
                zipCode: _zipCode,
                onProvinceChanged: (val) {
                  setState(() { _selectedProvinceId = val; _selectedDistrictId = null; _selectedSubdistrictId = null; _districts = []; _subdistricts = []; });
                  if (val != null) _fetchDistricts(val);
                },
                onDistrictChanged: (val) {
                  setState(() { _selectedDistrictId = val; _selectedSubdistrictId = null; _subdistricts = []; });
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
              
              // --- 🔥 แก้ไข 2: ส่งแค่ชื่อ Key ไปให้ Function ---
              EditDocumentSection(
                baseUrl: baseUrl,
                newImgLicense: _newImgLicense, oldImgLicense: _oldImgLicense,
                newImgIdCard: _newImgIdCard, oldImgIdCard: _oldImgIdCard,
                newImgFace: _newImgFace, oldImgFace: _oldImgFace,
                newImgCarReg: _newImgCarReg, oldImgCarReg: _oldImgCarReg,
                newImgCarSides: _newImgCarSides, oldImgCarSides: _oldImgCarSides,
                newImgSafety: _newImgSafety, oldImgSafety: _oldImgSafety,
                onPickImage: (fieldName) => _onPickDocument(fieldName),
              ),
              
              const SizedBox(height: 24),
              EditHelperSection(
                helpers: _helpers, 
                prefixes: _prefixes, 
                baseUrl: baseUrl,
                onAddHelper: () => setState(() => _helpers.add(EditHelperData())),
                onRemoveHelper: (i) => setState(() { _helpers[i].dispose(); _helpers.removeAt(i); }),
                onPickHelperImage: (i, file) => setState(() {
                  _helpers[i].newIdCardImage = file;
                }),
                onPrefixChanged: (i, v) => setState(() => _helpers[i].prefix = v!),
              ),
              const SizedBox(height: 24),
              EditContactSection(
                prefixes: _prefixes, contactPrefix: _contactPrefix, nameCtrl: _contactNameCtrl,
                phoneCtrl: _contactPhoneCtrl, relCtrl: _contactRelCtrl,
                onPrefixChanged: (v) => setState(() => _contactPrefix = v),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity, height: 50,
                child: FilledButton(
                  onPressed: _loading ? null : _onSave,
                  child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('บันทึกการเปลี่ยนแปลง', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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