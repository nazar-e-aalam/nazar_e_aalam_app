/// Fill these three in to switch server animations on. While any of them is
/// empty the feature does nothing. `tools/encrypt_animation.py` prints the
/// two keys (see the comment at its top).
class RemoteFxConfig {
  RemoteFxConfig._();

  /// https URL returning the manifest JSON.
  static const String manifestUrl = '';

  /// AES-256 key, base64.
  static const String aesKey = '';

  /// Ed25519 public key, base64. The private key stays on your server.
  static const String publicKey = '';
}
