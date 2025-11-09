import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

///
mixin Authenticator {
  ///
  Map<String, dynamic> toJson();

  ///
  String get secretKey;

  ///
  String? generateToken() {
    try {
      final jwt = JWT(
        toJson(),
      );

      return jwt.sign(SecretKey(secretKey));
    } catch (e) {
      return null;
    }
  }

  ///
  Map<String, dynamic>? verifyToken(String token) {
    print(secretKey);
    try {
      final payload = JWT.verify(
        token,
        SecretKey(secretKey),
      );

      final payloadData = payload.payload as Map<String, dynamic>;

      return payloadData;
    } catch (e) {
      return null;
    }
  }
}
