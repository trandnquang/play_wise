/// Thông tin cửa hàng phân phối game PC trả về từ CheapShark (`GET /stores`).
class StoreInfo {
  const StoreInfo({
    required this.storeId,
    required this.storeName,
    required this.isActive,
  });

  final String storeId;
  final String storeName;
  final bool isActive;

  factory StoreInfo.fromJson(Map<String, dynamic> json) {
    final rawActive = json['isActive'];
    final active = rawActive == 1 || rawActive == true || rawActive == '1';

    return StoreInfo(
      storeId: '${json['storeID'] ?? ''}'.trim(),
      storeName: '${json['storeName'] ?? 'Cửa hàng'}'.trim(),
      isActive: active,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'storeID': storeId,
      'storeName': storeName,
      'isActive': isActive ? 1 : 0,
    };
  }
}
