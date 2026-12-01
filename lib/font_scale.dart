import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String fontScaleKey = 'curconv_font_scale';
const double kDefaultFontScale = 1.0;

const String keyboardScaleKey = 'curledger_keyboard_scale';
const double kDefaultKeyboardScale = 1.0;
const List<double> kKeyboardScaleOptions = <double>[
  0.8,
  0.9,
  1.0,
  1.1,
  1.2,
];
final ValueNotifier<double> curledgerKeyboardScale =
    ValueNotifier<double>(kDefaultKeyboardScale);

// Numeric keypad text size is intentionally independent from app Font Size
// and Keyboard Size. It affects only the custom numeric keypad key labels.
const String keypadTextScaleKey = 'curledger_keypad_text_scale';
const double kDefaultKeypadTextScale = 1.0;
const List<double> kKeypadTextScaleOptions = <double>[
  0.8,
  0.9,
  1.0,
  1.1,
  1.2,
];
final ValueNotifier<double> curledgerKeypadTextScale =
    ValueNotifier<double>(kDefaultKeypadTextScale);

Future<void> loadKeypadTextScale() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final double saved =
      prefs.getDouble(keypadTextScaleKey) ?? kDefaultKeypadTextScale;
  curledgerKeypadTextScale.value = kKeypadTextScaleOptions.reduce(
    (double a, double b) =>
        (a - saved).abs() <= (b - saved).abs() ? a : b,
  );
}

Future<void> saveKeypadTextScale(double scale) async {
  curledgerKeypadTextScale.value = scale;
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(keypadTextScaleKey, scale);
}

Future<void> loadKeyboardScale() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final double saved = prefs.getDouble(keyboardScaleKey) ?? kDefaultKeyboardScale;
  curledgerKeyboardScale.value = kKeyboardScaleOptions.reduce(
    (double a, double b) =>
        (a - saved).abs() <= (b - saved).abs() ? a : b,
  );
}

Future<void> saveKeyboardScale(double scale) async {
  curledgerKeyboardScale.value = scale;
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(keyboardScaleKey, scale);
}

class FontScaleOption {
  const FontScaleOption(this.label, this.scale);
  final String label;
  final double scale;
}

const List<FontScaleOption> kFontScaleOptions = <FontScaleOption>[
  FontScaleOption('အလွန်သေး', 0.7),
  FontScaleOption('သေး', 0.8),
  FontScaleOption('နည်းနည်းသေး', 0.9),
  FontScaleOption('ပုံမှန်', 1.0),
  FontScaleOption('ကြီး', 1.1),
  FontScaleOption('အလွန်ကြီး', 1.2),
];

/// Current text scale for the whole app. MaterialApp listens to this.
final ValueNotifier<double> curconvFontScale =
    ValueNotifier<double>(kDefaultFontScale);

int _optionIndex(double scale) {
  final int i = kFontScaleOptions
      .indexWhere((FontScaleOption o) => (o.scale - scale).abs() < 0.001);
  return i < 0 ? 1 : i;
}

/// Loads the saved font scale (default 100%). Safe to call without awaiting.
Future<void> loadFontScale() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final double saved = prefs.getDouble(fontScaleKey) ?? kDefaultFontScale;
  curconvFontScale.value = kFontScaleOptions[_optionIndex(saved)].scale;
}

Future<void> saveFontScale(double scale) async {
  curconvFontScale.value = scale;
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(fontScaleKey, scale);
}

