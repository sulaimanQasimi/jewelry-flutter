import 'package:crypto/crypto.dart';
import 'dart:convert';

/// Simple password hashing for local SQLite auth.
/// Uses SHA-256 with a fixed salt (sufficient for local-only storage).
const String _salt = 'jewelry_store_salt_v1';

String hashPassword(String password) {
  final bytes = utf8.encode('$_salt$password');
  final digest = sha256.convert(bytes);
  return digest.toString();
}

bool verifyPassword(String password, String storedHash) {
  return hashPassword(password) == storedHash;
}
