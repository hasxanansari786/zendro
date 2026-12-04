import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZendroUltraApp());
}

class ZendroUltraApp extends StatelessWidget {
  const ZendroUltraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zendro AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF060911),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00F5D4),
          secondary: Color(0xFF3A86FF),
          surface: Color(0xFF0E1525),
        ),
        useMaterial3: true,
      ),
      home: const ZendroCommandDeck(),
    );
  }
}

class ZendroCommandDeck extends StatefulWidget {
  const ZendroCommandDeck({super.key});

  @override
  State<ZendroCommandDeck> createState() => _ZendroCommandDeckState();
}

class _ZendroCommandDeckState extends State<ZendroCommandDeck> {
  static const MethodChannel _nativeChannel = MethodChannel('com.zendro.ai/actions');

  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _commandController = TextEditingController();
  final TextEditingController _homeRefController = TextEditingController();
  final TextEditingController _factoryRefController = TextEditingController();

  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();
  final ImagePicker _picker = ImagePicker();

  String _status = 'Hello Zendro active mode tayar — bolain ya command dain.';
  String _output = 'Yahan Zendro ka jawab, action result, ya FESCO bill report aayegi.';
  File? _capturedPhoto;
  bool _isListening = false;
  bool _isBusy = false;
  bool _wakeActive = false;

  @override
  void initState() {
    super.initState();
    _initVoice();
  }

