import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:lottie/lottie.dart';

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  runApp(MedScanApp());
}

// -------------------- Localization Map --------------------
Map<String, Map<String, String>> langTexts = {
  'English': {
    'app_title': 'MedScan AI',
    'detect_text': 'Detect diseases early with AI',
    'select_language': 'Select Language',
    'start_scan': 'Start Scan',
    'view_last_result': 'View Last Result',
    'capture': 'Capture',
    'retake': 'Retake',
    'analyze': 'Analyze',
    'analysis_result': 'Analysis Result',
    'confidence': 'Confidence',
    'save_records': 'Save to Records',
    'back_home': 'Back to Home',
    'note': 'Note: Prototype only. Use real ML models for diagnostics.',
    'eye': 'Eye',
    'skin': 'Skin',
    'nail': 'Nail',
  },
  'Telugu': {
    'app_title': 'మెడ్‌స్కాన్ AI',
    'detect_text': 'AI తో వ్యాధులను ప్రారంభంలో గుర్తించండి',
    'select_language': 'భాషను ఎంచుకోండి',
    'start_scan': 'స్కాన్ ప్రారంభించండి',
    'view_last_result': 'చివరి ఫలితాన్ని చూడండి',
    'capture': 'పిక్ చేయండి',
    'retake': 'మళ్లీ పిక్ చేయండి',
    'analyze': 'విశ్లేషించండి',
    'analysis_result': 'విశ్లేషణ ఫలితం',
    'confidence': 'విశ్వాసం',
    'save_records': 'రికార్డ్స్‌లో సేవ్ చేయండి',
    'back_home': 'హోమ్‌కు తిరిగి వెళ్ళండి',
    'note': 'గమనిక: ఇది ప్రోటోటైప్ మాత్రమే. నిజమైన ML మోడల్స్ ఉపయోగించండి.',
    'eye': 'కళ్ళు',
    'skin': 'చర్మం',
    'nail': 'నఖం',
  },
  'Hindi': {
    'app_title': 'मेडस्कैन AI',
    'detect_text': 'AI के साथ रोगों का जल्दी पता लगाएँ',
    'select_language': 'भाषा चुनें',
    'start_scan': 'स्कैन शुरू करें',
    'view_last_result': 'अंतिम परिणाम देखें',
    'capture': 'कैप्चर',
    'retake': 'फिर से कैप्चर करें',
    'analyze': 'विश्लेषण करें',
    'analysis_result': 'विश्लेषण परिणाम',
    'confidence': 'विश्वास',
    'save_records': 'रिकॉर्ड में सहेजें',
    'back_home': 'होम पर वापस जाएँ',
    'note': 'नोट: केवल प्रोटोटाइप। वास्तविक ML मॉडल का उपयोग करें।',
    'eye': 'आंख',
    'skin': 'त्वचा',
    'nail': 'नाखून',
  },
  'Tamil': {
    'app_title': 'மெட்ஸ்கேன் AI',
    'detect_text': 'AI மூலம் நோய்களை முன்னதாக கண்டறியவும்',
    'select_language': 'மொழியை தேர்வு செய்க',
    'start_scan': 'ஸ்கேன் தொடங்கு',
    'view_last_result': 'கடந்த முடிவை காண்க',
    'capture': 'பிடி',
    'retake': 'மீண்டும் பிடி',
    'analyze': '분석',
    'analysis_result': '분석결과',
    'confidence': 'நம்பிக்கை',
    'save_records': 'பதிவுகளில் சேமி',
    'back_home': 'மீண்டும் ஹோமுக்கு',
    'note': 'குறிப்பு: இது ஒரு புரோட்டோடைப் மட்டுமே. உண்மையான ML மாதிரிகளை பயன்படுத்தவும்.',
    'eye': 'கண்',
    'skin': 'தோல்',
    'nail': 'நகங்கள்',
  }
};

// -------------------- Main App --------------------
class MedScanApp extends StatefulWidget {
  @override
  _MedScanAppState createState() => _MedScanAppState();
}

