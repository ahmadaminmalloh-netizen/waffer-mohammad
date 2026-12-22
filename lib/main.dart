import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'وفّر',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        routes: {
          '/': (_) => const Shell(),
          '/details': (_) => const DetailsScreen(),
          '/login': (_) => const LoginScreen(),
          '/store': (_) => const StoreScreen(),
          '/add-offer': (_) => const AddOfferScreen(),
          '/admin': (_) => const AdminScreen(),
          '/support': (_) => const SupportScreen(),
          '/complaint': (_) => const ComplaintScreen(),
        },
      );
}

final appTheme = ThemeData(
  scaffoldBackgroundColor: const Color(0xFFF8FAFC),
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF059669)),
  inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
);
class Offer {
  Offer(this.title, this.store, this.area, this.category, this.oldPrice, this.price, this.qty);
  final String title, store, area, category;
  final double oldPrice, price;
  int qty;
}

class Order {
  Order(this.offer, this.qty, this.time)
      : code = 'WF-${DateTime.now().millisecondsSinceEpoch % 100000}',
        large = qty > offer.qty / 2;
  final Offer offer;
  final int qty;
  final String time, code;
  final bool large;
  String status = 'قيد الانتظار';
}

final offers = <Offer>[
  Offer('سلة مخبوزات طازجة', 'مخابز السفراء', 'عمان', 'مخابز', 3.5, 0, 6),
  Offer('وجبة أرز ودجاج', 'مطعم القدس', 'عمان', 'وجبات', 5, 2.5, 4),
  Offer('صندوق حلويات', 'حلويات الشمال', 'إربد', 'حلويات', 6, 3, 5),
];
final orders = <Order>[];
final complaints = <String>[];
final pendingStores = <String>['مخبز الياسمين', 'مطعم البلد'];

/// Centers content and limits width on large screens.
class Body extends StatelessWidget {
  const Body({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SafeArea(
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: child)),
      );
}

class AppField extends StatelessWidget {
  const AppField(this.label, this.controller, {super.key, this.validator, this.number = false, this.secret = false});
  final String label;
  final TextEditingController controller;
  final String? Function(String)? validator;
  final bool number, secret;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          obscureText: secret,
          keyboardType: number ? TextInputType.number : null,
          decoration: InputDecoration(labelText: label),
          validator: (v) {
            final t = (v ?? '').trim();
            if (t.isEmpty) return 'هذا الحقل مطلوب';
            return validator?.call(t);
          },
        ),
      );
}

