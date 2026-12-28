class AppRelease {
  const AppRelease({
    required this.tagName,
    required this.version,
    required this.title,
    required this.changelog,
    required this.apkDownloadUrl,
    required this.apkFileName,
    required this.apkSizeBytes,
    required this.publishedAt,
    required this.htmlUrl,
  });

  final String tagName;
  final String version;
  final String title;
  final String changelog;
  final String apkDownloadUrl;
  final String apkFileName;
  final int apkSizeBytes;
  final DateTime? publishedAt;
  final String htmlUrl;

  String get formattedSize {
    if (apkSizeBytes <= 0) return '';
    final mb = apkSizeBytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  static AppRelease? fromGitHubJson(Map<String, dynamic> json) {
    final tagName = (json['tag_name'] as String? ?? '').trim();
    if (tagName.isEmpty) return null;

    final assets = (json['assets'] as List<dynamic>? ?? const []);
    Map<String, dynamic>? apkAsset;
    for (final raw in assets) {
      if (raw is Map<String, dynamic>) {
        final name = (raw['name'] as String? ?? '').toLowerCase();
        if (name.endsWith('.apk')) {
          apkAsset = raw;
          break;
        }
      }
    }

    final cleanVersion = _normalizeVersion(tagName);
    final rawBody = (json['body'] as String? ?? '').trim();
    final title = (json['name'] as String? ?? '').trim();
    final publishedRaw = json['published_at'] as String?;

    return AppRelease(
      tagName: tagName,
      version: cleanVersion,
      title: title.isEmpty ? 'Strata $tagName' : title,
      changelog: rawBody.isEmpty
          ? 'Improvements and polish to keep Strata calm and fast.'
          : rawBody,
      apkDownloadUrl: (apkAsset?['browser_download_url'] as String? ?? '').trim(),
      apkFileName: (apkAsset?['name'] as String? ?? 'strata-$tagName.apk').trim(),
      apkSizeBytes: (apkAsset?['size'] as num?)?.toInt() ?? 0,
      publishedAt: publishedRaw != null ? DateTime.tryParse(publishedRaw) : null,
      htmlUrl: (json['html_url'] as String? ?? '').trim(),
    );
  }
}

/// Compares two semantic version strings (e.g. `v0.2.0` and `0.10.0`).
/// Returns negative if [a] < [b], zero if equal, positive if [a] > [b].
int compareSemanticVersions(String a, String b) {
  final partsA = _parseVersionParts(a);
  final partsB = _parseVersionParts(b);
  final maxLen = partsA.length > partsB.length ? partsA.length : partsB.length;
  for (var i = 0; i < maxLen; i++) {
    final valA = i < partsA.length ? partsA[i] : 0;
    final valB = i < partsB.length ? partsB[i] : 0;
    if (valA != valB) return valA.compareTo(valB);
  }
  return 0;
}

String _normalizeVersion(String raw) {
  var value = raw.trim();
  if (value.startsWith('v') || value.startsWith('V')) {
    value = value.substring(1);
  }
  final plusIndex = value.indexOf('+');
  if (plusIndex != -1) value = value.substring(0, plusIndex);
  final dashIndex = value.indexOf('-');
  if (dashIndex != -1) value = value.substring(0, dashIndex);
  return value;
}

List<int> _parseVersionParts(String raw) {
  final normalized = _normalizeVersion(raw);
  if (normalized.isEmpty) return const [0];
  return normalized
      .split('.')
      .map((segment) => int.tryParse(segment.trim()) ?? 0)
      .toList(growable: false);
}