class _MedScanAppState extends State<MedScanApp> {
  String _language = 'English';

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('language') ?? 'English';
    setState(() => _language = savedLang);
  }

  void _setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    setState(() => _language = lang);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: langTexts[_language]!['app_title']!,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blueAccent,
          elevation: 0,
          titleTextStyle:
          TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      home: HomeScreen(language: _language, setLanguage: _setLanguage),
      routes: {
        '/capture': (context) => CaptureScreen(language: _language),
        '/result': (context) => ResultScreen(language: _language),
      },
    );
  }
}

// -------------------- Home Screen --------------------
class HomeScreen extends StatefulWidget {
  final String language;
  final Function(String) setLanguage;
  HomeScreen({required this.language, required this.setLanguage});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late String _selectedLang;
  final List<String> _languages = ['Telugu', 'Hindi', 'Tamil', 'English'];

  @override
  void initState() {
    super.initState();
    _selectedLang = widget.language;
  }

  @override
  Widget build(BuildContext context) {
    final texts = langTexts[_selectedLang]!;

    return Scaffold(
      appBar: AppBar(title: Text(texts['app_title']!)),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(height: 20),
            Center(
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.blue.shade100,
                child: Icon(Icons.health_and_safety, size: 64, color: Colors.blueAccent),
              ),
            ),
            SizedBox(height: 16),
            Center(
              child: Text(
                texts['detect_text']!,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 24),
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(texts['select_language']!,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: _languages.map((lang) {
                      return ChoiceChip(
                        label: Text(lang),
                        selected: _selectedLang == lang,
                        selectedColor: Colors.blueAccent,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _selectedLang = lang);
                            widget.setLanguage(lang);
                          }
                        },
                      );
                    }).toList(),
                  ),
                ]),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              icon: Icon(Icons.camera_alt),
              label: Text(texts['start_scan']!),
              style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14), backgroundColor: Colors.blueAccent),
              onPressed: () {
                Navigator.pushNamed(context, '/capture');
              },
            ),
            SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.blueAccent),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(texts['view_last_result']!),
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                final resultText = prefs.getString('last_result') ?? 'No previous result found.';
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(texts['view_last_result']!),
                    content: Text(resultText),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: Text('OK'))
                    ],
                  ),
                );
              },
            ),
            SizedBox(height: 20),
            Lottie.asset('assets/animations/scan_animation.json', height: 150),
          ]),
        ),
      ),
    );
  }
}

// -------------------- Capture Screen --------------------
// -------------------- Capture Screen --------------------
class CaptureScreen extends StatefulWidget {
  final String language;
  CaptureScreen({required this.language});

  @override
  _CaptureScreenState createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  CameraController? controller;
  bool _isInitialized = false;
  XFile? _capturedImage;
  String _captureType = 'Eye';
  bool _analyzing = false;
  int _cameraIndex = 0;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    if (!await Permission.camera.request().isGranted) return;
    if (cameras.isEmpty) return;