class OfferCard extends StatelessWidget {
  const OfferCard(this.offer, {super.key, this.onTap});
  final Offer offer;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF059669);
    final icon = {'مخابز': '🥖', 'حلويات': '🍰'}[offer.category] ?? '🍛';
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Container(
              width: 80,
              height: 80,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(16)),
              child: Text(icon, style: const TextStyle(fontSize: 36)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(offer.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(offer.store),
                Text('${offer.area} | المتوفر: ${offer.qty}', style: const TextStyle(color: green)),
                Wrap(spacing: 8, children: [
                  Text(offer.price == 0 ? 'مجانية 💚' : '${offer.price.toStringAsFixed(2)} د.أ',
                      style: const TextStyle(color: green, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('${offer.oldPrice.toStringAsFixed(2)} د.أ',
                      style: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough)),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// One column on phones, two on wide screens.
class OfferGrid extends StatelessWidget {
  const OfferGrid(this.items, {super.key, required this.onTap});
  final List<Offer> items;
  final void Function(Offer) onTap;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, box) {
        final width = box.maxWidth > 600 ? box.maxWidth / 2 : box.maxWidth;
        if (items.isEmpty) return const Center(child: Text('لا توجد عروض'));
        return Wrap(children: [
          for (final o in items) SizedBox(width: width, child: OfferCard(o, onTap: () => onTap(o))),
        ]);
      });
}

void toast(BuildContext c, String m) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

class Hero1 extends StatelessWidget {
  const Hero1({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(colors: [Color(0xFF059669), Color(0xFF0F766E)]),
        ),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('طعام طازج بنصف السعر..', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          Text('وفّر نفقاتك اليومية', style: TextStyle(color: Color(0xFFFCD34D), fontSize: 26, fontWeight: FontWeight.bold)),
          Text('وساهم في تقليل الهدر', style: TextStyle(color: Colors.white, fontSize: 22)),
          SizedBox(height: 8),
          Text('احجز وجبتك وادفع نقداً عند الاستلام من المتجر', style: TextStyle(color: Colors.white70)),
        ]),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  String category = 'الكل', query = '', area = 'الكل';
  double max = 15;

  Future<void> open(Offer o) async {
    await Navigator.pushNamed(context, '/details', arguments: o);
    if (mounted) setState(() {});
  }

  Widget chips(List<String> values, String selected, void Function(String) pick) => Wrap(spacing: 8, children: [
        for (final v in values)
          ChoiceChip(label: Text(v), selected: v == selected, onSelected: (_) => setState(() => pick(v))),
      ]);

  List<Widget> page() => switch (tab) {
        0 => [
            const Hero1(),
            const Card(
              child: ListTile(
                leading: Text('🕌', style: TextStyle(fontSize: 28)),
                title: Text('ثلاجات الخير في المساجد'),
                subtitle: Text('قريباً'),
              ),
            ),
            chips(['الكل', 'مخابز', 'وجبات', 'حلويات'], category, (v) => category = v),
            OfferGrid(offers.where((o) => category == 'الكل' || o.category == category).toList(), onTap: open),
          ],
        1 => [
            TextFormField(
              initialValue: query,
              decoration: const InputDecoration(labelText: 'ابحث عن وجبة أو متجر'),
              onChanged: (v) => setState(() => query = v.trim()),
            ),
            chips(['الكل', 'عمان', 'إربد'], area, (v) => area = v),
            Text('الحد الأقصى للسعر: ${max.round()} د.أ'),
            Slider(value: max, max: 15, divisions: 15, onChanged: (v) => setState(() => max = v)),
            OfferGrid(
              offers
                  .where((o) =>
                      (o.title.contains(query) || o.store.contains(query)) &&
                      (area == 'الكل' || o.area == area) &&
                      o.price <= max)
                  .toList(),
              onTap: open,
            ),
          ],
        2 => [
            if (orders.isEmpty) const Center(child: Text('لا توجد حجوزات بعد')),
            for (final r in orders)
              Card(
                child: ListTile(
                  title: Text('${r.offer.title} × ${r.qty}'),
                  subtitle: Text('رمز الحجز: ${r.code}\n${r.status} | الوصول: ${r.time}\n'
                      'المجموع نقداً: ${(r.qty * r.offer.price).toStringAsFixed(2)} د.أ'),
                ),
              ),
          ],
        _ => [
            for (final (title, route) in const [
              ('تسجيل الدخول', '/login'),
              ('لوحة المتجر', '/store'),
              ('لوحة المدير', '/admin'),
              ('الدعم الفني', '/support'),
              ('تقديم شكوى', '/complaint'),
            ])
              ListTile(
                title: Text(title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  await Navigator.pushNamed(context, route);
                  if (mounted) setState(() {});
                },
              ),
          ],
      };

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('وفّر')),
        body: Body(child: ListView(padding: const EdgeInsets.all(12), children: page())),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.search), label: 'البحث'),
            NavigationDestination(icon: Icon(Icons.receipt), label: 'طلباتي'),
            NavigationDestination(icon: Icon(Icons.person), label: 'حسابي'),
          ],
        ),
      );
}

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key});
  @override
  State<DetailsScreen> createState() => _DetailsState();
}

class _DetailsState extends State<DetailsScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), phone = TextEditingController();
  final qty = TextEditingController(text: '1'), time = TextEditingController();

  @override
  void dispose() {
    for (final c in [name, phone, qty, time]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final o = ModalRoute.of(context)!.settings.arguments as Offer;
    return Scaffold(
      appBar: AppBar(title: Text(o.title)),
      body: Body(
        child: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(12), children: [
            OfferCard(o),
            Text('السعر الأصلي: ${o.oldPrice} د.أ'),
            const SizedBox(height: 12),
            AppField('الاسم', name),
            AppField('رقم الهاتف', phone,
                number: true,
                validator: (v) => RegExp(r'^07[789]\d{7}$').hasMatch(v) ? null : 'رقم أردني غير صحيح'),
            AppField('الكمية', qty, number: true, validator: (v) {
              final n = int.tryParse(v);
              return n != null && n > 0 && n <= o.qty ? null : 'أدخل كمية من 1 إلى ${o.qty}';
            }),
            AppField('وقت الوصول المتوقع', time),
            FilledButton(
              onPressed: () {
                if (!form.currentState!.validate()) return;
                final order = Order(o, int.parse(qty.text.trim()), time.text.trim());
                orders.add(order);
                toast(context, order.large ? 'طلب كبير: أُرسل تنبيه عاجل للمتجر' : 'أُرسل الحجز للمتجر');
                Navigator.pop(context);
              },
              child: const Text('احجز الآن'),
            ),
          ]),
        ),
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel(this.title, this.children, {super.key, this.fab});
  final String title;
  final List<Widget> children;
  final Widget? fab;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        floatingActionButton: fab,
        body: Body(child: ListView(padding: const EdgeInsets.all(12), children: children)),
      );
}

