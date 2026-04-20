// lib/services/supabase_service.dart
//
// Secure Supabase integration using the official supabase_flutter SDK.
//
// How this is secure:
//   * Only the PUBLIC anon key is embedded in the app — it is designed to be
//     public and grants zero access on its own.
//   * All access control is enforced by Row-Level Security policies in the
//     database. An attacker with the anon key can only do what RLS permits,
//     which for an unauthenticated request is nothing.
//   * Passwords are never handled in the app — Supabase Auth hashes and stores
//     them in its managed `auth.users` table.
//   * Sessions are persisted securely by `supabase_flutter` (flutter_secure_storage
//     on mobile), so we never write credentials to disk ourselves.

import 'package:supabase_flutter/supabase_flutter.dart' as supa;

import '../models/patient_model.dart';

class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  // ---------------------------------------------------------------------------
  // Public config — safe to commit to git. Replace `anonKey` with the value
  // from Supabase Dashboard → Project Settings → API → "anon public".
  // ---------------------------------------------------------------------------
  static const String supabaseUrl =
      'https://lgmkuxkpzoxtfkmfaect.supabase.co';

  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxnbWt1eGtwem94dGZrbWZhZWN0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY2ODA5OTIsImV4cCI6MjA5MjI1Njk5Mn0.Wbvs_52A9DgjfSpzqqpHVU1NqXazUI12PyhUt7QAMpk';

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------
  Future<void> init() async {
    await supa.Supabase.initialize(
      url:      supabaseUrl,
      anonKey:  supabaseAnonKey,
      // supabase_flutter auto-persists the session using secure storage.
      debug: false,
    );
  }

  supa.SupabaseClient get _client => supa.Supabase.instance.client;

  /// Current logged-in user, or null if signed out.
  supa.User? get currentUser => _client.auth.currentUser;
  bool get isSignedIn => currentUser != null;

  // ---------------------------------------------------------------------------
  // Registration
  //
  // Calls auth.signUp() with the profile fields in `data:`. The DB trigger
  // `on_auth_user_created` copies them into the `patients` table atomically.
  // ---------------------------------------------------------------------------
  Future<Patient> registerPatient({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phoneNumber,
    required String dateOfBirth,
    required String gender,
    required String bloodGroup,
    required String emergencyContact,
  }) async {
    try {
      final res = await _client.auth.signUp(
        email:    email.trim().toLowerCase(),
        password: password,
        data: {
          'first_name':        firstName.trim(),
          'last_name':         lastName.trim(),
          'phone_number':      phoneNumber,
          'date_of_birth':     dateOfBirth,
          'gender':            gender,
          'blood_group':       bloodGroup,
          'emergency_contact': emergencyContact,
        },
      );

      final user = res.user;
      if (user == null) {
        throw AuthException('Registration failed. Please try again.');
      }

      // If email confirmation is ON in Supabase settings, there's no session yet.
      if (res.session == null) {
        throw AuthException(
          'Check your email to confirm your account before signing in.',
        );
      }

      final profile = await _fetchProfile(user.id);
      if (profile == null) {
        throw AuthException('Profile was not created. Please try again.');
      }
      return profile;
    } on supa.AuthException catch (e) {
      throw AuthException(_friendlyAuthError(e));
    } on supa.PostgrestException catch (e) {
      throw AuthException(_friendlyDbError(e));
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException('Something went wrong. Please try again.');
    }
  }

  // ---------------------------------------------------------------------------
  // Sign-in
  // ---------------------------------------------------------------------------
  Future<Patient> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _client.auth.signInWithPassword(
        email:    email.trim().toLowerCase(),
        password: password,
      );
      final user = res.user;
      if (user == null) {
        throw AuthException('Sign in failed.');
      }
      final profile = await _fetchProfile(user.id);
      if (profile == null) {
        throw AuthException('Account profile not found.');
      }
      return profile;
    } on supa.AuthException catch (e) {
      throw AuthException(_friendlyAuthError(e));
    } on supa.PostgrestException catch (e) {
      throw AuthException(_friendlyDbError(e));
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException('Could not sign in. Please try again.');
    }
  }

  // ---------------------------------------------------------------------------
  // Sign-out
  // ---------------------------------------------------------------------------
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // ---------------------------------------------------------------------------
  // Restore session on app launch (called by AppProvider).
  // ---------------------------------------------------------------------------
  Future<Patient?> restoreSession() async {
    final user = currentUser;
    if (user == null) return null;
    return _fetchProfile(user.id);
  }

  // ---------------------------------------------------------------------------
  // Profile reads / writes
  // ---------------------------------------------------------------------------
  Future<Patient?> _fetchProfile(String id) async {
    final row = await _client
        .from('patients')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (row == null) return null;
    return _patientFromRow(row);
  }

  Future<void> updatePatient(Patient p) async {
    // Email is deliberately not updated here — it's owned by Supabase Auth.
    // Call changeEmail() to do that properly.
    await _client.from('patients').update({
      'first_name':         p.firstName,
      'last_name':          p.lastName,
      'phone_number':       p.phoneNumber,
      'date_of_birth':      p.dateOfBirth,
      'gender':             p.gender,
      'blood_group':        p.bloodGroup,
      'emergency_contact':  p.emergencyContact,
      'profile_image_path': p.profileImagePath,
    }).eq('id', p.id);
  }

  /// Changes the current user's password. Verifies the current password first
  /// by re-authenticating.
  Future<void> changePassword({
    required String currentEmail,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      // Re-auth to prove possession of the current password.
      await _client.auth.signInWithPassword(
        email:    currentEmail,
        password: currentPassword,
      );
      await _client.auth.updateUser(
        supa.UserAttributes(password: newPassword),
      );
    } on supa.AuthException catch (e) {
      throw AuthException(_friendlyAuthError(e));
    }
  }

  /// Changes the current user's email. Supabase will send a confirmation mail
  /// to the new address before the change takes effect.
  Future<void> changeEmail(String newEmail) async {
    try {
      await _client.auth.updateUser(
        supa.UserAttributes(email: newEmail.trim().toLowerCase()),
      );
    } on supa.AuthException catch (e) {
      throw AuthException(_friendlyAuthError(e));
    }
  }

  /// Sends a password-reset email.
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim().toLowerCase());
    } on supa.AuthException catch (e) {
      throw AuthException(_friendlyAuthError(e));
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  Patient _patientFromRow(Map<String, dynamic> r) => Patient(
        id:                r['id']                 as String,
        firstName:         r['first_name']         as String,
        lastName:          r['last_name']          as String,
        email:             r['email']              as String,
        phoneNumber:       r['phone_number']       as String,
        dateOfBirth:       r['date_of_birth']      as String,
        gender:            r['gender']             as String,
        bloodGroup:        r['blood_group']        as String,
        emergencyContact:  r['emergency_contact']  as String,
        profileImagePath:  r['profile_image_path'] as String?,
        createdAt:         DateTime.parse(r['created_at'] as String),
      );

  String _friendlyAuthError(supa.AuthException e) {
    final m = e.message.toLowerCase();
    if (m.contains('invalid login credentials')) {
      return 'Incorrect email or password.';
    }
    if (m.contains('user already registered') ||
        m.contains('already been registered')) {
      return 'An account with this email already exists.';
    }
    if (m.contains('email not confirmed')) {
      return 'Please confirm your email address before signing in.';
    }
    if (m.contains('password should be at least')) {
      return 'Password is too short.';
    }
    return e.message;
  }

  String _friendlyDbError(supa.PostgrestException e) {
    final m = e.message.toLowerCase();
    if (m.contains('patients_phone_gh_format')) {
      return 'Phone number must be a valid Ghana number (+233...).';
    }
    if (m.contains('patients_emergency_gh_format')) {
      return 'Emergency contact must be a valid Ghana number.';
    }
    if (m.contains('patients_email_format')) {
      return 'Email format is invalid.';
    }
    if (m.contains('duplicate key')) {
      return 'An account with these details already exists.';
    }
    return 'Database error: ${e.message}';
  }
}

/// Thrown when an auth / profile operation fails. Use [message] for UI display.
class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}
