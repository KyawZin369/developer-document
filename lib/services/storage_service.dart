import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/github_commit.dart';
import '../models/github_repo.dart';
import '../models/user_settings.dart';

class StorageService {
  static const String _githubTokenKey = 'github_token';
  static const String _userEmailKey = 'user_email';
  static const String _commitsKey = 'cached_commits';
  static const String _reposKey = 'cached_repos';
  static const String _settingsKey = 'user_settings';
  static const Duration _cacheExpiry = Duration(hours: 1);

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>('app_storage');
  }

  Box<String> get _box => Hive.box<String>('app_storage');

  Future<void> saveGitHubToken(String token) async {
    await _box.put(_githubTokenKey, token);
  }

  String? getGitHubToken() => _box.get(_githubTokenKey);

  Future<void> saveUserEmail(String userId, String email) async {
    await _box.put('${_userEmailKey}_$userId', email);
  }

  Future<void> cacheCommits(List<GithubCommit> commits, {String? repoKey}) async {
    final key = repoKey ?? 'all';
    await _box.put('${_commitsKey}_${key}_data', jsonEncode(commits.map((c) => c.toJson()).toList()));
    await _box.put('${_commitsKey}_${key}_time', DateTime.now().toIso8601String());
  }

  List<GithubCommit>? getCachedCommits(String? repoKey) {
    final key = repoKey ?? 'all';
    final cachedAtStr = _box.get('${_commitsKey}_${key}_time');
    if (cachedAtStr == null) return null;
    final cachedAt = DateTime.tryParse(cachedAtStr);
    if (cachedAt == null || DateTime.now().difference(cachedAt) > _cacheExpiry) {
      return null;
    }
    final data = _box.get('${_commitsKey}_${key}_data');
    if (data == null) return null;
    try {
      final list = jsonDecode(data) as List<dynamic>;
      return list
          .map((e) => GithubCommit(
                sha: e['sha'] as String,
                message: e['message'] as String,
                date: DateTime.parse(e['date'] as String),
                authorName: e['authorName'] as String,
                authorAvatar: e['authorAvatar'] as String?,
                repoName: e['repoName'] as String,
                repoOwner: e['repoOwner'] as String?,
              ))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> cacheRepos(List<GithubRepo> repos) async {
    await _box.put(_reposKey, jsonEncode(repos.map((r) => r.toJson()).toList()));
    await _box.put('${_reposKey}_time', DateTime.now().toIso8601String());
  }

  List<GithubRepo>? getCachedRepos() {
    final cachedAtStr = _box.get('${_reposKey}_time');
    if (cachedAtStr == null) return null;
    final cachedAt = DateTime.tryParse(cachedAtStr);
    if (cachedAt == null || DateTime.now().difference(cachedAt) > _cacheExpiry) {
      return null;
    }
    final data = _box.get(_reposKey);
    if (data == null) return null;
    try {
      final list = jsonDecode(data) as List<dynamic>;
      return list.map((e) => GithubRepo.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSettings(UserSettings settings) async {
    await _box.put(_settingsKey, jsonEncode(settings.toJson()));
  }

  UserSettings getSettings() {
    final data = _box.get(_settingsKey);
    if (data == null) return const UserSettings();
    try {
      return UserSettings.fromJson(jsonDecode(data) as Map<String, dynamic>);
    } catch (_) {
      return const UserSettings();
    }
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
