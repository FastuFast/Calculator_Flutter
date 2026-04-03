import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.dark(
          primary: Colors.orange,
          secondary: Colors.grey.shade800,
        ),
      ),
      home: const CalculatorHomePage(),
    );
  }
}

class CalculatorHomePage extends StatefulWidget {
  const CalculatorHomePage({super.key});

  @override
  State<CalculatorHomePage> createState() => _CalculatorHomePageState();
}

class _CalculatorHomePageState extends State<CalculatorHomePage> {
  String _input = '0';
  String _result = '';
  final List<String> _history = [];

  void _onButtonPressed(String btnText) {
    setState(() {
      if (btnText == 'C') {
        if (_input == '0' && _result.isEmpty) {
          _history.clear(); // Pressing C when already clear will clear history
        }
        _input = '0';
        _result = '';
      } else if (btnText == '⌫') {
        if (_input.length > 1) {
          _input = _input.substring(0, _input.length - 1);
        } else {
          _input = '0';
        }
      } else if (['+', '-', '×', '÷', '%'].contains(btnText)) {
        // Prevent stacking operators
        if (['+', '-', '×', '÷', '%'].contains(_input[_input.length - 1])) {
          _input = _input.substring(0, _input.length - 1) + btnText;
        } else {
          _input += btnText;
        }
      } else if (btnText == '=') {
        final evalResult = _evaluateExpression(_input);
        if (evalResult != 'NaN' && evalResult != 'Infinity' && evalResult != "Can't divide by 0") {
          // Avoid adding redundant history if it's just a single number
          if (_input != evalResult) {
            _history.add('$_input = $evalResult');
          }
        }
        _input = evalResult;
        _result = '';
      } else if (btnText == '.') {
        // Find the last number token to see if it already has a decimal
        final regex = RegExp(r'[\+\-×÷%]');
        final parts = _input.split(regex);
        if (parts.isNotEmpty) {
          final lastPart = parts.last;
          if (!lastPart.contains('.')) {
            if (lastPart.isEmpty) {
              _input += '0.';
            } else {
              _input += '.';
            }
          }
        }
      } else {
        // Digit pressed
        if (_input == '0' || _input == 'NaN' || _input == 'Infinity' || _input == "Can't divide by 0") {
          _input = btnText;
        } else {
          _input += btnText;
        }
      }

      // Update interactive result safely while typing
      if (btnText != '=' && btnText != 'C' && _input != '0') {
        final currentEval = _evaluateExpression(_input);
        if (currentEval != 'NaN' && currentEval != 'Infinity' && currentEval != "Can't divide by 0") {
          _result = currentEval;
        } else if (currentEval == "Can't divide by 0") {
          _result = "Can't divide by 0";
        }
      } else if (btnText == 'C') {
        _result = '';
      }
    });
  }

  String _evaluateExpression(String expression) {
    try {
      // Normalize leading +/- by prefixing with 0
      if (expression.startsWith('+') || expression.startsWith('-')) {
        expression = '0$expression';
      }

      List<String> tokens = [];
      String numberBuffer = '';
      
      // Basic tokenizer
      for (int i = 0; i < expression.length; i++) {
        var char = expression[i];
        if ('0123456789.'.contains(char)) {
          numberBuffer += char;
        } else if ('+-×÷%'.contains(char)) {
          if (numberBuffer.isNotEmpty) {
            tokens.add(numberBuffer);
            numberBuffer = '';
          }
          tokens.add(char);
        }
      }
      if (numberBuffer.isNotEmpty) tokens.add(numberBuffer);

      if (tokens.isEmpty) return '0';
      
      // If expression ends with an operator, simulate expression without it for running total
      if (['+', '-', '×', '÷', '%'].contains(tokens.last)) {
        tokens.removeLast();
      }
      if (tokens.isEmpty) return '0';

      // First pass: multiply, divide, modulo (higher precedence)
      List<String> nextTokens = [];
      int i = 0;
      while (i < tokens.length) {
        if (tokens[i] == '×' || tokens[i] == '÷' || tokens[i] == '%') {
          if (i == tokens.length - 1) break;
          double? a = double.tryParse(nextTokens.removeLast());
          double? b = double.tryParse(tokens[i + 1]);
          if (a == null || b == null) throw Exception('Parse Error');
          
          if (tokens[i] == '×') {
            nextTokens.add((a * b).toString());
          } else if (tokens[i] == '÷') {
            if (b == 0) return "Can't divide by 0";
            nextTokens.add((a / b).toString());
          } else if (tokens[i] == '%') {
            nextTokens.add((a % b).toString());
          }
          i += 2;
        } else {
          nextTokens.add(tokens[i]);
          i++;
        }
      }

      // Second pass: addition and subtraction
      double? parsedInitial = double.tryParse(nextTokens[0]);
      if (parsedInitial == null) throw Exception('Parse Error');
      double finalResult = parsedInitial;
      
      i = 1;
      while (i < nextTokens.length - 1) {
        String op = nextTokens[i];
        double? val = double.tryParse(nextTokens[i + 1]);
        if (val == null) throw Exception('Parse Error');
        
        if (op == '+') finalResult += val;
        if (op == '-') finalResult -= val;
        i += 2;
      }

      // Clean up string representation (e.g. 5.0 -> 5)
      String res = finalResult.toString();
      if (res.endsWith('.0')) {
        res = res.substring(0, res.length - 2);
      }
      return res;
    } catch (e) {
      return 'NaN';
    }
  }

  Widget _buildButton(String text, {Color? color, Color? textColor}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? Colors.grey.shade800,
            foregroundColor: textColor ?? Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24.0),
            ),
          ),
          onPressed: () => _onButtonPressed(text),
          child: Text(
            text,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Live display and History segment
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: _history.length,
                        reverse: true, // Newest items at the bottom
                        itemBuilder: (context, index) {
                          // index 0 is the bottom line when reverse is true
                          final historyItem = _history[_history.length - 1 - index];
                          return Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Text(
                              historyItem,
                              style: TextStyle(
                                fontSize: 24,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _result,
                      style: const TextStyle(
                        fontSize: 28,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        _input,
                        style: const TextStyle(
                          fontSize: 60,
                          fontWeight: FontWeight.w300,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Calculator Keypad
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildButton('C', color: Colors.grey.shade400, textColor: Colors.black),
                          _buildButton('⌫', color: Colors.grey.shade400, textColor: Colors.black),
                          _buildButton('%', color: Colors.grey.shade400, textColor: Colors.black),
                          _buildButton('÷', color: Colors.orange),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildButton('7'),
                          _buildButton('8'),
                          _buildButton('9'),
                          _buildButton('×', color: Colors.orange),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildButton('4'),
                          _buildButton('5'),
                          _buildButton('6'),
                          _buildButton('-', color: Colors.orange),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildButton('1'),
                          _buildButton('2'),
                          _buildButton('3'),
                          _buildButton('+', color: Colors.orange),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey.shade800,
                                  foregroundColor: Colors.white,
                                  alignment: Alignment.centerLeft,
                                  padding: const EdgeInsets.only(left: 32),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24.0),
                                  ),
                                ),
                                onPressed: () => _onButtonPressed('0'),
                                child: const Text(
                                  '0',
                                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                          _buildButton('.'),
                          _buildButton('=', color: Colors.orange),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
