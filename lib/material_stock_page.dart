import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MaterialStockPage extends StatefulWidget {
  const MaterialStockPage({super.key});

  @override
  State<MaterialStockPage> createState() => _MaterialStockPageState();
}

class _MaterialStockPageState extends State<MaterialStockPage> {
  final plantController = TextEditingController();
  final storageController = TextEditingController();

  bool loading = false;
  String error = '';
  List items = [];

  // Colors based on the provided screenshot
  final Color sapBrandBlue = const Color(0xFF0A6ED1);
  final Color appBgColor = const Color(0xFFF7F9FC); // Off-white/gray background
  final Color cardBgColor = Colors.white;

  Future<void> fetchStock() async {
    final plant = plantController.text.trim();
    final storage = storageController.text.trim();

    if (plant.isEmpty || storage.isEmpty) {
      setState(() => error = "Please enter Plant and Storage Location");
      return;
    }

    setState(() {
      loading = true;
      error = '';
      items = [];
    });

    const username = 'PURCHASEORDER_USER';
    const password = 'F8AV9J8<6yA6F8V&4Zw\$M7mP#K-3>nx[rLch3Q-W';
    final basicAuth =
        'Basic ${base64Encode(utf8.encode('$username:$password'))}';

    final uri = Uri.https(
      'my410036-api.s4hana.cloud.sap',
      '/sap/opu/odata/sap/API_MATERIAL_STOCK_SRV/A_MatlStkInAcctMod',
      {
        r'$filter': "Plant eq '$plant' and StorageLocation eq '$storage'",
        r'$format': 'json',
      },
    );

    try {
      final response = await http.get(
        uri,
        headers: {'Authorization': basicAuth, 'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          items = data['d']['results'] ?? [];
          loading = false;
        });
      } else {
        setState(() {
          error = "Request failed with status: ${response.statusCode}";
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = "Network error. Please try again.";
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black87),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.black87),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(Icons.qr_code_scanner, color: sapBrandBlue),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "SAP",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xff0A6ED1),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Monitoring Details",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),

            // Input Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBgColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildInput("Plant", plantController),
                  const SizedBox(height: 12),
                  _buildInput("Storage Location", storageController),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: sapBrandBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      onPressed: fetchStock,
                      child: const Text(
                        "Search Stock",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  error,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),

            const SizedBox(height: 24),
            const Text(
              "Stock Results",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: loading
                  ? Center(
                      child: CircularProgressIndicator(color: sapBrandBlue),
                    )
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) =>
                          _buildResultCard(items[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF1F3F4),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildResultCard(Map item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.inventory_2_outlined, color: sapBrandBlue, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['Material'] ?? '-',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  "Plant: ${item['Plant']}",
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          Text(
            item['MatlWrhsStkQtyInMatlBaseUnit']?.toString() ?? '0',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: sapBrandBlue,
            ),
          ),
        ],
      ),
    );
  }
}
