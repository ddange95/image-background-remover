import 'package:flutter/material.dart';
import 'dart:io';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import '../utils/constants.dart';

class FinalResultScreen extends StatefulWidget {
  final Uint8List originalImageBytes;
  final Uint8List? processedImageBytes;
  final Color selectedColor;
  final Uint8List? selectedBackgroundImageBytes;
  final Offset position;
  final double scale;

  const FinalResultScreen({
    super.key,
    required this.originalImageBytes,
    this.processedImageBytes,
    required this.selectedColor,
    this.selectedBackgroundImageBytes,
    required this.position,
    required this.scale,
  });

  @override
  State<FinalResultScreen> createState() => _FinalResultScreenState();
}

class _FinalResultScreenState extends State<FinalResultScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isLoading = false;
  bool _showOriginal = false;

  Future<void> _saveImage() async {
    debugPrint("Save button clicked");
    setState(() {
      _isLoading = true;
    });

    try {
      if (kIsWeb) {
        _showSnackBar('Direct saving to gallery is not supported on Web.');
        return;
      }
      final Uint8List? imageBytes = await _screenshotController.capture();
      debugPrint("Image captured: ${imageBytes != null}");
      if (imageBytes != null) {
        try {
          bool hasAccess = await Gal.hasAccess();
          if (!hasAccess) {
            hasAccess = await Gal.requestAccess();
          }

          if (hasAccess) {
             final tempDir = await getTemporaryDirectory();
             final file = await File('${tempDir.path}/bg_changed_${DateTime.now().millisecondsSinceEpoch}.png').create();
             await file.writeAsBytes(imageBytes);
             await Gal.putImage(file.path);
             _showSuccessDialog('Your photo has been saved to the gallery.');
          } else {
             _showSnackBar('Gallery access denied');
          }
        } catch (e) {
          // Fallback if Gal fails (e.g., on Windows Desktop)
          final docDir = await getApplicationDocumentsDirectory();
          final file = await File('${docDir.path}/bg_changed_${DateTime.now().millisecondsSinceEpoch}.png').create();
          await file.writeAsBytes(imageBytes);
          _showSuccessDialog('Photo saved to Documents');
        }
      }
    } catch (e) {
      _showSnackBar('Error saving image: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _shareImage() async {
    debugPrint("Share button clicked");
    setState(() {
      _isLoading = true;
    });

    try {
      final Uint8List? imageBytes = await _screenshotController.capture();
      if (imageBytes != null) {
        final tempDir = await getTemporaryDirectory();
        final file = await File('${tempDir.path}/shared_image_${DateTime.now().millisecondsSinceEpoch}.png').create();
        await file.writeAsBytes(imageBytes);
        
        await Share.shareXFiles(
          [XFile(file.path)], 
          text: 'Check out my new photo created with BG Magic Pro!'
        );
      }
    } catch (e) {
      _showSnackBar('Error sharing image: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 60),
            ),
            const SizedBox(height: 24),
            const Text(
              'Success! Saved.',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: const TextStyle(fontSize: 16, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE35336),
                  shape: RoundedRectangleBorder(borderRadius: kButtonBorderRadius),
                  elevation: 0,
                ),
                child: const Text('OK', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Final Result', style: TextStyle(color: kCardColor, fontWeight: FontWeight.bold)),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: kPrimaryGradient)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(gradient: kBackgroundGradient),
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 0.8,
                        child: Container(
                          decoration: BoxDecoration(
                            color: kCardColor,
                            borderRadius: kDefaultBorderRadius,
                            boxShadow: kCardShadow,
                          ),
                          child: ClipRRect(
                            borderRadius: kDefaultBorderRadius,
                            child: _showOriginal
                                ? Image.memory(widget.originalImageBytes, fit: BoxFit.contain)
                                : Screenshot(
                                    controller: _screenshotController,
                                    child: Stack(
                                      children: [
                                        Container(
                                          color: widget.selectedBackgroundImageBytes == null ? widget.selectedColor : null,
                                          decoration: widget.selectedBackgroundImageBytes != null
                                              ? BoxDecoration(
                                                  image: DecorationImage(
                                                    image: MemoryImage(widget.selectedBackgroundImageBytes!),
                                                    fit: BoxFit.cover,
                                                  ),
                                                )
                                              : null,
                                          width: double.infinity,
                                          height: double.infinity,
                                        ),
                                        Positioned(
                                          left: widget.position.dx,
                                          top: widget.position.dy,
                                          child: Transform.scale(
                                            scale: widget.scale,
                                            child: Image.memory(
                                              widget.processedImageBytes ?? widget.originalImageBytes,
                                              width: 250,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: kCardColor,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Before', style: TextStyle(fontWeight: FontWeight.bold)),
                          Switch(
                            value: !_showOriginal,
                            activeColor: const Color(0xFFE35336),
                            onChanged: (val) {
                              setState(() {
                                _showOriginal = !val;
                              });
                            },
                          ),
                          const Text('After', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE35336))),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 55,
                              child: OutlinedButton.icon(
                                onPressed: _shareImage,
                                icon: const Icon(Icons.share, color: Color(0xFFE35336)),
                                label: const Text('Share', style: TextStyle(fontSize: 18, color: Color(0xFFE35336), fontWeight: FontWeight.bold)),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFE35336), width: 2),
                                  shape: RoundedRectangleBorder(borderRadius: kButtonBorderRadius),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SizedBox(
                              height: 55,
                              child: ElevatedButton.icon(
                                onPressed: _saveImage,
                                icon: const Icon(Icons.download, color: Colors.white),
                                label: const Text('Save', style: TextStyle(fontSize: 18, color: kCardColor, fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE35336),
                                  shape: RoundedRectangleBorder(borderRadius: kButtonBorderRadius),
                                  elevation: 5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: const Center(
                child: CircularProgressIndicator(color: Color(0xFFE35336)),
              ),
            ),
        ],
      ),
    );
  }
}
