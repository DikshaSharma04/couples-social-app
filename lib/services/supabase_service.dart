import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:couples_social_app/models/couple_profile.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  late final SupabaseClient supabase;

  Future<void> initialize() async {
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );
    supabase = Supabase.instance.client;
  }

  // Authentication methods
  Future<AuthResponse> signUpWithEmail(String email, String password) async {
    return await supabase.auth.signUp(email: email, password: password);
  }

  Future<AuthResponse> signInWithEmail(String email, String password) async {
    return await supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signInWithGoogle() async {
    await supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'https://qivmrnkhzkicownsgsiu.supabase.co/auth/v1/callback',
      //authScreenLaunchMode: LaunchMode.externalApplication,
    );
  }

  Future<void> signInWithApple() async {
    await supabase.auth.signInWithOAuth(
      OAuthProvider.apple,
      redirectTo: 'io.supabase.couples-social-app://login-callback/',
    );
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  User? get currentUser => supabase.auth.currentUser;
  Stream<AuthState> get authStateChanges => supabase.auth.onAuthStateChange;

  // Profile methods
  Future<CoupleProfile?> getUserProfile(String userId) async {
    try {
      final response = await supabase
          .from('couples_profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      
      if (response != null) {
        return CoupleProfile.fromJson(response);
      }
      return null;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  Future<bool> updateUserProfile(CoupleProfile profile) async {
    try {
      await supabase
          .from('couples_profiles')
          .update(profile.toJson())
          .eq('id', profile.id);
      return true;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  Future<bool> createUserProfile(CoupleProfile profile) async {
    try {
      await supabase
          .from('couples_profiles')
          .insert(profile.toJson());
      return true;
    } catch (e) {
      print('Error creating user profile: $e');
      return false;
    }
  }
}

