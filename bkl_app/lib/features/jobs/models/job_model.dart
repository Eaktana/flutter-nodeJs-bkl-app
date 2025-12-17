class JobModel {
  final String id;
  final String snNo;
  final String truckType;
  final DateTime shipDate;
  final String customerName;
  final String province;
  final int doCount;
  final double totalCbm;

  JobModel({
    required this.id,
    required this.snNo,
    required this.truckType,
    required this.shipDate,
    required this.customerName,
    required this.province,
    required this.doCount,
    required this.totalCbm,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json['id']?.toString() ?? '0',
      snNo: json['snNumber'] ?? '', // ✅ ตรงกับ backend
      truckType: json['truckType'] ?? 'Unknown',
      shipDate: json['shipOutDate'] != null 
          ? DateTime.tryParse(json['shipOutDate'].toString()) ?? DateTime.now() 
          : DateTime.now(),
      customerName: json['customerName'] ?? 'ไม่ระบุ', // ✅ ตรงกับ backend
      province: json['province'] ?? '',
      doCount: int.tryParse(json['doCount'].toString()) ?? 0,
      totalCbm: double.tryParse(json['totalCbm'].toString()) ?? 0.0,
    );
  }
}