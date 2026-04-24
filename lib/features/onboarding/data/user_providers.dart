import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final userNameProvider = FutureProvider<String>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('user_name') ?? 'Friend';
});

final currencyProvider = FutureProvider<String>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('currency') ?? 'USD';
});

String currencySymbol(String code) {
  return switch (code) {
    'USD' => '\$',
    'SYP' => '£S',
    _ => '\$',
  };
}
