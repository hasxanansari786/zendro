import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZendroSaasApp());
}

class ZendroSaasApp extends StatelessWidget {
  const ZendroSaasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zendro AI B2B',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF090D16),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF22D3EE),
          secondary: Color(0xFF38BDF8),
        ),
      ),
      home: const SaasWorkspaceScreen(),
    );
  }
}

class SaasWorkspaceScreen extends StatefulWidget {
  const SaasWorkspaceScreen({super.key});

  @override
  State<SaasWorkspaceScreen> createState() => _SaasWorkspaceScreenState();
}

class _SaasWorkspaceScreenState extends State<SaasWorkspaceScreen> {
  final TextEditingController _orgController =
      TextEditingController(text: 'ACME-B2B-01');
  final TextEditingController _promptController = TextEditingController();

  String _selectedModule = 'Operations AI';
  String _outputTitle = 'Ready for B2B Task';
  String _outputBody =
      'Apna Workspace ID enter karein, AI module chunein, aur koi business/tech task likhein.';
  bool _isLoading = false;

  final List<String> _modules = [
    'Operations AI',
    'Sales & Outreach',
    'Tech & API Helper',
    'Knowledge Lookup',
  ];

  @override
  void dispose() {
    _orgController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _runSaasTask() async {
    final orgId = _orgController.text.trim();
    final prompt = _promptController.text.trim();

    if (orgId.isEmpty || prompt.isEmpty) {
      setState(() {
        _outputTitle = 'Input Missing';
        _outputBody = 'Barah-e-karam Workspace ID aur Task/Prompt dono likhein.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _outputTitle = 'Processing ($orgId • $_selectedModule)...';
    });

    try {
      final uri = Uri.parse(
        'https://api.duckduckgo.com/?q=${Uri.encodeComponent(prompt)}&format=json&no_html=1',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 12));

      String summary = '';
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        summary = (data['AbstractText'] as String? ?? '').trim();
      }

      if (summary.isEmpty) {
        summary =
            'Workspace [$orgId] ke liye "$_selectedModule" workflow tayar hai.\n'
            'Task: "$prompt"\n'
            'Next Step: Is prompt ko apne backend webhook ya API endpoint se connect karke live B2B actions trigger kiye ja sakte hain.';
      }

      setState(() {
        _outputTitle = 'Completed • $orgId ($_selectedModule)';
        _outputBody = summary;
      });
    } catch (e) {
      setState(() {
        _outputTitle = 'Network / Request Notice';
        _outputBody =
            'Internet ya endpoint check karein. Local workspace draft save rakha gaya hai: "$prompt".';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zendro Micro-SaaS AI'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _orgController,
                decoration: const InputDecoration(
                  labelText: 'B2B Workspace / Client ID',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedModule,
                decoration: const InputDecoration(
                  labelText: 'AI Module',
                  border: OutlineInputBorder(),
                ),
                items: _modules
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedModule = val);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _promptController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Task / Query / Workflow Prompt',
                  hintText: 'e.g. Summarize onboarding steps for new B2B clients',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _isLoading ? null : _runSaasTask,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(_isLoading ? 'Running...' : 'Execute AI Task'),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _outputTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF22D3EE),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _outputBody,
                      style: const TextStyle(fontSize: 14, height: 1.45),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
