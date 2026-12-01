/// [value] como URL, solo si usa HTTPS y no lleva credenciales.
Uri? parseHttpsUri(Object? value) {
  if (value is! String) return null;
  final uri = Uri.tryParse(value);
  if (uri == null || uri.scheme != 'https' || uri.userInfo.isNotEmpty) {
    return null;
  }
  return uri;
}