    controller =
        CameraController(cameras[_cameraIndex], ResolutionPreset.medium, enableAudio: false);
    await controller!.initialize();
    if (!mounted) return;
    setState(() => _isInitialized = true);
  }

  Future<void> _switchCamera() async {
    if (cameras.length < 2) return;
    setState(() {
      _cameraIndex = (_cameraIndex + 1) % cameras.length;
      _isInitialized = false;
    });
    await _initCamera();
  }

  Future<void> _takePicture() async {
    if (controller == null || !controller!.value.isInitialized) return;
    _capturedImage = await controller!.takePicture();
    setState(() {});
  }

  Future<void> _analyze() async {
    if (_capturedImage == null) return;
    setState(() => _analyzing = true);
    await Future.delayed(Duration(seconds: 2));

    final res = _fakeModelPredict(File(_capturedImage!.path), _captureType);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_result', res['message']);

    setState(() => _analyzing = false);

    Navigator.pushReplacementNamed(context, '/result', arguments: {
      'result': res['message'],
      'confidence': res['confidence'],
      'image_path': _capturedImage!.path,
      'type': _captureType,
      'language': widget.language,
    });
  }

  Map<String, dynamic> _fakeModelPredict(File image, String type) {
    final rnd = Random();
    final detected = rnd.nextDouble() < 0.4;
    String message;
    double confidence = (0.6 + rnd.nextDouble() * 0.4);
    if (detected) {
      if (type == 'Eye')
        message = 'Signs of anemia detected. Please consult a doctor.';
      else if (type == 'Skin')
        message = 'Skin irregularity detected. Consider seeing a dermatologist.';
      else
        message = 'Possible nutrient deficiency detected. Recommend medical checkup.';
    } else {
      message = 'No obvious signs detected. Continue regular checkups.';
      confidence = (0.7 + rnd.nextDouble() * 0.3);
    }
    return {'message': message, 'confidence': (confidence * 100).round() / 100};
  }

  @override
  Widget build(BuildContext context) {
    final texts = langTexts[widget.language]!;

    return Scaffold(
      appBar: AppBar(
        title: Text('${texts['start_scan']} - $_captureType'),
        actions: [IconButton(icon: Icon(Icons.cameraswitch), onPressed: _switchCamera)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['Eye', 'Skin', 'Nail'].map((t) {
              return ElevatedButton(
                onPressed: () => setState(() => _captureType = t),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _captureType == t ? Colors.blueAccent : Colors.grey[300],
                  foregroundColor: _captureType == t ? Colors.white : Colors.black,
                ),
                child: Text(texts[t.toLowerCase()]!),
              );
            }).toList(),
          ),
          SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: _isInitialized
                          ? _capturedImage == null
                          ? CameraPreview(controller!)
                          : Image.file(File(_capturedImage!.path), fit: BoxFit.cover)
                          : Center(child: CircularProgressIndicator()),
                    ),
                    if (_analyzing)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black45,
                          child: Center(
                            child: Lottie.asset(
                              'assets/animations/scan_animation.json',
                              width: 150,
                              height: 150,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: Icon(Icons.camera),
                  label: Text(_capturedImage == null ? texts['capture']! : texts['retake']!),
                  onPressed: _takePicture,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _capturedImage != null && !_analyzing ? _analyze : null,
                  child: _analyzing
                      ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                      : Text(texts['analyze']!),
                ),
              ),
            ],
          ),
        ]),
      ),
    );
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }
}

// -------------------- Result Screen --------------------
class ResultScreen extends StatelessWidget {
  final String language;
  ResultScreen({required this.language});

  @override
  Widget build(BuildContext context) {
    final texts = langTexts[language]!;
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final result = args?['result'] ?? 'No result';
    final confidence = args?['confidence'] ?? 0.0;
    final imagePath = args?['image_path'];
    final type = args?['type'] ?? 'Eye';

    return Scaffold(
      appBar: AppBar(title: Text(texts['analysis_result']!)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (imagePath != null)
            ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(imagePath), height: 220, fit: BoxFit.cover)),
          SizedBox(height: 12),
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(children: [
                Icon(Icons.search, size: 36, color: Colors.blueAccent),
                SizedBox(width: 12),
                Expanded(child: Text(result, style: TextStyle(fontSize: 16))),
              ]),
            ),
          ),
          SizedBox(height: 12),
          Text('${texts['confidence']}: ${(confidence * 100).toStringAsFixed(1)}%',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          SizedBox(height: 12),
          ElevatedButton(
            child: Text(texts['save_records']!),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              final saved = prefs.getStringList('records') ?? [];
              saved.add('${DateTime.now().toIso8601String()} | $type | $result');
              await prefs.setStringList('records', saved);
            },
          ),
          OutlinedButton(
            child: Text(texts['back_home']!),
            onPressed: () => Navigator.popUntil(context, ModalRoute.withName('/')),
          ),
          Spacer(),
          Text(texts['note']!, style: TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
      ),
    );
  }
}
