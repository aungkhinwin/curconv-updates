import 'package:flutter/material.dart';

/// The dedicated MMK-to-CNY screen scaffold.
///
/// The existing screen contents and business logic remain in main.dart;
/// this widget isolates the screen shell without changing its behavior.
class MmkToCnyScreen extends StatelessWidget {
  const MmkToCnyScreen({
    super.key,
    required this.currencyShortName,
    required this.body,
  });

  final String currencyShortName;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF00796B),
        foregroundColor: Colors.white,
        title: Text(
          'MMK to $currencyShortName',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: body,
    );
  }
}
