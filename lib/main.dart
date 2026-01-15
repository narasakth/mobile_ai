import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_tflite/flutter_tflite.dart';
import 'dart:developer' as dev;

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    ));

// ============================================
// HOME PAGE - Navigation to both features
// ============================================
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Vision Lab 🧠'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.psychology,
              size: 100,
              color: Colors.deepPurple,
            ),
            const SizedBox(height: 20),
            const Text(
              'Choose AI Feature',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            
            // Object Detector Button
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AIObjectDetector(),
                  ),
                );
              },
              icon: const Icon(Icons.image_search, size: 28),
              label: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Object Detector\n(MobileNet)',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                minimumSize: const Size(250, 80),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Rock-Paper-Scissors Button
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RockPaperScissorsDetector(),
                  ),
                );
              },
              icon: const Icon(Icons.sports_esports, size: 28),
              label: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'เป่ายิ้งฉุบ\n(Rock-Paper-Scissors)',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                minimumSize: const Size(250, 80),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// AI OBJECT DETECTOR (Original MobileNet)
// ============================================
class AIObjectDetector extends StatefulWidget {
  const AIObjectDetector({super.key});

  @override
  State<AIObjectDetector> createState() => _AIObjectDetectorState();
}

class _AIObjectDetectorState extends State<AIObjectDetector> {
  File? _image;
  List? _outputs;
  final _picker = ImagePicker();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loading = true;
    loadModel().then((value) {
      setState(() {
        _loading = false;
      });
    });
  }

  Future<void> loadModel() async {
    try {
      String? res = await Tflite.loadModel(
        model: "assets/mobilenet.tflite",
        labels: "assets/labels.txt",
      );
      dev.log("Model Loaded: $res");
    } catch (e) {
      dev.log("Error loading model: $e");
    }
  }

  @override
  void dispose() {
    Tflite.close();
    super.dispose();
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image == null) return;

      setState(() {
        _loading = true;
        _image = File(image.path);
      });

      await classifyImage(_image!);
    } catch (e) {
      dev.log("Error picking image: $e");
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> classifyImage(File image) async {
    try {
      var output = await Tflite.runModelOnImage(
        path: image.path,
        numResults: 3,
        threshold: 0.01,
        imageMean: 127.5,
        imageStd: 127.5,
      );

      setState(() {
        _loading = false;
        _outputs = output;
      });
    } catch (e) {
      dev.log("Error running model: $e");
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Object Detector 🧠'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    _image == null
                        ? Container(
                            height: 300,
                            width: 300,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.image,
                              size: 100,
                              color: Colors.grey,
                            ),
                          )
                        : Container(
                            height: 300,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.file(_image!, fit: BoxFit.cover),
                          ),
                    const SizedBox(height: 20),
                    _outputs != null && _outputs!.isNotEmpty
                        ? _buildResultsCard()
                        : const Text("เลือกรูปภาพเพื่อวิเคราะห์"),
                    const SizedBox(height: 20),
                    _buildButtons(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildResultsCard() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "${_outputs![0]["label"]}".replaceAll(RegExp(r'[0-9]'), ''),
              style: const TextStyle(
                color: Colors.deepPurple,
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "${(_outputs![0]["confidence"] * 100).toStringAsFixed(1)}%",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const Text(
              "Other Possibilities:",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            ...List.generate(
              _outputs!.length > 1 ? _outputs!.length - 1 : 0,
              (index) {
                final result = _outputs![index + 1];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "${result["label"]}".replaceAll(RegExp(r'[0-9]'), ''),
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "${(result["confidence"] * 100).toStringAsFixed(1)}%",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FloatingActionButton(
          heroTag: "camera1",
          onPressed: () => pickImage(ImageSource.camera),
          tooltip: 'Camera',
          backgroundColor: Colors.deepPurple,
          child: const Icon(Icons.camera, color: Colors.white),
        ),
        const SizedBox(width: 20),
        FloatingActionButton(
          heroTag: "gallery1",
          onPressed: () => pickImage(ImageSource.gallery),
          tooltip: 'Gallery',
          backgroundColor: Colors.deepPurple,
          child: const Icon(Icons.photo, color: Colors.white),
        ),
      ],
    );
  }
}

// ============================================
// ROCK-PAPER-SCISSORS DETECTOR
// Engineering Challenge 5.1
// ============================================
class RockPaperScissorsDetector extends StatefulWidget {
  const RockPaperScissorsDetector({super.key});

  @override
  State<RockPaperScissorsDetector> createState() =>
      _RockPaperScissorsDetectorState();
}

class _RockPaperScissorsDetectorState extends State<RockPaperScissorsDetector> {
  File? _image;
  List? _outputs;
  final _picker = ImagePicker();
  bool _loading = false;

  // Emoji mapping for results
  final Map<String, String> _emojis = {
    'scissors': '✌️',
    'hammer': '✊',
    'rock': '✊',
    'paper': '✋',
  };

  // Thai name mapping
  final Map<String, String> _thaiNames = {
    'scissors': 'กรรไกร',
    'hammer': 'ค้อน (หิน)',
    'rock': 'หิน',
    'paper': 'กระดาษ',
  };

  @override
  void initState() {
    super.initState();
    _loading = true;
    loadModel().then((value) {
      setState(() {
        _loading = false;
      });
    });
  }

  Future<void> loadModel() async {
    try {
      // Use custom trained Rock-Paper-Scissors model
      String? res = await Tflite.loadModel(
        model: "assets/model_unquant.tflite",
        labels: "assets/labels1.txt",
      );
      dev.log("RPS Model Loaded: $res");
    } catch (e) {
      dev.log("Error loading RPS model: $e");
    }
  }

  @override
  void dispose() {
    Tflite.close();
    super.dispose();
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image == null) return;

      setState(() {
        _loading = true;
        _image = File(image.path);
      });

      await classifyImage(_image!);
    } catch (e) {
      dev.log("Error picking image: $e");
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> classifyImage(File image) async {
    try {
      var output = await Tflite.runModelOnImage(
        path: image.path,
        numResults: 3,
        threshold: 0.01,
        imageMean: 127.5,  // For floating point model
        imageStd: 127.5,
      );

      setState(() {
        _loading = false;
        _outputs = output;
      });
    } catch (e) {
      dev.log("Error running RPS model: $e");
      setState(() {
        _loading = false;
      });
    }
  }

  String _getEmoji(String label) {
    final cleanLabel = label.replaceAll(RegExp(r'[0-9]'), '').trim().toLowerCase();
    return _emojis[cleanLabel] ?? '❓';
  }

  String _getThaiName(String label) {
    final cleanLabel = label.replaceAll(RegExp(r'[0-9]'), '').trim().toLowerCase();
    return _thaiNames[cleanLabel] ?? cleanLabel;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('เป่ายิ้งฉุบ ✌️✊✋'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : SingleChildScrollView(
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    
                    // Image Display
                    _image == null
                        ? Container(
                            height: 300,
                            width: 300,
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.orange.shade200,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  '✌️ ✊ ✋',
                                  style: TextStyle(fontSize: 48),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'ถ่ายรูปมือของคุณ',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.orange.shade700,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Container(
                            height: 300,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.orange,
                                width: 3,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.file(_image!, fit: BoxFit.cover),
                          ),
                    
                    const SizedBox(height: 24),
                    
                    // Result Display
                    _outputs != null && _outputs!.isNotEmpty
                        ? _buildRPSResultCard()
                        : Container(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              'ถ่ายรูปหรือเลือกรูปมือที่แสดง\nกรรไกร ค้อน หรือ กระดาษ',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                    
                    const SizedBox(height: 24),
                    
                    // Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FloatingActionButton.extended(
                          heroTag: "camera_rps",
                          onPressed: () => pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('กล้อง'),
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                        const SizedBox(width: 16),
                        FloatingActionButton.extended(
                          heroTag: "gallery_rps",
                          onPressed: () => pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library),
                          label: const Text('แกลเลอรี'),
                          backgroundColor: Colors.orange.shade700,
                          foregroundColor: Colors.white,
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildRPSResultCard() {
    final mainResult = _outputs![0];
    final label = mainResult["label"].toString();
    final confidence = mainResult["confidence"] as double;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.orange.shade400,
              Colors.deepOrange.shade400,
            ],
          ),
        ),
        child: Column(
          children: [
            // Main Result - Big Emoji
            Text(
              _getEmoji(label),
              style: const TextStyle(fontSize: 80),
            ),
            const SizedBox(height: 12),
            
            // Result Name
            Text(
              _getThaiName(label),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              label.replaceAll(RegExp(r'[0-9]'), '').trim(),
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 8),
            
            // Confidence
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'ความมั่นใจ: ${(confidence * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            
            // Other possibilities
            if (_outputs!.length > 1) ...[
              const SizedBox(height: 20),
              const Divider(color: Colors.white30),
              const SizedBox(height: 8),
              const Text(
                'ความเป็นไปได้อื่นๆ:',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 8),
              ...List.generate(
                _outputs!.length > 1 ? _outputs!.length - 1 : 0,
                (index) {
                  final result = _outputs![index + 1];
                  final resultLabel = result["label"].toString();
                  final resultConf = result["confidence"] as double;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _getEmoji(resultLabel),
                          style: const TextStyle(fontSize: 24),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getThaiName(resultLabel),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(resultConf * 100).toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}