  Future<void> _initVoice() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.48);
    await _tts.setPitch(1.02);
    await _stt.initialize();
  }

  Future<void> _speak(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    await _tts.stop();
    await _tts.speak(clean);
  }

  Future<void> _helloZendro() async {
    setState(() {
      _wakeActive = true;
      _status = 'Hello Zendro active — main sun raha hoon.';
    });
    await _speak('Hello Hassan Ansari, main tayar hoon. Bataiye kya kaam karna hai?');
  }

  Future<void> _toggleMicListen() async {
    if (_isListening) {
      await _stt.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    final available = await _stt.initialize();
    if (!available) {
      setState(() => _status = 'Microphone permission ya speech service check karain.');
      return;
    }

    setState(() {
      _isListening = true;
      _status = 'Mic on hai — bolain...';
    });

    await _stt.listen(
      onResult: (result) {
        final spoken = result.recognizedWords.trim();
        if (spoken.isEmpty) return;
        setState(() {
          _commandController.text = spoken;
        });
        if (result.finalResult) {
          setState(() => _isListening = false);
          _handleCommand(spoken);
        }
      },
    );
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo == null) {
        setState(() => _status = 'Camera cancel kar diya gaya.');
        return;
      }
      setState(() {
        _capturedPhoto = File(photo.path);
        _status = 'Photo capture ho gayi.';
        _output = 'Photo saved: ${photo.path}';
      });
      await _speak('Hassan, photo capture ho gayi hai.');
    } catch (e) {
      setState(() => _status = 'Camera error: $e');
    }
  }

  Future<void> _openPackage(String pkg, String label) async {
    try {
      await _nativeChannel.invokeMethod('openApp', {'packageName': pkg});
      setState(() {
        _status = '$label open kar diya gaya.';
        _output = '$label ($pkg) launch ho gayi.';
      });
      await _speak('$label open kar diya gaya hai.');
    } catch (e) {
      setState(() => _status = '$label open nahi ho saki: $e');
    }
  }

  Future<void> _dialNumber(String number) async {
    final cleanNum = number.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanNum.isEmpty) {
      setState(() => _status = 'Call ke liye number likhain.');
      return;
    }
    try {
      await _nativeChannel.invokeMethod('makeCall', {'number': cleanNum});
      setState(() {
        _status = 'Dialer open: $cleanNum';
        _output = 'Number $cleanNum ke liye call screen open kar di gayi hai.';
      });
      await _speak('Hassan, $cleanNum ke liye call screen khol di gayi hai.');
    } catch (e) {
      setState(() => _status = 'Call error: $e');
    }
  }

  Future<void> _checkFescoBill() async {
    final homeRef = _homeRefController.text.trim();
    final factoryRef = _factoryRefController.text.trim();

    if (homeRef.isEmpty && factoryRef.isEmpty) {
      setState(() {
        _status = 'Ghar ya factory ka FESCO reference number daalain.';
        _output = 'FESCO bill check karne ke liye Home Ref ya Factory Ref enter karain.';
      });
      await _speak('Hassan, FESCO bill check karne ke liye reference number daalain.');
      return;
    }

    try {
      await _nativeChannel.invokeMethod('openUrl', {'url': 'https://bill.pitc.com.pk/fescobill'});
    } catch (_) {}

    final msg =
        'Hassan, FESCO bill portal khol diya gaya hai. Ghar reference ${homeRef.isEmpty ? "na darj" : homeRef} aur Factory reference ${factoryRef.isEmpty ? "na darj" : factoryRef} ki detail portal par verify karain.';
    setState(() {
      _status = 'FESCO bill lookup trigger ho gaya.';
      _output = msg;
    });
    await _speak(msg);
  }

  Future<void> _handleCommand(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty) return;

    final lower = text.toLowerCase();

    if (lower.contains('hello zendro') || lower.contains('hi zendro')) {
      await _helloZendro();
      return;
    }
    if (lower.contains('camera') || lower.contains('pic') || lower.contains('photo')) {
      await _takePhoto();
      return;
    }
    if (lower.contains('youtube')) {
      await _openPackage('com.google.android.youtube', 'YouTube');
      return;
    }
    if (lower.contains('play store') || lower.contains('playstore')) {
      await _openPackage('com.android.vending', 'Play Store');
      return;
    }
    if (lower.contains('whatsapp')) {
      await _openPackage('com.whatsapp', 'WhatsApp');
      return;
    }
    if (lower.contains('tiktok')) {
      await _openPackage('com.zhiliaoapp.musically', 'TikTok');
      return;
    }
    if (lower.contains('fesco') || lower.contains('bill')) {
      await _checkFescoBill();
      return;
    }
    if (lower.contains('call')) {
      final match = RegExp(r'(\+?\d[\d\s-]{6,})').firstMatch(text);
      if (match != null) {
        await _dialNumber(match.group(1)!);
        return;
      }
    }

    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) {
      setState(() => _status = 'AI sawal ke jawab ke liye Gemini API Key daalain.');
      return;
    }

    setState(() {
      _isBusy = true;
      _status = 'Zendro jawab tayar kar raha hai...';
    });

    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
      );
      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'systemInstruction': {
            'parts': [
              {
                'text':
                    'You are Zendro, an intelligent assistant for Muhammad Hassan. Answer clearly, accurately, and naturally in the user language across business, history, science, tech, and daily life.'
              }
            ]
          },
          'contents': [
            {
              'parts': [
                {'text': text}
              ]
            }
          ]
        }),
      );

      if (resp.statusCode == 200) {
        final jsonMap = jsonDecode(resp.body) as Map<String, dynamic>;
        final candidates = jsonMap['candidates'] as List<dynamic>? ?? [];
        String reply = 'Koi jawab nahi mila.';
        if (candidates.isNotEmpty) {
          final parts = ((candidates.first['content'] as Map<String, dynamic>?)?['parts'] as List<dynamic>?) ?? [];
          if (parts.isNotEmpty) {
            reply = (parts.first['text'] as String?)?.trim() ?? reply;
          }
        }
        if (mounted) {
          setState(() {
            _output = reply;
            _status = 'Mukammal: jawab bol kar sunaya ja raha hai.';
            _isBusy = false;
          });
        }
        await _speak(reply);
      } else {
        if (mounted) {
          setState(() {
            _status = 'API error ${resp.statusCode}: Key check karain.';
            _isBusy = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _status = 'Network error: $e';
          _isBusy = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _commandController.dispose();
    _homeRefController.dispose();
    _factoryRefController.dispose();
    _tts.stop();
    _stt.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ZENDRO // NEURAL OS'),
        actions: [
          IconButton(
            tooltip: 'Accessibility Settings',
            icon: const Icon(Icons.accessibility_new),
            onPressed: () async {
              try {
                await _nativeChannel.invokeMethod('openAccessibilitySettings');
              } catch (_) {}
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF0E1B33), Color(0xFF132A4A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: _wakeActive ? const Color(0xFF00F5D4) : const Color(0xFF3A86FF).withOpacity(0.5),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00F5D4).withOpacity(_wakeActive ? 0.25 : 0.08),
                    blurRadius: 20,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _helloZendro,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00F5D4), Color(0xFF3A86FF)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00F5D4).withOpacity(0.45),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.graphic_eq, size: 44, color: Colors.black),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'HELLO ZENDRO',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                  const SizedBox(height: 4),
                  Text(_status, textAlign: TextAlign.center),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _toggleMicListen,
                    icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
                    label: Text(_isListening ? 'Sun Raha Hai...' : 'Bolain (Mic)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _takePhoto,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera / Pic'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.play_circle, size: 18),
                  label: const Text('YouTube'),
                  onPressed: () => _openPackage('com.google.android.youtube', 'YouTube'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.shop, size: 18),
                  label: const Text('Play Store'),
                  onPressed: () => _openPackage('com.android.vending', 'Play Store'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.chat, size: 18),
                  label: const Text('WhatsApp'),
                  onPressed: () => _openPackage('com.whatsapp', 'WhatsApp'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.music_note, size: 18),
                  label: const Text('TikTok'),
                  onPressed: () => _openPackage('com.zhiliaoapp.musically', 'TikTok'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.bolt, size: 18),
                  label: const Text('FESCO Bill'),
                  onPressed: _checkFescoBill,
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _apiKeyController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Gemini API Key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _homeRefController,
                    decoration: const InputDecoration(
                      labelText: 'Ghar FESCO Ref',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _factoryRefController,
                    decoration: const InputDecoration(
                      labelText: 'Factory FESCO Ref',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _commandController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Command ya sawal (maslan: call 0300..., open youtube, ya koi sawal)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _isBusy ? null : () => _handleCommand(_commandController.text),
              child: Text(_isBusy ? 'Processing...' : 'Execute Zendro'),
            ),
            if (_capturedPhoto != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_capturedPhoto!, height: 180, fit: BoxFit.cover),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1525),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white24),
              ),
              child: SelectableText(_output),
            ),
          ],
        ),
      ),
    );
  }
}
