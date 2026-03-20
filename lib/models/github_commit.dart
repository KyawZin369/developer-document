class GithubCommit {
  final String sha;
  final String message;
  final DateTime date;
  final String authorName;
  final String? authorAvatar;
  final String repoName;
  final String? repoOwner;

  const GithubCommit({
    required this.sha,
    required this.message,
    required this.date,
    required this.authorName,
    this.authorAvatar,
    required this.repoName,
    this.repoOwner,
  });

  factory GithubCommit.fromJson(Map<String, dynamic> json, {String? repoName, String? repoOwner}) {
    final commit = json['commit'] as Map<String, dynamic>?;
    final author = commit?['author'] as Map<String, dynamic>?;
    final dateStr = author?['date'] as String? ?? '';

    return GithubCommit(
      sha: json['sha'] as String? ?? '',
      message: commit?['message'] as String? ?? 'No message',
      date: DateTime.tryParse(dateStr) ?? DateTime.now(),
      authorName: author?['name'] as String? ?? 'Unknown',
      repoName: repoName ?? json['repository']?['name'] as String? ?? 'Unknown',
      repoOwner: repoOwner ?? json['repository']?['owner']?['login'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'sha': sha,
        'message': message,
        'date': date.toIso8601String(),
        'authorName': authorName,
        'authorAvatar': authorAvatar,
        'repoName': repoName,
        'repoOwner': repoOwner,
      };
}
