import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import 'color_picker_screen.dart';

class RemoveBgScreen extends StatefulWidget {
  final Uint8List originalImageBytes;
  final String filename;

  const RemoveBgScreen({super.key, required this.originalImageBytes, required this.filename});

  @override
  State<RemoveBgScreen> createState() => _RemoveBgScreenState();
}

class _RemoveBgScreenState extends State<RemoveBgScreen> {
  bool _isLoading = false;
  Uint8List? _processedImageBytes;

  final String _removeBgApiKey = '6vRaTj86CmgVw47Pxj8VHSrv';

  Future<void> _removeBackground() async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (_removeBgApiKey == 'YOUR_REMOVE_BG_API_KEY') {
        _showSnackBar('Please set your remove.bg API key in the code (remove_bg_screen.dart).');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.remove.bg/v1.0/removebg'),
      );
      request.headers.addAll({'X-Api-Key': _removeBgApiKey});
      request.files.add(http.MultipartFile.fromBytes('image_file', widget.originalImageBytes, filename: widget.filename));

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.toBytes();
        setState(() {
          _processedImageBytes = responseData;
        });
      } else {
        var errorString = await response.stream.bytesToString();
        _showSnackBar('Failed to remove background: ${response.statusCode} - $errorString');
      }
    } catch (e) {
      _showSnackBar('Error removing background: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Background Remove', style: TextStyle(color: kCardColor, fontWeight: FontWeight.bold)),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: kPrimaryGradient)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: kBackgroundGradient),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: kCardColor,
                    borderRadius: kDefaultBorderRadius,
                    boxShadow: kCardShadow,
                  ),
                  child: ClipRRect(
                    borderRadius: kDefaultBorderRadius,
                    child: _processedImageBytes != null
                        ? Image.memory(_processedImageBytes!, fit: BoxFit.contain)
                        : Image.memory(widget.originalImageBytes, fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_processedImageBytes == null) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _removeBackground,
                        icon: _isLoading 
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: kCardColor, strokeWidth: 2))
                            : const Icon(Icons.auto_fix_high, color: Colors.white),
                        label: Text(
                          _isLoading ? 'Processing...' : 'Remove Background',
                          style: const TextStyle(fontSize: 18, color: kCardColor, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE35336),
                          shape: RoundedRectangleBorder(borderRadius: kButtonBorderRadius),
                          elevation: 5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () {
                        // Skip remove BG
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ColorPickerScreen(
                              originalImageBytes: widget.originalImageBytes,
                              processedImageBytes: widget.originalImageBytes, // Use original since skipped
                            ),
                          ),
                        );
                      },
                      child: const Text('Skip & Continue', style: TextStyle(color: Colors.grey, fontSize: 16)),
                    )
                  ] else ...[
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ColorPickerScreen(
                                originalImageBytes: widget.originalImageBytes,
                                processedImageBytes: _processedImageBytes,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.arrow_forward, color: Colors.white),
                        label: const Text('Choose Color', style: TextStyle(fontSize: 18, color: kCardColor, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE35336),
                          shape: RoundedRectangleBorder(borderRadius: kButtonBorderRadius),
                          elevation: 5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
