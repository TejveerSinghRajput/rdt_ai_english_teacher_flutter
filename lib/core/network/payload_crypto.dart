import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

class PayloadCrypto {
  static const _secret = String.fromEnvironment(
    'PAYLOAD_KEY',
    defaultValue: 'rdt-ventures-fintech-sec-key-32b',
  );
  static final AesGcm _algorithm = AesGcm.with256bits();

  static Future<SecretKey> _key() {
    final raw = utf8.encode(_secret);
    final bytes = Uint8List(32);
    bytes.setRange(0, raw.length < 32 ? raw.length : 32, raw);
    return _algorithm.newSecretKeyFromBytes(bytes);
  }

  static Future<Map<String, String>> encrypt(Object data) async {
    final plain = utf8.encode(data is String ? data : jsonEncode(data));
    final box = await _algorithm.encrypt(plain, secretKey: await _key());
    return {'payload': base64Encode(box.concatenation())};
  }

  static Future<dynamic> decrypt(dynamic body) async {
    if (body is! Map || body['payload'] is! String) return body;
    final combined = base64Decode(body['payload'] as String);
    if (combined.length <= 12) return body;
    final box = SecretBox.fromConcatenation(combined, nonceLength: 12, macLength: 16);
    final clear = await _algorithm.decrypt(box, secretKey: await _key());
    return jsonDecode(utf8.decode(clear));
  }
}
