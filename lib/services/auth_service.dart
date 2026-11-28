import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  static const _onboardingKey = 'velora_onboarding_complete';

  static Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  static Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  static Future<bool> isLoggedIn() async {
    return Supabase.instance.client.auth.currentSession != null;
  }

  static Future<String> getName() async {
    final user = Supabase.instance.client.auth.currentUser;
    return user?.userMetadata?['full_name'] as String? ?? 'Velora Member';
  }

  static Future<String> getEmail() async {
    return Supabase.instance.client.auth.currentUser?.email ?? '';
  }

  static Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await Supabase.instance.client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await Supabase.instance.client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': name.trim()},
    );
    return response.session != null;
  }

  static Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
  }
}

class BankState extends ChangeNotifier {
  static final BankState instance = BankState._();
  BankState._();

  double balance = 0;
  String accountNumber = '';
  List<BankTransaction> transactions = [];

  Future<void> load() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) {
      throw const AuthException(
        'Your session has expired. Please sign in again.',
      );
    }

    final profile = await client
        .from('profiles')
        .select('balance, account_number')
        .eq('id', user.id)
        .single();
    balance = (profile['balance'] as num).toDouble();
    accountNumber = profile['account_number'] as String;

    final rows = await client
        .from('transactions')
        .select('id, description, category, amount, counterparty, created_at')
        .order('created_at', ascending: false)
        .limit(100);
    transactions = rows.map(BankTransaction.fromMap).toList();
    notifyListeners();
  }

  Future<void> transfer({
    required String recipientAccount,
    required double amount,
    String? note,
  }) async {
    await Supabase.instance.client.rpc(
      'transfer_funds',
      params: {
        'p_recipient_account': recipientAccount.trim(),
        'p_amount': amount,
        'p_note': note?.trim(),
      },
    );
    await load();
  }
}

class BankTransaction {
  final String id;
  final String name;
  final String category;
  final String date;
  final DateTime createdAt;
  final double amount;

  BankTransaction({
    required this.id,
    required this.name,
    required this.category,
    required this.date,
    required this.createdAt,
    required this.amount,
  });

  factory BankTransaction.fromMap(Map<String, dynamic> map) {
    final createdAt = DateTime.parse(map['created_at'] as String).toLocal();
    return BankTransaction(
      id: map['id'] as String,
      name:
          map['counterparty'] as String? ??
          map['description'] as String? ??
          'Transaction',
      category: map['category'] as String,
      date:
          '${createdAt.day}/${createdAt.month}/${createdAt.year} '
          '${createdAt.hour.toString().padLeft(2, '0')}:'
          '${createdAt.minute.toString().padLeft(2, '0')}',
      createdAt: createdAt,
      amount: (map['amount'] as num).toDouble(),
    );
  }
}