/// Shared validated form used by login, offer and complaint screens.
class SimpleForm extends StatefulWidget {
  const SimpleForm(this.title, this.labels, this.onSubmit, {super.key, this.rules = const {}});
  final String title;
  final List<String> labels;
  final Map<int, String? Function(String)> rules;
  final void Function(List<String>) onSubmit;
  @override
  State<SimpleForm> createState() => _SimpleFormState();
}

class _SimpleFormState extends State<SimpleForm> {
  final form = GlobalKey<FormState>();
  late final fields = [for (final _ in widget.labels) TextEditingController()];
  @override
  void dispose() {
    for (final c in fields) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Body(
          child: Form(
            key: form,
            child: ListView(padding: const EdgeInsets.all(12), children: [
              for (var i = 0; i < fields.length; i++)
                AppField(widget.labels[i], fields[i],
                    validator: widget.rules[i], secret: widget.labels[i] == 'كلمة المرور'),
              FilledButton(
                onPressed: () {
                  if (!form.currentState!.validate()) return;
                  widget.onSubmit([for (final c in fields) c.text.trim()]);
                  toast(context, 'تم بنجاح');
                  Navigator.pop(context);
                },
                child: const Text('إرسال'),
              ),
            ]),
          ),
        ),
      );
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      SimpleForm('تسجيل الدخول', const ['البريد الإلكتروني', 'كلمة المرور'], (_) {}, rules: {
        0: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v) ? null : 'بريد غير صحيح',
        1: (v) => v.length >= 6 ? null : '6 خانات على الأقل',
      });
}

class AddOfferScreen extends StatelessWidget {
  const AddOfferScreen({super.key});
  @override
  Widget build(BuildContext context) => SimpleForm(
        'عرض جديد',
        const ['اسم العرض', 'السعر الأصلي', 'سعر الخصم', 'الكمية'],
        (v) => offers.add(Offer(v[0], 'متجري', 'عمان', 'وجبات', double.parse(v[1]), double.parse(v[2]), int.parse(v[3]))),
        rules: {
          1: (v) => (double.tryParse(v) ?? -1) >= 0 ? null : 'رقم غير صحيح',
          2: (v) => (double.tryParse(v) ?? -1) >= 0 ? null : 'رقم غير صحيح',
          3: (v) => (int.tryParse(v) ?? 0) > 0 ? null : 'عدد صحيح أكبر من صفر',
        },
      );
}

class ComplaintScreen extends StatelessWidget {
  const ComplaintScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      SimpleForm('تقديم شكوى', const ['اسم المتجر', 'نص الشكوى'], (v) => complaints.add('${v[0]}: ${v[1]}'));
}

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});
  @override
  State<StoreScreen> createState() => _StoreState();
}

class _StoreState extends State<StoreScreen> {
  @override
  Widget build(BuildContext context) => Panel(
        'لوحة المتجر',
        [
          if (orders.isEmpty) const Text('لا توجد طلبات'),
          for (final r in orders)
            Card(
              child: ListTile(
                title: Text('${r.large ? "⚠️ طلب كبير - " : ""}${r.offer.title} × ${r.qty}'),
                subtitle: Text('${r.code} | ${r.status}'),
                trailing: PopupMenuButton<String>(
                  onSelected: (s) => setState(() {
                    if (s == 'مؤكد') {
                      if (r.qty > r.offer.qty) return toast(context, 'الكمية غير كافية');
                      r.offer.qty -= r.qty;
                    }
                    r.status = s;
                  }),
                  itemBuilder: (_) => [
                    for (final s in [
                      if (r.status == 'قيد الانتظار') ...['مؤكد', 'مرفوض'],
                      if (r.status == 'مؤكد') 'مكتمل',
                    ])
                      PopupMenuItem(value: s, child: Text(s)),
                  ],
                ),
              ),
            ),
        ],
        fab: FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, '/add-offer'),
          child: const Icon(Icons.add),
        ),
      );
}

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminState();
}

class _AdminState extends State<AdminScreen> {
  @override
  Widget build(BuildContext context) => Panel('متاجر بانتظار الموافقة', [
        for (final s in pendingStores)
          ListTile(
            title: Text(s),
            trailing: FilledButton(
              onPressed: () => setState(() => pendingStores.remove(s)),
              child: const Text('موافقة'),
            ),
          ),
      ]);
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});
  @override
  Widget build(BuildContext context) => Panel('الشكاوى', [
        if (complaints.isEmpty) const Text('لا توجد شكاوى'),
        for (final c in complaints) Card(child: ListTile(title: Text(c))),
      ]);
}
