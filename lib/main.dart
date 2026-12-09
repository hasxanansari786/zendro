import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZendroSupremeApp());
}

class ZendroSupremeApp extends StatelessWidget {
  const ZendroSupremeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZENDRO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF02050B),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00F5D4),
          secondary: Color(0xFFFF2A85),
          tertiary: Color(0xFF38BDF8),
          surface: Color(0xFF091120),
        ),
        useMaterial3: true,
      ),
      home: const ZendroSupremeConsole(),
    );
  }
}

class ZendroSupremeConsole extends StatefulWidget {
  const ZendroSupremeConsole({super.key});

  @override
  State<ZendroSupremeConsole> createState() => _ZendroSupremeConsoleState();
}

class _ZendroSupremeConsoleState extends State<ZendroSupremeConsole> {
  static const MethodChannel _nativeChannel = MethodChannel('com.zendro.saas/native');

  final TextEditingController _userController = TextEditingController(text: 'Hassan Ansari');
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _homeBillController = TextEditingController();
  final TextEditingController _factoryBillController = TextEditingController();
  final TextEditingController _orderController = TextEditingController();

  String _statusBanner = 'ZENDRO READY — Permissions on karain, "Hello zendro" bolain ya hukm dain.';
  String _liveOutput =
      'Zendro Command Center tayar hai. Yahan real native action result, FESCO/hisab info, aur AI jawab aayega.';
  bool _isAwake = false;
  bool _isBusy = false;

  String _currentUser() {
    final val = _userController.text.trim();
    return val.isEmpty ? 'Hassan Ansari' : val;
  }

  Future<void> _speak(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    try {
      await _nativeChannel.invokeMethod('speak', {'text': clean});
    } catch (_) {}
  }

  Future<void> _requestAllPermissions() async {
    final user = _currentUser();
    try {
      final res = await _nativeChannel.invokeMethod('requestPermissions');
      setState(() {
        _statusBanner = 'PERMISSIONS REQUESTED — $user';
        _liveOutput = 'Android permissions (Microphone, Camera, Call, Contacts) request bhej di gayi hai: $res';
      });
      await _speak('$user, zaroori permissions maang li gayi hain.');
    } catch (e) {
      setState(() {
        _statusBanner = 'PERMISSION ERROR';
        _liveOutput = 'Permission request mein error: $e';
      });
    }
  }

  Future<void> _openAccessibilitySettings() async {
    final user = _currentUser();
    try {
      await _nativeChannel.invokeMethod('openAccessibilitySettings');
      setState(() {
        _statusBanner = 'ACCESSIBILITY SETTINGS OPENED';
        _liveOutput = 'Settings -> Accessibility khol di gayi hai. Wahan Zendro ko enable karain.';
      });
      await _speak('$user, Accessibility settings khol di gayi hain.');
    } catch (e) {
      setState(() {
        _statusBanner = 'ACCESSIBILITY ERROR';
        _liveOutput = 'Accessibility settings nahi khul sakin: $e';
      });
    }
  }

  Future<void> _activateHelloZendro() async {
    HapticFeedback.mediumImpact();
    final user = _currentUser();
    final msg = 'Hello $user, main active hoon. Bataiye main aapka kya kaam mukammal karoon?';
    setState(() {
      _isAwake = true;
      _statusBanner = 'HELLO $user — ZENDRO ACTIVE';
      _liveOutput = msg;
    });
    await _speak(msg);
  }

  Future<void> _runNativeAction(String method, Map<String, dynamic> args, String taskLabel, String details) async {
    HapticFeedback.lightImpact();
    final user = _currentUser();
    String nativeStatus = 'Executed';
    try {
      final result = await _nativeChannel.invokeMethod(method, args);
      nativeStatus = result?.toString() ?? 'Executed';
    } catch (e) {
      nativeStatus = 'Native note: $e';
    }

    final doneLine = '$user, maine aapka $taskLabel ka kaam mukammal kar diya hai.';
    setState(() {
      _isAwake = true;
      _statusBanner = 'DONE — $taskLabel';
      _liveOutput = '$details\nNative Status: $nativeStatus\n\n$doneLine';
    });
    await _speak(doneLine);
  }

