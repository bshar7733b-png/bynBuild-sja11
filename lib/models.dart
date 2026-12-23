import 'dart:convert';

class GiftItem {
  final String id;
  final String title;
  final String category;
  final String priceText;
  final String description;
  final String imagePath;
  final bool isAsset;

  GiftItem({
    required this.id,
    required this.title,
    required this.category,
    required this.priceText,
    required this.description,
    required this.imagePath,
    required this.isAsset,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'priceText': priceText,
        'description': description,
        'imagePath': imagePath,
        'isAsset': isAsset,
      };

  factory GiftItem.fromMap(Map<String, dynamic> map) => GiftItem(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        category: map['category'] ?? 'هدايا',
        priceText: map['priceText'] ?? '',
        description: map['description'] ?? '',
        imagePath: map['imagePath'] ?? '',
        isAsset: map['isAsset'] ?? false,
      );

  static String encodeList(List<GiftItem> items) =>
      jsonEncode(items.map((e) => e.toMap()).toList());

  static List<GiftItem> decodeList(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => GiftItem.fromMap(e as Map<String, dynamic>)).toList();
  }
}

class GiftOrder {
  final String orderId;
  final String createdAt;
  final String customerName;
  final String customerPhone;
  final String recipientName;
  final String recipientPhone;
  final String address;
  final String note;
  final String giftTitle;
  final String giftPrice;
  final String? selectedGiftImage;
  final bool selectedGiftIsAsset;
  final String? customImagePath;
  final String status;

  GiftOrder({
    required this.orderId,
    required this.createdAt,
    required this.customerName,
    required this.customerPhone,
    required this.recipientName,
    required this.recipientPhone,
    required this.address,
    required this.note,
    required this.giftTitle,
    required this.giftPrice,
    this.selectedGiftImage,
    this.selectedGiftIsAsset = false,
    this.customImagePath,
    this.status = 'جديد',
  });

  GiftOrder copyWith({String? status}) => GiftOrder(
        orderId: orderId,
        createdAt: createdAt,
        customerName: customerName,
        customerPhone: customerPhone,
        recipientName: recipientName,
        recipientPhone: recipientPhone,
        address: address,
        note: note,
        giftTitle: giftTitle,
        giftPrice: giftPrice,
        selectedGiftImage: selectedGiftImage,
        selectedGiftIsAsset: selectedGiftIsAsset,
        customImagePath: customImagePath,
        status: status ?? this.status,
      );

  Map<String, dynamic> toMap() => {
        'orderId': orderId,
        'createdAt': createdAt,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'recipientName': recipientName,
        'recipientPhone': recipientPhone,
        'address': address,
        'note': note,
        'giftTitle': giftTitle,
        'giftPrice': giftPrice,
        'selectedGiftImage': selectedGiftImage,
        'selectedGiftIsAsset': selectedGiftIsAsset,
        'customImagePath': customImagePath,
        'status': status,
      };

  factory GiftOrder.fromMap(Map<String, dynamic> map) => GiftOrder(
        orderId: map['orderId'] ?? '',
        createdAt: map['createdAt'] ?? '',
        customerName: map['customerName'] ?? '',
        customerPhone: map['customerPhone'] ?? '',
        recipientName: map['recipientName'] ?? '',
        recipientPhone: map['recipientPhone'] ?? '',
        address: map['address'] ?? '',
        note: map['note'] ?? '',
        giftTitle: map['giftTitle'] ?? '',
        giftPrice: map['giftPrice'] ?? '',
        selectedGiftImage: map['selectedGiftImage'],
        selectedGiftIsAsset: map['selectedGiftIsAsset'] ?? false,
        customImagePath: map['customImagePath'],
        status: map['status'] ?? 'جديد',
      );

  static String encodeList(List<GiftOrder> orders) =>
      jsonEncode(orders.map((e) => e.toMap()).toList());

  static List<GiftOrder> decodeList(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => GiftOrder.fromMap(e as Map<String, dynamic>)).toList();
  }
}
