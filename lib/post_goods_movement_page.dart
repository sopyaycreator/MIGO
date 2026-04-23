import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PostGoodsMovementPage extends StatefulWidget {
  final String? scannedMaterial;
  const PostGoodsMovementPage({super.key, this.scannedMaterial});

  @override
  State<PostGoodsMovementPage> createState() => _PostGoodsMovementPageState();
}

class _PostGoodsMovementPageState extends State<PostGoodsMovementPage> {
  final postingDateController = TextEditingController(text: "2026-02-21");
  final documentDateController = TextEditingController(text: "2026-02-21");
  final movementCodeController = TextEditingController(text: "01");
  late TextEditingController materialController;
  final plantController = TextEditingController();
  final storageController = TextEditingController();
  final movementTypeController = TextEditingController(text: "501");
  final qtyController = TextEditingController();
  final unitController = TextEditingController();

  bool loading = false;
  String result = '';
  List<String> plantList = [];
  String? selectedPlant;
  bool plantLoading = false;
  bool plantLoaded = false;

  final Color sapBrandBlue = const Color(0xFF0A6ED1);
  final Color appBgColor = const Color(0xFFF7F9FC); // Off-white/gray background
  final Color cardBgColor = Colors.white;

  @override
  void initState() {
    super.initState();

    materialController = TextEditingController(
      text: widget.scannedMaterial ?? '',
    );
  }

  Future<void> fetchPlants() async {
    if (plantLoaded || plantLoading) return;
    setState(() {
      plantLoading = true;
    });

    const username = 'PURCHASEORDER_USER';
    const password = r'F8AV9J8<6yA6F8V&4Zw$M7mP#K-3>nx[rLch3Q-W';

    final auth = 'Basic ${base64Encode(utf8.encode('$username:$password'))}';

    final url = Uri.parse(
      "https://my410036-api.s4hana.cloud.sap/sap/opu/odata/sap/API_MATERIAL_STOCK_SRV/A_MatlStkInAcctMod"
      "?\$select=Plant&\$format=json",
    );

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": auth, "Accept": "application/json"},
      );

      final data = jsonDecode(response.body);

      final results = data['d']['results'] as List;

      final plants = results.map((e) => e['Plant'].toString()).toSet().toList();

      setState(() {
        plantList = plants;
        plantLoading = false;
        plantLoaded = true;
      });
    } catch (e) {
      setState(() {
        plantLoading = false;
      });
    }
  }

  Future<void> postGoodsMovement() async {
    setState(() {
      loading = true;
      result = '';
    });

    const username = 'PURCHASEORDER_USER';
    const password = r'F8AV9J8<6yA6F8V&4Zw$M7mP#K-3>nx[rLch3Q-W';

    final auth = 'Basic ${base64Encode(utf8.encode('$username:$password'))}';

    final url = Uri.parse(
      'https://my410036-api.s4hana.cloud.sap/sap/opu/odata/sap/API_MATERIAL_DOCUMENT_SRV/A_MaterialDocumentHeader',
    );

    try {
      // STEP 1 TOKEN FETCH
      final getResponse = await http.get(
        url,
        headers: {
          "Authorization": auth,
          "X-CSRF-Token": "Fetch",
          "Accept": "application/json",
        },
      );

      final token = getResponse.headers['x-csrf-token'];

      final rawCookie = getResponse.headers['set-cookie'] ?? '';

      // extract only cookie values
      final cookie = rawCookie
          .split(',')
          .map((c) => c.split(';')[0])
          .join('; ');

      if (token == null || token.isEmpty) {
        setState(() {
          loading = false;
          result = "CSRF Token fetch failed";
        });
        return;
      }

      final body = {
        "PostingDate": "${postingDateController.text}T00:00:00",
        "DocumentDate": "${documentDateController.text}T00:00:00",
        "GoodsMovementCode": movementCodeController.text,
        "to_MaterialDocumentItem": [
          {
            "Material": materialController.text,
            "Plant": plantController.text,
            "StorageLocation": storageController.text,
            "GoodsMovementType": movementTypeController.text,
            "QuantityInEntryUnit": qtyController.text,
            "EntryUnit": unitController.text,
          },
        ],
      };

      // STEP 2 POST
      final postResponse = await http.post(
        url,
        headers: {
          "Authorization": auth,
          "X-CSRF-Token": token,
          "Cookie": cookie,
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(body),
      );

      setState(() {
        loading = false;
        result = "Status: ${postResponse.statusCode}\n\n${postResponse.body}";
      });
    } catch (e) {
      setState(() {
        loading = false;
        result = e.toString();
      });
    }
  }

  Widget _buildInput(String hint, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          labelText: hint, // Using label for better UX in long forms
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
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
      ),
    );
  }

  Widget _buildPlantDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: fetchPlants,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F3F4),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedPlant,
              isExpanded: true,
              hint: Text(
                plantLoading ? "Loading Plants..." : "Select Plant",
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
              items: plantList.map((plant) {
                return DropdownMenuItem(value: plant, child: Text(plant));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedPlant = value;
                  plantController.text = value ?? '';
                });
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget plantDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: fetchPlants, // <-- call API when touched
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: DropdownButton<String>(
            value: selectedPlant,
            isExpanded: true,
            underline: const SizedBox(),

            hint: plantLoading
                ? const Text("Loading Plants...")
                : const Text("Select Plant"),

            items: plantList.map((plant) {
              return DropdownMenuItem(value: plant, child: Text(plant));
            }).toList(),

            onTap: fetchPlants, // <-- also works when dropdown arrow clicked

            onChanged: (value) {
              setState(() {
                selectedPlant = value;
                plantController.text = value ?? '';
              });
            },
          ),
        ),
      ),
    );
  }

  Widget input(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black87,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Icon(Icons.qr_code_scanner, color: sapBrandBlue),
          const SizedBox(width: 20),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "SAP",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: sapBrandBlue,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Post Goods Movement",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),

            // Main Form Card
            Container(
              padding: const EdgeInsets.all(20),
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
                  _buildInput(
                    "Posting Date (YYYY-MM-DD)",
                    postingDateController,
                  ),
                  _buildInput(
                    "Document Date (YYYY-MM-DD)",
                    documentDateController,
                  ),
                  _buildInput("Goods Movement Code", movementCodeController),
                  _buildInput("Material", materialController),
                  _buildPlantDropdown(),
                  _buildInput("Storage Location", storageController),
                  _buildInput("Goods Movement Type", movementTypeController),
                  Row(
                    children: [
                      Expanded(child: _buildInput("Quantity", qtyController)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildInput("Unit", unitController)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: sapBrandBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      onPressed: loading ? null : postGoodsMovement,
                      child: loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "POST DOCUMENT",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Result Section
            if (result.isNotEmpty) ...[
              const Text(
                "Execution Result",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:
                      result.contains("Status: 201") ||
                          result.contains("Status: 200")
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color:
                        result.contains("Status: 201") ||
                            result.contains("Status: 200")
                        ? Colors.green.withValues(alpha: 0.3)
                        : Colors.red.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      result.contains("Status: 201") ||
                              result.contains("Status: 200")
                          ? Icons.check_circle
                          : Icons.error,
                      color:
                          result.contains("Status: 201") ||
                              result.contains("Status: 200")
                          ? Colors.green
                          : Colors.red,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        result,
                        style: const TextStyle(fontSize: 13, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ],
        ),
      ),
    );
  }
}