Widget _raisedDefaultButton({required VoidCallback onPressed}) {
  return Transform.translate(
    offset: const Offset(0, -6),
    child: Material(
      elevation: 4,
      shadowColor: const Color(0x6600796B),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFF80CBC4), width: 1),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.restart_alt_rounded,
                  size: 16, color: Color(0xFF00796B)),
              SizedBox(width: 5),
              Text(
                'မူလအတိုင်း',
                style: TextStyle(
                  color: Color(0xFF00695C),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class FontSizeScreen extends StatefulWidget {
  const FontSizeScreen({super.key});

  @override
  State<FontSizeScreen> createState() => _FontSizeScreenState();
}

class _FontSizeScreenState extends State<FontSizeScreen> {
  late double _index;
  late double _keyboardIndex;
  late double _keypadTextIndex;

  @override
  void initState() {
    super.initState();
    _index = _optionIndex(curconvFontScale.value).toDouble();
    _keyboardIndex = kKeyboardScaleOptions.indexOf(
      curledgerKeyboardScale.value,
    ).toDouble();
    if (_keyboardIndex < 0) _keyboardIndex = 2;
    _keypadTextIndex = kKeypadTextScaleOptions.indexOf(
      curledgerKeypadTextScale.value,
    ).toDouble();
    if (_keypadTextIndex < 0) _keypadTextIndex = 2;
  }

  double get _scale => kFontScaleOptions[_index.round()].scale;
  double get _keyboardScale => kKeyboardScaleOptions[_keyboardIndex.round()];
  double get _keypadTextScale =>
      kKeypadTextScaleOptions[_keypadTextIndex.round()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Font Size'),
        backgroundColor: const Color(0xFF00796B),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.format_size_rounded,
                          color: Color(0xFF00796B)),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Font Size',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      _raisedDefaultButton(
                        onPressed: () {
                          setState(() => _index =
                              _optionIndex(kDefaultFontScale).toDouble());
                          saveFontScale(kDefaultFontScale);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('App အတွင်းရှိ စာသားအရွယ်အစားကို ချိန်ညှိရန်'),
                  Row(
                    children: <Widget>[
                      IconButton(
                        tooltip: 'သေးရန်',
                        onPressed: _index <= 0
                            ? null
                            : () {
                                final double next = _index - 1;
                                setState(() => _index = next);
                                saveFontScale(
                                    kFontScaleOptions[next.round()].scale);
                              },
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Expanded(
                        child: Slider(
                          min: 0,
                          max: (kFontScaleOptions.length - 1).toDouble(),
                          divisions: kFontScaleOptions.length - 1,
                          value: _index,
                          activeColor: const Color(0xFF00796B),
                          onChanged: (double v) => setState(() => _index = v),
                          onChangeEnd: (double v) => saveFontScale(
                              kFontScaleOptions[v.round()].scale),
                        ),
                      ),
                      IconButton(
                        tooltip: 'ကြီးရန်',
                        onPressed: _index >= kFontScaleOptions.length - 1
                            ? null
                            : () {
                                final double next = _index + 1;
                                setState(() => _index = next);
                                saveFontScale(
                                    kFontScaleOptions[next.round()].scale);
                              },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      for (final FontScaleOption option in kFontScaleOptions)
                        Text('${(option.scale * 100).round()}%',
                            style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                  
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.keyboard_alt_outlined,
                          color: Color(0xFF00796B)),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Keyboard Size',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      _raisedDefaultButton(
                        onPressed: () {
                          setState(() => _keyboardIndex = 2);
                          saveKeyboardScale(kDefaultKeyboardScale);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('Keyboard အရွယ်အစားကို ချိန်ညှိရန်'),
                  Row(
                    children: <Widget>[
                      IconButton(
                        tooltip: 'သေးရန်',
                        onPressed: _keyboardIndex <= 0
                            ? null
                            : () {
                                final double next = _keyboardIndex - 1;
                                setState(() => _keyboardIndex = next);
                                saveKeyboardScale(
                                    kKeyboardScaleOptions[next.round()]);
                              },
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Expanded(
                        child: Slider(
                          min: 0,
                          max: (kKeyboardScaleOptions.length - 1).toDouble(),
                          divisions: kKeyboardScaleOptions.length - 1,
                          value: _keyboardIndex,
                          activeColor: const Color(0xFF00796B),
                          onChanged: (double v) =>
                              setState(() => _keyboardIndex = v),
                          onChangeEnd: (double v) => saveKeyboardScale(
                              kKeyboardScaleOptions[v.round()]),
                        ),
                      ),
                      IconButton(
                        tooltip: 'ကြီးရန်',
                        onPressed: _keyboardIndex >=
                                kKeyboardScaleOptions.length - 1
                            ? null
                            : () {
                                final double next = _keyboardIndex + 1;
                                setState(() => _keyboardIndex = next);
                                saveKeyboardScale(
                                    kKeyboardScaleOptions[next.round()]);
                              },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      for (final double scale in kKeyboardScaleOptions)
                        Text('${(scale * 100).round()}%',
                            style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                  
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.format_size_rounded,
                          color: Color(0xFF00796B)),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Keypad Text Size',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      _raisedDefaultButton(
                        onPressed: () {
                          setState(() => _keypadTextIndex = 2);
                          saveKeypadTextScale(kDefaultKeypadTextScale);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('Keypad နံပါတ်နှင့် စာသားအရွယ်အစားကို သီးသန့်ချိန်ညှိရန်'),
                  Row(
                    children: <Widget>[
                      IconButton(
                        tooltip: 'သေးရန်',
                        onPressed: _keypadTextIndex <= 0
                            ? null
                            : () {
                                final double next = _keypadTextIndex - 1;
                                setState(() => _keypadTextIndex = next);
                                saveKeypadTextScale(
                                    kKeypadTextScaleOptions[next.round()]);
                              },
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Expanded(
                        child: Slider(
                          min: 0,
                          max: (kKeypadTextScaleOptions.length - 1).toDouble(),
                          divisions: kKeypadTextScaleOptions.length - 1,
                          value: _keypadTextIndex,
                          activeColor: const Color(0xFF00796B),
                          onChanged: (double v) =>
                              setState(() => _keypadTextIndex = v),
                          onChangeEnd: (double v) => saveKeypadTextScale(
                              kKeypadTextScaleOptions[v.round()]),
                        ),
                      ),
                      IconButton(
                        tooltip: 'ကြီးရန်',
                        onPressed: _keypadTextIndex >=
                                kKeypadTextScaleOptions.length - 1
                            ? null
                            : () {
                                final double next = _keypadTextIndex + 1;
                                setState(() => _keypadTextIndex = next);
                                saveKeypadTextScale(
                                    kKeypadTextScaleOptions[next.round()]);
                              },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      for (final double scale in kKeypadTextScaleOptions)
                        Text('${(scale * 100).round()}%',
                            style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                  
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const SizedBox(height: 16),
          
        ],
      ),
    );
  }
}
