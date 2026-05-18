import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'list_screen.dart';

class SplashScreen extends StatefulWidget {
  final void Function(bool isDark) onThemeChanged;
  const SplashScreen({super.key, required this.onThemeChanged});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _nameController = TextEditingController();
  bool _isDark = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name') ?? '';
    final theme = prefs.getString('theme') ?? 'light';
    setState(() {
      _nameController.text = name;
      _isDark = theme == 'dark';
      _loading = false;
    });
    if (name.isNotEmpty) _goToList(name);
  }

  Future<void> _saveAndGo() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name')),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setString('theme', _isDark ? 'dark' : 'light');
    _goToList(name);
  }

  void _goToList(String name) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ListScreen(userName: name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 48),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(Icons.shopping_cart_outlined,
                        size: 38, color: cs.primary),
                  ),
                  const SizedBox(height: 28),

                  Text('Shopping List',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Enter your name to get started',
                      style: TextStyle(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 36),

                  // Name field
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Your name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _saveAndGo(),
                  ),
                  const SizedBox(height: 20),

                  // Theme toggle
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: cs.outlineVariant),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isDark ? Icons.dark_mode : Icons.light_mode,
                          color: cs.primary,
                        ),
                        const SizedBox(width: 12),
                        Text(_isDark ? 'Dark theme' : 'Light theme',
                            style: Theme.of(context).textTheme.bodyLarge),
                        const Spacer(),
                        Switch(
                          value: _isDark,
                          onChanged: (val) {
                            setState(() => _isDark = val);
                            widget.onThemeChanged(val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Start button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: _saveAndGo,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Get Started',
                          style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
