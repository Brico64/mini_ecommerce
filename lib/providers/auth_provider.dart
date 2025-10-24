import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_options.dart';

enum AuthState { unknown, guest, authenticated }

class AuthProvider extends ChangeNotifier {
  bool _initialized = false;
  AuthState _state = AuthState.unknown;
  Session? _session;

  AuthState get state => _state;
  bool get isGuest => _state == AuthState.guest;
  User? get user => _session?.user;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    await Supabase.initialize(
      url: SupabaseOptions.url,
      anonKey: SupabaseOptions.anonKey,
    );

    final supa = Supabase.instance.client;
    _session = supa.auth.currentSession;
    _state = _session != null ? AuthState.authenticated : AuthState.guest;

    supa.auth.onAuthStateChange.listen((data) {
      _session = data.session;
      _state = _session != null ? AuthState.authenticated : AuthState.guest;
      notifyListeners();
    });

    notifyListeners();
  }

  Future<String?> signUp(String email, String password) async {
    try {
      await Supabase.instance.client.auth.signUp(email: email, password: password);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signIn(String email, String password) async {
    try {
      await Supabase.instance.client.auth.signInWithPassword(email: email, password: password);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
    _state = AuthState.guest;
    notifyListeners();
  }

  void continueAsGuest() {
    _state = AuthState.guest;
    notifyListeners();
  }
}