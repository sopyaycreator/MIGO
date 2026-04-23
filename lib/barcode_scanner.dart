import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({super.key});

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  final MobileScannerController controller = MobileScannerController();
  bool scanned = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scanWidth = size.width * 0.75;
    final scanHeight = 220.0;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan Barcode / QR"),
        backgroundColor: const Color(0xff0A6ED1),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => controller.toggleTorch(),
          ),
        ],
      ),
    body: Stack(
        children: [
          /// CAMERA
          MobileScanner(
            controller: controller,
            onDetect: (capture) {
              if (scanned) return;

              final List<Barcode> barcodes = capture.barcodes;

              if (barcodes.isNotEmpty) {
                final code = barcodes.first.rawValue ?? "";

                scanned = true;
                Navigator.pop(context, code);
              }
            },
          ),

          /// DARK OVERLAY
          ColorFiltered(
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.45),
              BlendMode.srcOut,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    backgroundBlendMode: BlendMode.dstOut,
                  ),
                ),

                Center(
                  child: Container(
                    width: scanWidth,
                    height: scanHeight,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// BORDER RECTANGLE
          Center(
            child: Container(
              width: scanWidth,
              height: scanHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xff0A6ED1),
                  width: 3,
                ),
              ),
            ),
          ),

          /// CORNERS
          Center(
            child: SizedBox(
              width: scanWidth,
              height: scanHeight,
              child: Stack(
                children: [
                  _corner(top: 0, left: 0),
                  _corner(top: 0, right: 0),
                  _corner(bottom: 0, left: 0),
                  _corner(bottom: 0, right: 0),
                ],
              ),
            ),
          ),

          /// TEXT
          Positioned(
            bottom: 60,
            left: 20,
            right: 20,
            child: Column(
              children: const [
                Text(
                  "Place barcode or QR inside frame",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Scanner will detect automatically",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _corner({
    double? top,
    double? left,
    double? right,
    double? bottom,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border(
            top: top != null
                ? const BorderSide(color: Colors.white, width: 4)
                : BorderSide.none,
            left: left != null
                ? const BorderSide(color: Colors.white, width: 4)
                : BorderSide.none,
            right: right != null
                ? const BorderSide(color: Colors.white, width: 4)
                : BorderSide.none,
            bottom: bottom != null
                ? const BorderSide(color: Colors.white, width: 4)
                : BorderSide.none,
          ),
        ),
      ),
    );
  }
}