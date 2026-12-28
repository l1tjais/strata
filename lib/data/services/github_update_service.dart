import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models/app_release.dart';

class GitHubUpdateService {
  GitHubUpdateService({
    http.Client? client,
    this.owner = 'l1tjais',
    this.repo = 'strata',
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String owner;
  final String repo;

  Future<AppRelease?> fetchLatestRelease() async {
    final uri = Uri.https('api.github.com', '/repos/$owner/$repo/releases/latest');
    final response = await _client.get(
      uri,
      headers: const {
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
      },
    );

    if (response.statusCode == 404) {
      return null;
    }
    if (response.statusCode != 200) {
      throw HttpException(
        'Could not check for updates (HTTP ${response.statusCode}).',
        uri: uri,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return null;
    return AppRelease.fromGitHubJson(decoded);
  }

  Future<String> downloadApk(
    AppRelease release, {
    required void Function(double progress) onProgress,
  }) async {
    if (release.apkDownloadUrl.isEmpty) {
      throw StateError('This release does not include an Android APK file.');
    }

    final cacheDir = await getTemporaryDirectory();
    final updatesDir = Directory(p.join(cacheDir.path, 'updates'));
    if (!await updatesDir.exists()) {
      await updatesDir.create(recursive: true);
    }

    final filePath = p.join(updatesDir.path, release.apkFileName);
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }

    final request = http.Request('GET', Uri.parse(release.apkDownloadUrl));
    final streamed = await _client.send(request);
    if (streamed.statusCode != 200) {
      throw HttpException('Download failed (HTTP ${streamed.statusCode}).');
    }

    final totalBytes = streamed.contentLength ?? release.apkSizeBytes;
    var receivedBytes = 0;
    final sink = file.openWrite();

    try {
      await for (final chunk in streamed.stream) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (totalBytes > 0) {
          onProgress((receivedBytes / totalBytes).clamp(0.0, 1.0));
        }
      }
      await sink.flush();
      onProgress(1.0);
    } finally {
      await sink.close();
    }

    return filePath;
  }
}
