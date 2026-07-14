import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/constants.dart';
import 'final_result_screen.dart';

class ColorPickerScreen extends StatefulWidget {
  final Uint8List originalImageBytes;
  final Uint8List? processedImageBytes;

  const ColorPickerScreen({super.key, required this.originalImageBytes, this.processedImageBytes});

  @override
  State<ColorPickerScreen> createState() => _ColorPickerScreenState();
}

class _ColorPickerScreenState extends State<ColorPickerScreen> {
  Color _selectedColor = Colors.transparent;
  Uint8List? _selectedBackgroundImageBytes;

  Offset _position = const Offset(100, 100);
  double _scale = 1.0;
  double _baseScale = 1.0;
  bool _isInitialized = false;

  final List<Color> _colors = [
    Colors.transparent,
    Colors.white,
    Colors.black,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.pinkAccent,
    Colors.purple,
    Colors.pink,
    Colors.teal,
    Colors.brown,
  ];

  Future<void> _pickBackgroundImage() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _selectedBackgroundImageBytes = bytes;
          _selectedColor = Colors.transparent;
        });
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Color', style: TextStyle(color: kCardColor, fontWeight: FontWeight.bold)),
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
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 0.8,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (!_isInitialized) {
                          _position = Offset(constraints.maxWidth / 2 - 125, constraints.maxHeight / 2 - 125);
                          _isInitialized = true;
                        }
                        return Container(
                          decoration: BoxDecoration(
                            color: kCardColor,
                            borderRadius: kDefaultBorderRadius,
                            boxShadow: kCardShadow,
                          ),
                          child: ClipRRect(
                            borderRadius: kDefaultBorderRadius,
                            child: Stack(
                              children: [
                                // Background
                                Positioned.fill(
                                  child: Container(
                                    color: _selectedBackgroundImageBytes == null ? _selectedColor : null,
                                    decoration: _selectedBackgroundImageBytes != null
                                        ? BoxDecoration(
                                            image: DecorationImage(
                                              image: MemoryImage(_selectedBackgroundImageBytes!),
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                                Positioned(
                                  left: _position.dx,
                                  top: _position.dy,
                                  child: GestureDetector(
                                    onScaleStart: (details) {
                                      _baseScale = _scale;
                                    },
                                    onScaleUpdate: (details) {
                                      setState(() {
                                        _scale = (_baseScale * details.scale).clamp(0.1, 10.0);
                                        _position += details.focalPointDelta;
                                      });
                                    },
                                    child: Transform.scale(
                                      scale: _scale,
                                      child: Image.memory(
                                        widget.processedImageBytes ?? widget.originalImageBytes,
                                        width: 250,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              Color tempColor = _selectedColor == Colors.transparent ? Colors.white : _selectedColor;
                              return AlertDialog(
                                title: const Text('Pick a custom color'),
                                content: SingleChildScrollView(
                                  child: ColorPicker(
                                    pickerColor: tempColor,
                                    onColorChanged: (color) => tempColor = color,
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    child: const Text('Got it'),
                                    onPressed: () {
                                      setState(() {
                                        _selectedColor = tempColor;
                                        _selectedBackgroundImageBytes = null;
                                      });
                                      Navigator.of(context).pop();
                                    },
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        icon: const Icon(Icons.color_lens, size: 18),
                        label: const Text('Custom Color'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: const Color(0xFFE35336), backgroundColor: const Color(0xFFE35336).withValues(alpha: 0.1),
                          shape: RoundedRectangleBorder(borderRadius: kButtonBorderRadius),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _pickBackgroundImage,
                        icon: const Icon(Icons.image, size: 18),
                        label: const Text('Custom Image'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: const Color(0xFFE35336), backgroundColor: const Color(0xFFE35336).withValues(alpha: 0.1),
                          shape: RoundedRectangleBorder(borderRadius: kButtonBorderRadius),
                        ),
                      ), 
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _colors.length,
                      itemBuilder: (context, index) {
                        final color = _colors[index];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedColor = color;
                              _selectedBackgroundImageBytes = null;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6.0),
                            width: 45,
                            height: 45,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _selectedColor == color ? const Color(0xFFE35336) : Colors.grey.shade300,
                                width: _selectedColor == color ? 3.0 : 1.0,
                              ),
                              boxShadow: [
                                if (_selectedColor == color)
                                  BoxShadow(color: const Color(0xFFE35336).withValues(alpha: 0.4), blurRadius: 8, spreadRadius: 1)
                              ],
                            ),
                            child: color == Colors.transparent
                                ? const Icon(Icons.format_color_reset, size: 28, color: Color(0xFFE35336))
                                : null,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FinalResultScreen(
                              originalImageBytes: widget.originalImageBytes,
                              processedImageBytes: widget.processedImageBytes,
                              selectedColor: _selectedColor,
                              selectedBackgroundImageBytes: _selectedBackgroundImageBytes,
                              position: _position,
                              scale: _scale,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle, color: Colors.white),
                      label: const Text('Apply Background', style: TextStyle(fontSize: 18, color: kCardColor, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE35336),
                        shape: RoundedRectangleBorder(borderRadius: kButtonBorderRadius),
                        elevation: 5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
