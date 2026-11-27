class IdFormatter {
  IdFormatter._();

  static String formatSiteId(String id) => _format('SITE', id);

  static String formatCustomerId(String id) => _format('CUS', id);

  static String _format(String prefix, String id) {
    final trimmed = id.trim();
    if (trimmed.isEmpty) return '';

    final upperPrefix = '${prefix.toUpperCase()}-';
    final raw = trimmed.toUpperCase().startsWith(upperPrefix)
        ? trimmed.substring(upperPrefix.length).trim()
        : trimmed;

    if (raw.isEmpty) return '';

    final formattedValue =
        RegExp(r'^\d+$').hasMatch(raw) ? raw.padLeft(3, '0') : raw;
    return '$prefix-$formattedValue';
  }
}
