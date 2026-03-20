class UserSettings {
  final bool showCommitAuthor;
  final bool showRepoName;
  final String dateFormat;
  final String projectListDisplay; // 'cards' | 'list' | 'compact'
  final int commitsPerPage;

  const UserSettings({
    this.showCommitAuthor = true,
    this.showRepoName = true,
    this.dateFormat = 'relative', // 'relative' | 'absolute' | 'both'
    this.projectListDisplay = 'cards',
    this.commitsPerPage = 20,
  });

  UserSettings copyWith({
    bool? showCommitAuthor,
    bool? showRepoName,
    String? dateFormat,
    String? projectListDisplay,
    int? commitsPerPage,
  }) {
    return UserSettings(
      showCommitAuthor: showCommitAuthor ?? this.showCommitAuthor,
      showRepoName: showRepoName ?? this.showRepoName,
      dateFormat: dateFormat ?? this.dateFormat,
      projectListDisplay: projectListDisplay ?? this.projectListDisplay,
      commitsPerPage: commitsPerPage ?? this.commitsPerPage,
    );
  }

  Map<String, dynamic> toJson() => {
        'showCommitAuthor': showCommitAuthor,
        'showRepoName': showRepoName,
        'dateFormat': dateFormat,
        'projectListDisplay': projectListDisplay,
        'commitsPerPage': commitsPerPage,
      };

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      showCommitAuthor: json['showCommitAuthor'] as bool? ?? true,
      showRepoName: json['showRepoName'] as bool? ?? true,
      dateFormat: json['dateFormat'] as String? ?? 'relative',
      projectListDisplay: json['projectListDisplay'] as String? ?? 'cards',
      commitsPerPage: json['commitsPerPage'] as int? ?? 20,
    );
  }
}
