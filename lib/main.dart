import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator',
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[200],
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(primary: Colors.orange),
      ),
      home: CalculatorScreen(
        isDarkMode: _isDarkMode,
        onThemeToggle: _toggleTheme,
      ),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  const CalculatorScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _input = '';
  String _output = '';

  final List<String> _buttons = [
    'AC',
    '÷',
    '×',
    '⌫',
    '7',
    '8',
    '9',
    '−',
    '4',
    '5',
    '6',
    '+',
    '1',
    '2',
    '3',
    '=',
    '0',
    '.',
  ];

  bool _isOperator(String x) {
    return ['÷', '×', '−', '+', '='].contains(x);
  }

  void _buttonPressed(String value) {
    setState(() {
      if (value == 'AC') {
        _input = '';
        _output = '';
      } else if (value == '⌫') {
        if (_input.isNotEmpty) {
          _input = _input.substring(0, _input.length - 1);
        }
      } else if (value == '=') {
        _calculateResult();
      } else {
        // Prevent invalid operator sequences
        if (_input.isEmpty && _isOperator(value)) return;
        if (_input.isNotEmpty &&
            _isOperator(_input[_input.length - 1]) &&
            _isOperator(value)) {
          _input = _input.substring(0, _input.length - 1) + value;
        } else {
          _input += value;
        }
      }
    });
  }

  void _calculateResult() {
    try {
      String expression = _input;
      expression = expression.replaceAll('×', '*');
      expression = expression.replaceAll('÷', '/');
      expression = expression.replaceAll('−', '-');

      final result = _evaluateExpression(expression);
      _output = result.toString();
    } catch (e) {
      _output = 'Error';
    }
  }

  double _evaluateExpression(String exp) {
    exp = exp.replaceAll(' ', '');
    List<String> tokens = _tokenize(exp);
    return _parseExpression(tokens);
  }

  List<String> _tokenize(String exp) {
    final regex = RegExp(r'(\d+(\.\d+)?|[+\-*/])');
    return regex.allMatches(exp).map((m) => m.group(0)!).toList();
  }

  double _parseExpression(List<String> tokens) {
    // Handle * and /
    for (int i = 0; i < tokens.length; i++) {
      if (tokens[i] == '*' || tokens[i] == '/') {
        double a = double.parse(tokens[i - 1]);
        double b = double.parse(tokens[i + 1]);
        double res = tokens[i] == '*' ? a * b : a / b;
        tokens.replaceRange(i - 1, i + 2, [res.toString()]);
        i = -1;
      }
    }
    // Handle + and -
    double result = double.parse(tokens[0]);
    for (int i = 1; i < tokens.length; i += 2) {
      String op = tokens[i];
      double next = double.parse(tokens[i + 1]);
      if (op == '+') result += next;
      if (op == '-') result -= next;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            onPressed: widget.onThemeToggle,
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _input,
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _output,
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(8),
              child: GridView.builder(
                itemCount: _buttons.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final btn = _buttons[index];
                  final isOperator =
                      _isOperator(btn) || btn == 'AC' || btn == '⌫';

                  return ElevatedButton(
                    onPressed: () => _buttonPressed(btn),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isOperator ? Colors.orangeAccent : Colors.grey[300],
                      foregroundColor: isOperator ? Colors.white : Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.all(0),
                    ),
                    child: Text(
                      btn,
                      style: const TextStyle(fontSize: 22),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
