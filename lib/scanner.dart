import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:flutter/services.dart'; // For copying to clipboard
import 'package:url_launcher/url_launcher.dart'; // For launching URLs

class Scanner extends StatefulWidget {
  @override
  _ScannerState createState() => _ScannerState();
}

class _ScannerState extends State<Scanner> {
  String scannedCode = 'No code scanned yet';
  bool isUrl = false; // To check if the scanned code is a URL

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Scan Codes',
          textAlign: TextAlign.center,
        ),
        backgroundColor: Colors.purple.shade300,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/backimage.png'), // Your image path
            fit: BoxFit.cover, // Ensures the image covers the whole screen
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 170),
                ElevatedButton(
                  onPressed: () => scanBarcode(),
                  child: Text('Scan QR/Barcode'),
                  style: ElevatedButton.styleFrom(
                    textStyle: TextStyle(fontSize: 20),
                    backgroundColor: Colors.purple.shade300,
                    foregroundColor: Colors.white,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Scanned Code:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        scannedCode,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.copy),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: scannedCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Copied to clipboard')),
                        );
                      },
                    ),
                  ],
                ),
                SizedBox(height: 20),
                if (isUrl) // Show button if the scanned code is a URL
                  ElevatedButton(
                    onPressed: () => _launchURL(scannedCode),
                    child: Text('Open URL'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> scanBarcode() async {
    try {
      String barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
          '#ff6666', 'Cancel', true, ScanMode.BARCODE);
      if (!mounted) return;

      setState(() {
        scannedCode =
        barcodeScanRes != '-1' ? barcodeScanRes : 'Failed to scan';
        isUrl = Uri.tryParse(scannedCode)?.hasScheme ?? false; // Check if the scanned code has a scheme (http or https)
      });
    } catch (e) {
      setState(() {
        scannedCode = 'Failed to scan';
        isUrl = false;
      });
    }
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $url')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open URL: $e')),
      );
    }
  }
}