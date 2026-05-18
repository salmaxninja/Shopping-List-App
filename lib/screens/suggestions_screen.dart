import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SuggestionsScreen extends StatefulWidget {
  const SuggestionsScreen({super.key});

  @override
  State<SuggestionsScreen> createState() => _SuggestionsScreenState();
}

class _SuggestionsScreenState extends State<SuggestionsScreen> {
  final _api = ApiService();
  List<String> _suggestions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await _api.fetchSuggestions();
      setState(() { _suggestions = data; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Suggestions',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Reload',
              onPressed: _fetch),
        ],
      ),
      body: _loading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Fetching from JSONPlaceholder API…'),
                ],
              ),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.wifi_off_outlined,
                            size: 64, color: cs.error),
                        const SizedBox(height: 16),
                        const Text('Could not load suggestions',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        const Text('Check your internet connection',
                            textAlign: TextAlign.center),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: _fetch,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    // API badge
                    Container(
                      width: double.infinity,
                      color: cs.primaryContainer,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      child: Row(
                        children: [
                          Icon(Icons.cloud_done_outlined,
                              size: 16, color: cs.onPrimaryContainer),
                          const SizedBox(width: 8),
                          Text(
                            'Live data from JSONPlaceholder API  •  Tap to add',
                            style: TextStyle(
                                fontSize: 12, color: cs.onPrimaryContainer),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        itemCount: _suggestions.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, indent: 16),
                        itemBuilder: (_, i) {
                          final s = _suggestions[i];
                          return ListTile(
                            leading: CircleAvatar(
                              radius: 18,
                              backgroundColor: cs.secondaryContainer,
                              child: Icon(Icons.add_shopping_cart,
                                  size: 18, color: cs.onSecondaryContainer),
                            ),
                            title: Text(s),
                            trailing: Icon(Icons.add_circle_outline,
                                color: cs.primary),
                            onTap: () => Navigator.pop(context, s),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}
