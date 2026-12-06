import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:random_password_generator/random_password_generator.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Random Password Generator',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const GeneratorPage(),
    );
  }
}

class GeneratorPage extends StatefulWidget {
  const GeneratorPage({super.key});

  @override
  State<GeneratorPage> createState() => _GeneratorPageState();
}

class _GeneratorPageState extends State<GeneratorPage> {
  final _generator = RandomPasswordGenerator();

  bool _lowercase = true;
  bool _uppercase = true;
  bool _numbers = true;
  bool _symbols = false;
  bool _excludeAmbiguous = false;
  double _length = 12;
  String _password = '';

  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    setState(() {
      _password = _generator.randomPassword(
        letters: _lowercase,
        uppercase: _uppercase,
        numbers: _numbers,
        specialChar: _symbols,
        excludeAmbiguous: _excludeAmbiguous,
        passwordLength: _length,
      );
    });
  }

  ({String label, Color color}) _rating(double strength) {
    if (strength < 0.3) return (label: 'Weak', color: Colors.red);
    if (strength < 0.7) return (label: 'Good', color: Colors.orange);
    return (label: 'Strong', color: Colors.green);
  }

  Widget _option(String title, bool value, ValueChanged<bool> onChanged) {
    return CheckboxListTile(
      title: Text(title),
      value: value,
      onChanged: (v) {
        onChanged(v ?? false);
        _generate();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strength = _generator.checkPassword(password: _password);
    final rating = _rating(strength);

    return Scaffold(
      appBar: AppBar(title: const Text('Random Password Generator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SelectableText(
                    _password,
                    textAlign: TextAlign.center,
                    style:
                        const TextStyle(fontSize: 24, fontFamily: 'monospace'),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: strength,
                    color: rating.color,
                    minHeight: 8,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${rating.label} (${(strength * 100).round()}%)',
                    style: TextStyle(color: rating.color),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: 'Copy',
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _password));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Copied')),
                          );
                        },
                      ),
                      IconButton(
                        tooltip: 'Regenerate',
                        icon: const Icon(Icons.refresh),
                        onPressed: _generate,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Length: ${_length.round()}'),
          Slider(
            value: _length,
            min: 4,
            max: 64,
            divisions: 60,
            label: '${_length.round()}',
            onChanged: (v) {
              _length = v;
              _generate();
            },
          ),
          _option('Lowercase (a-z)', _lowercase, (v) => _lowercase = v),
          _option('Uppercase (A-Z)', _uppercase, (v) => _uppercase = v),
          _option('Numbers (0-9)', _numbers, (v) => _numbers = v),
          _option('Symbols (@#\$%…)', _symbols, (v) => _symbols = v),
          _option('Exclude look-alikes (l, 1, O, 0)', _excludeAmbiguous,
              (v) => _excludeAmbiguous = v),
        ],
      ),
    );
  }
}
