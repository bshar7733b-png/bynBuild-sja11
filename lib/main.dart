import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'whatsapp_native.dart';

const String kStoreWhatsApp = '967773542908';
const String kAdminPin = '773331';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BasharGiftsApp());
}

class BasharGiftsApp extends StatelessWidget {
  const BasharGiftsApp({super.key});

  @override
  Widget build(BuildContext context) {
    const creamBg = Color(0xFFFAF6F0);
    const cardBg = Color(0xFFFFFFFF);
    const goldAccent = Color(0xFFB88A44);
    const darkInk = Color(0xFF2B231D);

    return MaterialApp(
      title: 'بشار للهدايا الفاخرة',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: creamBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: goldAccent,
          primary: goldAccent,
          surface: cardBg,
          onSurface: darkInk,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: creamBg,
          foregroundColor: darkInk,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const GiftHomeScreen(),
    );
  }
}

class GiftHomeScreen extends StatefulWidget {
  const GiftHomeScreen({super.key});

  @override
  State<GiftHomeScreen> createState() => _GiftHomeScreenState();
}

class _GiftHomeScreenState extends State<GiftHomeScreen> {
  final ImagePicker _picker = ImagePicker();
  List<GiftItem> _gifts = [];
  List<GiftOrder> _orders = [];
  String _selectedCategory = 'الكل';
  bool _loading = true;
  int _navIndex = 0;

  static const List<String> _bundledImages = [
      'assets/gifts/gift_01.jpg',
      'assets/gifts/gift_02.jpg',
      'assets/gifts/gift_03.jpg',
      'assets/gifts/gift_04.jpg',
      'assets/gifts/gift_05.jpg',
      'assets/gifts/gift_06.jpg',
      'assets/gifts/gift_07.jpg',
      'assets/gifts/gift_08.jpg',
      'assets/gifts/gift_09.jpg',
      'assets/gifts/gift_10.jpg',
      'assets/gifts/gift_11.jpg',
      'assets/gifts/gift_12.jpg',
      'assets/gifts/gift_13.jpg',
      'assets/gifts/gift_14.jpg',
      'assets/gifts/gift_15.jpg',
      'assets/gifts/gift_16.jpg',
      'assets/gifts/gift_17.jpg',
      'assets/gifts/gift_18.jpg',
      'assets/gifts/gift_19.jpg',
      'assets/gifts/gift_20.jpg',
      'assets/gifts/gift_21.jpg'
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final giftsRaw = prefs.getString('gifts_v1');
    final ordersRaw = prefs.getString('orders_v1');

    List<GiftItem> loadedGifts = [];
    if (giftsRaw != null && giftsRaw.isNotEmpty) {
      try {
        loadedGifts = GiftItem.decodeList(giftsRaw);
      } catch (_) {}
    }

    if (loadedGifts.isEmpty) {
      final categories = ['بوكسات', 'ورود', 'عطور', 'شوكولاتة', 'هدايا خاصة'];
      loadedGifts = List.generate(_bundledImages.length, (i) {
        final cat = categories[i % categories.length];
        return GiftItem(
          id: 'bundled_\$i',
          title: 'هدية فاخرة #\${i + 1}',
          category: cat,
          priceText: 'حسب الطلب',
          description: 'تنسيق هدايا فاخر جاهز للتخصيص والإهداء.',
          imagePath: _bundledImages[i],
          isAsset: true,
        );
      });
      await prefs.setString('gifts_v1', GiftItem.encodeList(loadedGifts));
    }

    List<GiftOrder> loadedOrders = [];
    if (ordersRaw != null && ordersRaw.isNotEmpty) {
      try {
        loadedOrders = GiftOrder.decodeList(ordersRaw);
      } catch (_) {}
    }

    if (mounted) {
      setState(() {
        _gifts = loadedGifts;
        _orders = loadedOrders;
        _loading = false;
      });
    }
  }

