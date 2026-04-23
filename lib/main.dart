import 'dart:convert';
import 'package:business_partner/barcode_scanner.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'material_stock_page.dart';
import 'post_goods_movement_page.dart';
import 'sap_news_tile.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "SAP Mobile",
      theme: ThemeData(
        primaryColor: const Color(0xFF0A6ED1),
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0A6ED1),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final Color sapBrandBlue = const Color(0xff0A6ED1);
    return Scaffold(
      backgroundColor: const Color(0xffF5F6F8),
      drawer: _buildDrawer(),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.black87, size: 28),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          // Notification Icon with Badge
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.notifications_none,
                  color: Colors.black87,
                  size: 28,
                ),
                onPressed: () {},
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    "6",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),

          // QR Scanner Button
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BarcodeScannerPage()),
                );

                if (result != null && mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PostGoodsMovementPage(scannedMaterial: result),
                    ),
                  );
                }
              },
              child: SizedBox(
                width: 36,
                height: 36,

                child: const Icon(
                  Icons.qr_code_scanner,
                  color: Colors.blue,
                  size: 26,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "SAP",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff0A6ED1),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "New To-Dos",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              /// BIG CARD
              const SapNewsTile(),

              const SizedBox(height: 24),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Monitoring Apps",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.35,
                  children: [
                    _smallCard(
                      title: "Business Partners",
                      subtitle: "View Master Data",
                      icon: Icons.people,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BusinessPartnerPage(),
                          ),
                        );
                      },
                    ),

                    _smallCard(
                      title: "Material Stock",
                      subtitle: "Stock by Plant",
                      icon: Icons.inventory_2,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MaterialStockPage(),
                          ),
                        );
                      },
                    ),

                    _smallCard(
                      title: "Goods Movement",
                      subtitle: "Post Document",
                      icon: Icons.local_shipping,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PostGoodsMovementPage(),
                          ),
                        );
                      },
                    ),

                    _smallCard(
                      title: "Analytics",
                      subtitle: "KPI Dashboard",
                      icon: Icons.bar_chart,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (v) {
          setState(() {
            currentIndex = v;
          });
        },
        selectedItemColor: const Color(0xff0A6ED1),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: "Start",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.apps), label: "Apps"),
          BottomNavigationBarItem(icon: Icon(Icons.task_alt), label: "To Do"),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          /// PROFILE HEADER
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xff0A6ED1)),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Color(0xff0A6ED1)),
            ),
            accountName: const Text("SAP User"),
            accountEmail: const Text("user@sap-demo.com"),
          ),

          /// PROFILE DETAILS
          ListTile(
            leading: const Icon(Icons.badge),
            title: const Text("Employee ID"),
            subtitle: const Text("EMP-10021"),
          ),

          ListTile(
            leading: const Icon(Icons.business),
            title: const Text("Company"),
            subtitle: const Text("SAP S/4HANA Cloud"),
          ),

          ListTile(
            leading: const Icon(Icons.location_on),
            title: const Text("Plant"),
            subtitle: const Text("1001 / 2001"),
          ),

          const Divider(),

          /// SETTINGS
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text("Settings"),
            onTap: () {},
          ),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout"),
            onTap: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _smallCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              blurRadius: 8,
              color: Colors.black12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28, color: const Color(0xff0A6ED1)),
            const Spacer(),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class BusinessPartnerPage extends StatefulWidget {
  const BusinessPartnerPage({super.key});

  @override
  State<BusinessPartnerPage> createState() => _BusinessPartnerPageState();
}

class _BusinessPartnerPageState extends State<BusinessPartnerPage> {
  bool loading = true;
  String error = '';
  List items = [];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    const username = 'PURCHASEORDER_USER';

    const password = r'F8AV9J8<6yA6F8V&4Zw$M7mP#K-3>nx[rLch3Q-W';

    final auth = 'Basic ${base64Encode(utf8.encode('$username:$password'))}';

    final url = Uri.parse(
      'https://my410036-api.s4hana.cloud.sap/sap/opu/odata/sap/API_BUSINESS_PARTNER/A_BusinessPartner?\$top=20&\$format=json',
    );

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": auth, "Accept": "application/json"},
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        setState(() {
          items = body['d']['results'] ?? [];
          loading = false;
        });
      } else {
        setState(() {
          error = "HTTP ${response.statusCode}";
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  String cleanDate(String raw) {
    if (raw.contains('/Date(')) {
      final ms = int.parse(raw.replaceAll('/Date(', '').replaceAll(')/', ''));
      final dt = DateTime.fromMillisecondsSinceEpoch(ms);
      return "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Business Partners")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error.isNotEmpty
          ? Center(child: Text(error))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final bp = items[index];

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bp['BusinessPartnerFullName'] ?? '',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text("BP: ${bp['BusinessPartner']}"),
                        Text("Customer: ${bp['Customer']}"),
                        Text("Supplier: ${bp['Supplier']}"),
                        Text("Created: ${cleanDate(bp['CreationDate'])}"),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
