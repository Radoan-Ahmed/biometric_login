import 'dart:convert';
import 'package:crypto/crypto.dart';

class PinHasher {
  static String hash(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  static bool verify(String pin, String hashedPin) {
    return hash(pin) == hashedPin;
  }
}
