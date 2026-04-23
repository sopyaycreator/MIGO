import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:webfeed_plus/webfeed_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class SapNewsTile extends StatefulWidget {
  const SapNewsTile({super.key});

  @override
  State<SapNewsTile> createState() => _SapNewsTileState();
}

class _SapNewsTileState extends State<SapNewsTile> {
  bool loading = true;
  String title = '';
  String date = '';
  String link = '';
  String imageUrl = '';

  @override
  void initState() {
    super.initState();
    loadNews();
  }

  Future<void> loadNews() async {
    try {
      final response = await http.get(Uri.parse('https://news.sap.com/feed/'));

      final feed = RssFeed.parse(response.body);
      final item = feed.items!.first;

      setState(() {
        title = item.title ?? '';
        link = item.link ?? '';
        date = item.pubDate?.toString() ?? '';

        imageUrl = item.media?.contents?.isNotEmpty == true
            ? item.media!.contents!.first.url ?? ''
            : '';

        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
        title = "Unable to load SAP News";
      });
    }
  }

  Future<void> openNews() async {
    if (link.isEmpty) return;

    final uri = Uri.parse(link);

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint("Launch failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return InkWell(
      onTap: openNews,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        constraints: const BoxConstraints(minHeight: 120),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            /// IMAGE TOP LEFT
            Align(
              alignment: Alignment.topLeft,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/SAP_2011_logo.png',
                  height: 60,
                  width: 60,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "SAP Community News",
              style: TextStyle(
                fontSize: 12,
                color: Colors.blue,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(
              date,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