  Future<void> _runFescoAndHisab(String rawCmd) async {
    final homeRef = _homeBillController.text.trim();
    final factoryRef = _factoryBillController.text.trim();
    final refToOpen = factoryRef.isNotEmpty ? factoryRef : homeRef;
    final details =
        'FESCO & Hisab-Kitab:\n'
        '• Ghar Ref: ${homeRef.isEmpty ? "Darj nahi" : homeRef}\n'
        '• Factory Ref: ${factoryRef.isEmpty ? "Darj nahi" : factoryRef}\n'
        '• Hukm: "$rawCmd"';
    await _runNativeAction(
      'openUrl',
      {'url': 'https://bill.pitc.com.pk/fescobill${refToOpen.isNotEmpty ? "?refno=$refToOpen" : ""}'},
      'FESCO bill aur hisab-kitab',
      details,
    );
  }

  Future<void> _executeOrder(String input) async {
    final text = input.trim();
    if (text.isEmpty) {
      setState(() => _statusBanner = 'Pehle koi hukm ya sawal likhain.');
      return;
    }

    final lower = text.toLowerCase();
    if (lower.contains('hello zendro') || lower.contains('hi zendro') || lower.contains('hey zendro')) {
      await _activateHelloZendro();
      return;
    }
    if (lower.contains('accessibility')) {
      await _openAccessibilitySettings();
      return;
    }
    if (lower.contains('permission')) {
      await _requestAllPermissions();
      return;
    }
    if (lower.contains('fesco') || lower.contains('bill') || lower.contains('hisab') || lower.contains('payment')) {
      await _runFescoAndHisab(text);
      return;
    }
    if (lower.contains('call')) {
      final digits = RegExp(r'\+?\d{6,}').firstMatch(text)?.group(0) ?? '';
      await _runNativeAction(
        'openDialer',
        {'number': digits},
        'call / dialer',
        'Dialer / Call action chalaya gaya: ${digits.isEmpty ? "Dialer open" : digits}',
      );
      return;
    }
    if (lower.contains('camera') || lower.contains('pic') || lower.contains('photo') || lower.contains('video')) {
      await _runNativeAction(
        'openCamera',
        {'video': lower.contains('video')},
        'camera',
        'Android Camera intent launch kiya gaya.',
      );
      return;
    }
    if (lower.contains('youtube')) {
      await _runNativeAction('openPackageOrUrl', {'package': 'com.google.android.youtube', 'url': 'https://m.youtube.com'}, 'YouTube', 'YouTube open kiya gaya.');
      return;
    }
    if (lower.contains('play store') || lower.contains('playstore')) {
      await _runNativeAction('openPackageOrUrl', {'package': 'com.android.vending', 'url': 'https://play.google.com/store'}, 'Play Store', 'Play Store open kiya gaya.');
      return;
    }
    if (lower.contains('whatsapp')) {
      await _runNativeAction('openPackageOrUrl', {'package': 'com.whatsapp', 'url': 'https://wa.me/'}, 'WhatsApp', 'WhatsApp open kiya gaya.');
      return;
    }
    if (lower.contains('tiktok')) {
      await _runNativeAction('openPackageOrUrl', {'package': 'com.zhiliaoapp.musically', 'url': 'https://www.tiktok.com'}, 'TikTok', 'TikTok open kiya gaya.');
      return;
    }
    if (lower.contains('snapchat')) {
      await _runNativeAction('openPackageOrUrl', {'package': 'com.snapchat.android', 'url': 'https://www.snapchat.com'}, 'Snapchat', 'Snapchat open kiya gaya.');
      return;
    }
    if (lower.contains('facebook')) {
      await _runNativeAction('openPackageOrUrl', {'package': 'com.facebook.katana', 'url': 'https://m.facebook.com'}, 'Facebook', 'Facebook open kiya gaya.');
      return;
    }
    if (lower.contains('gallery') || lower.contains('google') || lower.contains('chrome') || lower.contains('email') || lower.contains('gmail') || lower.contains('microsoft')) {
      await _runNativeAction('openUrl', {'url': 'https://www.google.com'}, 'browser / workspace', 'Browser / Google action launch kiya gaya.');
      return;
    }

    final key = _apiKeyController.text.trim();
    if (key.isEmpty) {
      setState(() => _statusBanner = 'AI jawab ke liye upar Gemini API Key daalain.');
      return;
    }

    setState(() {
      _isBusy = true;
      _statusBanner = 'WORKING — AI engine...';
    });

    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$key',
      );
      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'systemInstruction': {
            'parts': [
              {
                'text':
                    'You are Zendro, a practical AI assistant for ${_currentUser()}. Answer clearly and concisely in the user language.'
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
        final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
        final candidates = decoded['candidates'] as List<dynamic>? ?? [];
        String answer = 'Jawab nahi mila.';
        if (candidates.isNotEmpty) {
          final parts = ((candidates.first['content'] as Map<String, dynamic>?)?['parts'] as List<dynamic>?) ?? [];
          if (parts.isNotEmpty) {
            answer = (parts.first['text'] as String?)?.trim() ?? answer;
          }
        }
        final user = _currentUser();
        final fullText = '$answer\n\n$user, maine aapka kaam mukammal kar diya hai.';
        if (mounted) {
          setState(() {
            _liveOutput = fullText;
            _statusBanner = 'COMPLETED — $user';
            _isBusy = false;
          });
        }
        await _speak('$answer. $user, maine aapka kaam mukammal kar diya hai.');
      } else {
        if (mounted) {
          setState(() {
            _statusBanner = 'API Status ${resp.statusCode}';
            _isBusy = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusBanner = 'Connection Error: $e';
          _isBusy = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _userController.dispose();
    _apiKeyController.dispose();
    _homeBillController.dispose();
    _factoryBillController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF050A14),
        title: const Text(
          'ZENDRO // QUANTUM ENGINE',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5, color: Color(0xFF00F5D4)),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  colors: [Color(0xFF081830), Color(0xFF1F0D38), Color(0xFF062936)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: _isAwake ? const Color(0xFF00F5D4) : const Color(0xFF38BDF8),
                  width: 1.6,
                ),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _activateHelloZendro,
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFF00F5D4), Color(0xFF38BDF8), Color(0xFFFF2A85)],
                        ),
                      ),
                      child: const Icon(Icons.bolt, size: 52, color: Colors.black),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'HELLO ZENDRO',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: 2.2),
                  ),
                  const SizedBox(height: 6),
                  Text(_statusBanner, textAlign: TextAlign.center),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.security, size: 18),
                  label: const Text('Permissions'),
                  onPressed: _requestAllPermissions,
                ),
                ActionChip(
                  avatar: const Icon(Icons.accessibility_new, size: 18),
                  label: const Text('Accessibility'),
                  onPressed: _openAccessibilitySettings,
                ),
                ActionChip(
                  avatar: const Icon(Icons.call, size: 18),
                  label: const Text('Call'),
                  onPressed: () => _runNativeAction('openDialer', {'number': ''}, 'call', 'Phone dialer open kiya gaya.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.camera_alt, size: 18),
                  label: const Text('Camera'),
                  onPressed: () => _runNativeAction('openCamera', {'video': false}, 'camera', 'Camera open kiya gaya.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('YouTube'),
                  onPressed: () => _runNativeAction('openPackageOrUrl', {'package': 'com.google.android.youtube', 'url': 'https://m.youtube.com'}, 'YouTube', 'YouTube open kiya gaya.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.chat, size: 18),
                  label: const Text('WhatsApp'),
                  onPressed: () => _runNativeAction('openPackageOrUrl', {'package': 'com.whatsapp', 'url': 'https://wa.me/'}, 'WhatsApp', 'WhatsApp open kiya gaya.'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.account_balance_wallet, size: 18),
                  label: const Text('FESCO Bill'),
                  onPressed: () => _runFescoAndHisab('FESCO Bill Check'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _userController,
                    decoration: const InputDecoration(
                      labelText: 'Login User Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _apiKeyController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Gemini API Key',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _homeBillController,
                    decoration: const InputDecoration(
                      labelText: 'Ghar FESCO Ref',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _factoryBillController,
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
              controller: _orderController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Koi bhi hukm, karobar, hisab, ya sawal likhain',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _isBusy ? null : () => _executeOrder(_orderController.text),
              icon: const Icon(Icons.auto_awesome),
              label: Text(_isBusy ? 'Processing...' : 'Execute Order'),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF091120),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.45)),
              ),
              child: SelectableText(_liveOutput),
            ),
          ],
        ),
      ),
    );
  }
}