  Future<void> _saveGifts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gifts_v1', GiftItem.encodeList(_gifts));
  }

  Future<void> _saveOrders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('orders_v1', GiftOrder.encodeList(_orders));
  }

  Future<String> _copyToAppDir(File source, String prefix) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('\${dir.path}/media');
    if (!folder.existsSync()) folder.createSync(recursive: true);
    final ext = source.path.split('.').last;
    final target = File('\${folder.path}/\$prefix\_\${DateTime.now().millisecondsSinceEpoch}.\$ext');
    await source.copy(target.path);
    return target.path;
  }

  Future<String> _assetToTempFile(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    final dir = await getTemporaryDirectory();
    final fileName = assetPath.split('/').last;
    final out = File('\${dir.path}/\$fileName');
    await out.writeAsBytes(data.buffer.asUint8List(), flush: true);
    return out.path;
  }

  String _generateOrderId() {
    final now = DateTime.now();
    final rand = Random().nextInt(900) + 100;
    return 'GFT-\${now.year}\${now.month.toString().padLeft(2, '0')}\${now.day.toString().padLeft(2, '0')}-\$rand';
  }

  String _buildOrderMessage(GiftOrder order) {
    final buf = StringBuffer();
    buf.writeln('🎁 *طلب هدية جديد*');
    buf.writeln('رقم الطلب: *\${order.orderId}*');
    buf.writeln('التاريخ: \${order.createdAt}');
    buf.writeln('الهدية: \${order.giftTitle} (\${order.giftPrice})');
    buf.writeln('━━━━━━━━━━━━━━');
    buf.writeln('👤 العميل: \${order.customerName}');
    buf.writeln('📞 جوال العميل: \${order.customerPhone}');
    buf.writeln('🎀 المستلم: \${order.recipientName}');
    buf.writeln('📞 جوال المستلم: \${order.recipientPhone}');
    buf.writeln('📍 العنوان: \${order.address}');
    if (order.note.trim().isNotEmpty) {
      buf.writeln('✉️ ملاحظات / عبارة الإهداء: \${order.note.trim()}');
    }
    return buf.toString().trim();
  }

  Future<void> _submitOrderFlow({GiftItem? preselectedGift, bool customOnly = false}) async {
    final customerNameCtrl = TextEditingController();
    final customerPhoneCtrl = TextEditingController();
    final recipientNameCtrl = TextEditingController();
    final recipientPhoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String? customImagePath;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFAF6F0),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.card_giftcard, color: Color(0xFFB88A44)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            customOnly
                                ? 'طلب هدية بصورة من عندك'
                                : 'طلب: \${preselectedGift?.title ?? "هدية"}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _field(customerNameCtrl, 'اسم العميل *', Icons.person),
                    _field(customerPhoneCtrl, 'رقم جوال العميل *', Icons.phone, keyboard: TextInputType.phone),
                    _field(recipientNameCtrl, 'اسم المستلم *', Icons.redeem),
                    _field(recipientPhoneCtrl, 'رقم جوال المستلم *', Icons.phone_android, keyboard: TextInputType.phone),
                    _field(addressCtrl, 'العنوان بالتفصيل *', Icons.location_on),
                    _field(noteCtrl, 'عبارة الإهداء أو ملاحظات (اختياري)', Icons.edit_note, maxLines: 2),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
                        if (picked != null) {
                          final saved = await _copyToAppDir(File(picked.path), 'order_custom');
                          setModalState(() => customImagePath = saved);
                        }
                      },
                      icon: const Icon(Icons.add_photo_alternate),
                      label: Text(
                        customImagePath == null
                            ? (customOnly ? 'إرفاق صورة الهدية من هاتفك *' : 'إرفاق صورة إضافية من هاتفك (اختياري)')
                            : 'تم إرفاق الصورة بنجاح (تغيير)',
                      ),
                    ),
                    if (customImagePath != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(File(customImagePath!), height: 130, fit: BoxFit.cover),
                      ),
                    ],
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB88A44),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        if (customerNameCtrl.text.trim().isEmpty ||
                            customerPhoneCtrl.text.trim().isEmpty ||
                            recipientNameCtrl.text.trim().isEmpty ||
                            recipientPhoneCtrl.text.trim().isEmpty ||
                            addressCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(content: Text('يرجى تعبئة جميع الحقول المطلوبة')),
                          );
                          return;
                        }
                        if (customOnly && customImagePath == null) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(content: Text('يرجى إرفاق صورة الهدية من هاتفك')),
                          );
                          return;
                        }
                        Navigator.pop(ctx, true);
                      },
                      icon: const Icon(Icons.send),
                      label: const Text('إرسال الطلب مع الصور إلى واتساب المتجر'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (confirmed != true) return;

    final order = GiftOrder(
      orderId: _generateOrderId(),
      createdAt: DateTime.now().toString().substring(0, 16),
      customerName: customerNameCtrl.text.trim(),
      customerPhone: customerPhoneCtrl.text.trim(),
      recipientName: recipientNameCtrl.text.trim(),
      recipientPhone: recipientPhoneCtrl.text.trim(),
      address: addressCtrl.text.trim(),
      note: noteCtrl.text.trim(),
      giftTitle: customOnly ? 'طلب بصورة من العميل' : (preselectedGift?.title ?? 'هدية'),
      giftPrice: customOnly ? 'حسب التقييم' : (preselectedGift?.priceText ?? ''),
      selectedGiftImage: preselectedGift?.imagePath,
      selectedGiftIsAsset: preselectedGift?.isAsset ?? false,
      customImagePath: customImagePath,
      status: 'جديد',
    );

    setState(() => _orders.insert(0, order));
    await _saveOrders();

    final imagesToSend = <String>[];
    if (preselectedGift != null) {
      if (preselectedGift.isAsset) {
        imagesToSend.add(await _assetToTempFile(preselectedGift.imagePath));
      } else if (File(preselectedGift.imagePath).existsSync()) {
        imagesToSend.add(preselectedGift.imagePath);
      }
    }
    if (customImagePath != null && File(customImagePath).existsSync()) {
      imagesToSend.add(customImagePath);
    }

    final msg = _buildOrderMessage(order);
    try {
      final ok = await WhatsAppNative.sendDirectToWhatsApp(
        phone: kStoreWhatsApp,
        message: msg,
        imagePaths: imagesToSend,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'تم حفظ الطلب \${order.orderId} وإرساله إلى واتساب المتجر'
                : 'تعذر فتح واتساب الرسمي مباشرة. تأكد من تثبيت واتساب العادي.',
          ),
        ),
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'تعذر الإرسال إلى واتساب')),
      );
    }
  }

  Future<void> _openAdminPinDialog() async {
    final pinCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFAF6F0),
        title: const Text('لوحة تحكم صاحب المتجر'),
        content: TextField(
          controller: pinCtrl,
          keyboardType: TextInputType.number,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'أدخل رمز الدخول السري',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFB88A44), foregroundColor: Colors.white),
            onPressed: () {
              if (pinCtrl.text.trim() == kAdminPin) {
                Navigator.pop(ctx, true);
              } else {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('الرمز غير صحيح')),
                );
              }
            },
            child: const Text('دخول'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdminDashboardScreen(
            gifts: _gifts,
            orders: _orders,
            picker: _picker,
            copyImage: _copyToAppDir,
            onGiftsChanged: (updated) async {
              setState(() => _gifts = updated);
              await _saveGifts();
            },
            onOrdersChanged: (updated) async {
              setState(() => _orders = updated);
              await _saveOrders();
            },
          ),
        ),
      );
    }
  }

  Widget _field(TextEditingController c, String label, IconData icon, {TextInputType? keyboard, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFFB88A44)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['الكل', 'بوكسات', 'ورود', 'عطور', 'شوكولاتة', 'هدايا خاصة'];
    final filtered = _selectedCategory == 'الكل'
        ? _gifts
        : _gifts.where((g) => g.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('بشار للهدايا', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'لوحة التحكم',
            icon: const Icon(Icons.admin_panel_settings_outlined),
            onPressed: _openAdminPinDialog,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _navIndex == 1
              ? _buildOrdersTab()
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2B231D),
                            foregroundColor: const Color(0xFFFAF6F0),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: () => _submitOrderFlow(customOnly: true),
                          icon: const Icon(Icons.add_a_photo),
                          label: const Text('اطلب هدية بصورة من عندك وإرسالها لواتساب المتجر'),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (ctx, i) {
                          final cat = categories[i];
                          final active = cat == _selectedCategory;
                          return ChoiceChip(
                            label: Text(cat),
                            selected: active,
                            selectedColor: const Color(0xFFB88A44),
                            labelStyle: TextStyle(color: active ? Colors.white : const Color(0xFF2B231D)),
                            onSelected: (_) => setState(() => _selectedCategory = cat),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(14),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (ctx, i) {
                          final item = filtered[i];
                          return Card(
                            color: Colors.white,
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: item.isAsset
                                      ? Image.asset(item.imagePath, fit: BoxFit.cover)
                                      : Image.file(File(item.imagePath), fit: BoxFit.cover),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text(item.category, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                      const SizedBox(height: 6),
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFFB88A44),
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(vertical: 6),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                          ),
                                          onPressed: () => _submitOrderFlow(preselectedGift: item),
                                          child: const Text('اطلب الآن', style: TextStyle(fontSize: 13)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront), label: 'المعرض'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'طلباتي'),
        ],
      ),
    );
  }

  Widget _buildOrdersTab() {
    if (_orders.isEmpty) {
      return const Center(child: Text('لا توجد طلبات محفوظة بعد'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: _orders.length,
      itemBuilder: (ctx, i) {
        final o = _orders[i];
        return Card(
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            title: Text('\${o.orderId} • \${o.giftTitle}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('المستلم: \${o.recipientName} — \${o.address}\nالحالة: \${o.status}'),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}

class AdminDashboardScreen extends StatefulWidget {
  final List<GiftItem> gifts;
  final List<GiftOrder> orders;
  final ImagePicker picker;
  final Future<String> Function(File source, String prefix) copyImage;
  final Future<void> Function(List<GiftItem>) onGiftsChanged;
  final Future<void> Function(List<GiftOrder>) onOrdersChanged;

  const AdminDashboardScreen({
    super.key,
    required this.gifts,
    required this.orders,
    required this.picker,
    required this.copyImage,
    required this.onGiftsChanged,
    required this.onOrdersChanged,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late List<GiftItem> _gifts;
  late List<GiftOrder> _orders;
  static const List<String> _statuses = ['جديد', 'قيد التجهيز', 'تم التوصيل', 'ملغي'];

  @override
  void initState() {
    super.initState();
    _gifts = List.from(widget.gifts);
    _orders = List.from(widget.orders);
  }

  Future<void> _addGiftDialog() async {
    final titleCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: 'حسب الطلب');
    String category = 'هدايا خاصة';
    String? imgPath;

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: const Color(0xFFFAF6F0),
          title: const Text('إضافة هدية جديدة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'اسم الهدية *')),
                const SizedBox(height: 8),
                TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'السعر أو الوصف')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: category,
                  items: const [
                    DropdownMenuItem(value: 'بوكسات', child: Text('بوكسات')),
                    DropdownMenuItem(value: 'ورود', child: Text('ورود')),
                    DropdownMenuItem(value: 'عطور', child: Text('عطور')),
                    DropdownMenuItem(value: 'شوكولاتة', child: Text('شوكولاتة')),
                    DropdownMenuItem(value: 'هدايا خاصة', child: Text('هدايا خاصة')),
                  ],
                  onChanged: (v) => setD(() => category = v ?? 'هدايا خاصة'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await widget.picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
                    if (picked != null) {
                      final saved = await widget.copyImage(File(picked.path), 'gift_admin');
                      setD(() => imgPath = saved);
                    }
                  },
                  icon: const Icon(Icons.photo),
                  label: Text(imgPath == null ? 'اختيار صورة *' : 'تم اختيار الصورة'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty || imgPath == null) return;
                Navigator.pop(ctx, true);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );

    if (added == true && imgPath != null) {
      final item = GiftItem(
        id: 'gift_\${DateTime.now().millisecondsSinceEpoch}',
        title: titleCtrl.text.trim(),
        category: category,
        priceText: priceCtrl.text.trim(),
        description: '',
        imagePath: imgPath!,
        isAsset: false,
      );
      setState(() => _gifts.insert(0, item));
      await widget.onGiftsChanged(_gifts);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة التحكم (773331)'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'إدارة الهدايا'),
              Tab(text: 'إدارة الطلبات'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color(0xFFB88A44),
          foregroundColor: Colors.white,
          onPressed: _addGiftDialog,
          icon: const Icon(Icons.add),
          label: const Text('إضافة هدية'),
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _gifts.length,
              itemBuilder: (ctx, i) {
                final g = _gifts[i];
                return Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: g.isAsset
                          ? Image.asset(g.imagePath, width: 52, height: 52, fit: BoxFit.cover)
                          : Image.file(File(g.imagePath), width: 52, height: 52, fit: BoxFit.cover),
                    ),
                    title: Text(g.title),
                    subtitle: Text('\${g.category} • \${g.priceText}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        setState(() => _gifts.removeAt(i));
                        await widget.onGiftsChanged(_gifts);
                      },
                    ),
                  ),
                );
              },
            ),
            ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _orders.length,
              itemBuilder: (ctx, i) {
                final o = _orders[i];
                return Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('\${o.orderId} — \${o.giftTitle}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('العميل: \${o.customerName} (\${o.customerPhone})'),
                        Text('المستلم: \${o.recipientName} (\${o.recipientPhone})'),
                        Text('العنوان: \${o.address}'),
                        const SizedBox(height: 8),
                        DropdownButton<String>(
                          value: _statuses.contains(o.status) ? o.status : 'جديد',
                          items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                          onChanged: (val) async {
                            if (val == null) return;
                            setState(() => _orders[i] = o.copyWith(status: val));
                            await widget.onOrdersChanged(_orders);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
