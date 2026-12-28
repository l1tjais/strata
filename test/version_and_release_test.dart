import 'package:flutter_test/flutter_test.dart';
import 'package:strata/domain/models/app_release.dart';

void main() {
  group('compareSemanticVersions', () {
    test('compares patch, minor, and major accurately', () {
      expect(compareSemanticVersions('0.1.0', '0.2.0'), lessThan(0));
      expect(compareSemanticVersions('0.2.0', '0.10.0'), lessThan(0));
      expect(compareSemanticVersions('v1.0.0', '1.0.0'), equals(0));
      expect(compareSemanticVersions('1.2.0', '1.1.9'), greaterThan(0));
      expect(compareSemanticVersions('0.1.0+1', '0.1.0'), equals(0));
    });
  });

  group('AppRelease.fromGitHubJson', () {
    test('parses tag, changelog, and APK asset', () {
      final release = AppRelease.fromGitHubJson({
        'tag_name': 'v0.2.0',
        'name': 'Strata v0.2.0',
        'body': 'Added calm weight trend lines.',
        'published_at': '2026-12-28T18:00:00Z',
        'html_url': 'https://github.com/l1tjais/strata/releases/tag/v0.2.0',
        'assets': [
          {
            'name': 'strata-v0.2.0.apk',
            'browser_download_url':
                'https://github.com/l1tjais/strata/releases/download/v0.2.0/strata-v0.2.0.apk',
            'size': 22020096,
          },
        ],
      });

      expect(release, isNotNull);
      expect(release!.tagName, 'v0.2.0');
      expect(release.version, '0.2.0');
      expect(release.changelog, 'Added calm weight trend lines.');
      expect(release.apkFileName, 'strata-v0.2.0.apk');
      expect(release.formattedSize, '21.0 MB');
    });

    test('returns null when tag_name is missing', () {
      expect(AppRelease.fromGitHubJson({'assets': []}), isNull);
    });
  });
}
