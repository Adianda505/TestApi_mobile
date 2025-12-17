// lib/screens/detail_screen.dart (Versi Baru dengan WebView)
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/article.dart';

class DetailScreen extends StatefulWidget {
  final Article article;

  const DetailScreen({super.key, required this.article});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final WebViewController controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      // Pastikan URL dimuat
      ..loadRequest(Uri.parse(widget.article.url))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            // Sembunyikan indikator loading saat halaman selesai dimuat
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            // Tangani error jika terjadi
            print('Web resource error: ${error.description}');
            setState(() {
              _isLoading = false;
            });
          },
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.article.sourceName),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      // Tampilkan WebView
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          // Tampilkan loading spinner saat konten masih dimuat
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}