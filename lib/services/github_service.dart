import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/github_commit.dart';
import '../models/github_repo.dart';

class GithubService {
  static const String _baseUrl = 'https://api.github.com';

  final String accessToken;

  GithubService({required this.accessToken});

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $accessToken',
        'Accept': 'application/vnd.github.v3+json',
      };

  Future<List<GithubRepo>> getRepositories() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/user/repos?per_page=100&sort=updated'),
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load repositories: ${response.statusCode}');
    }

    final List<dynamic> data = jsonDecode(response.body);
    return data.map((json) => GithubRepo.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<List<GithubCommit>> getCommits({
    String? owner,
    String? repo,
    int perPage = 30,
    int page = 1,
  }) async {
    String url;
    if (owner != null && repo != null) {
      url = '$_baseUrl/repos/$owner/$repo/commits?per_page=$perPage&page=$page';
    } else {
      url = '$_baseUrl/user/events?per_page=$perPage';
    }

    final response = await http.get(Uri.parse(url), headers: _headers);

    if (response.statusCode != 200) {
      throw Exception('Failed to load commits: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);

    if (owner != null && repo != null) {
      final List<dynamic> commits = data is List ? data : [];
      return commits
          .map((c) => GithubCommit.fromJson(c as Map<String, dynamic>, repoName: repo, repoOwner: owner))
          .toList();
    }

    final List<GithubCommit> allCommits = [];
    final events = data is List ? data : [];

    for (final event in events) {
      final type = event['type'] as String?;
      if (type == 'PushEvent') {
        final payload = event['payload'] as Map<String, dynamic>?;
        final commits = payload?['commits'] as List<dynamic>? ?? [];
        final repo = event['repo'] as Map<String, dynamic>?;
        final fullRepoName = repo?['name'] as String? ?? '';
        final parts = fullRepoName.split('/');
        final repoOwner = parts.isNotEmpty ? parts[0] : '';
        final repoName = parts.length > 1 ? parts[1] : fullRepoName;

        for (final c in commits) {
          final commitMap = c as Map<String, dynamic>;
          final sha = commitMap['sha'] as String? ?? '';
          final message = commitMap['message'] as String? ?? '';

          final commitDetail = await _getCommitDetail(repoOwner, repoName, sha);
          if (commitDetail != null) {
            allCommits.add(commitDetail);
          } else {
            allCommits.add(GithubCommit(
              sha: sha,
              message: message,
              date: DateTime.now(),
              authorName: 'Unknown',
              repoName: repoName,
              repoOwner: repoOwner,
            ));
          }
        }
      }
    }

    allCommits.sort((a, b) => b.date.compareTo(a.date));
    return allCommits.take(perPage).toList();
  }

  Future<GithubCommit?> _getCommitDetail(String owner, String repo, String sha) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/repos/$owner/$repo/commits/$sha'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        return GithubCommit.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
          repoName: repo,
          repoOwner: owner,
        );
      }
    } catch (_) {}
    return null;
  }

  Future<List<GithubCommit>> getAllUserCommits({int perPage = 50}) async {
    final repos = await getRepositories();
    final List<GithubCommit> allCommits = [];

    for (final repo in repos.take(10)) {
      final owner = repo.ownerLogin ?? '';
      try {
        final commits = await getCommits(
          owner: owner,
          repo: repo.name,
          perPage: 10,
        );
        allCommits.addAll(commits);
      } catch (_) {}
    }

    allCommits.sort((a, b) => b.date.compareTo(a.date));
    return allCommits.take(perPage).toList();
  }
}
