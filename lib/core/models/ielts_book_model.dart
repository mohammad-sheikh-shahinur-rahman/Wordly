class IeltsBookModel {
  final String id;
  final String title;
  final String description;
  final String testType;
  final String skill;
  final String level;
  final String fileUrl;
  final int fileSize;
  final String sourceName;
  final String sourceUrl;
  final String licenseType;
  final String attribution;
  final bool allowsDownload;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const IeltsBookModel({
    required this.id,
    required this.title,
    required this.description,
    required this.testType,
    required this.skill,
    required this.level,
    required this.fileUrl,
    required this.fileSize,
    required this.sourceName,
    required this.sourceUrl,
    required this.licenseType,
    required this.attribution,
    required this.allowsDownload,
    required this.createdAt,
    required this.updatedAt,
  });

  factory IeltsBookModel.fromMap(Map<String, dynamic> map) {
    final fileUrl = map['fileUrl']?.toString().trim() ?? '';
    final fileType = map['fileType']?.toString().toLowerCase();
    final uri = Uri.tryParse(fileUrl);
    if (fileType != 'pdf' || uri?.scheme != 'https' || uri?.host.isEmpty == true) {
      throw const FormatException('IELTS catalog item is not a valid HTTPS PDF');
    }

    return IeltsBookModel(
      id: map['id'].toString(),
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      testType: map['testType']?.toString() ?? '',
      skill: map['skill']?.toString() ?? '',
      level: map['level']?.toString() ?? '',
      fileUrl: fileUrl,
      fileSize: (map['fileSize'] as num?)?.toInt() ?? 0,
      sourceName: map['sourceName']?.toString() ?? '',
      sourceUrl: map['sourceUrl']?.toString() ?? '',
      licenseType: map['licenseType']?.toString() ?? '',
      attribution: map['attribution']?.toString() ?? '',
      allowsDownload: map['allowsDownload'] == true,
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? ''),
    );
  }
}

/// Record of a downloaded PDF book stored in the local database.
class IeltsDownloadedPdf {
  final String bookId;
  final String title;
  final String localPath;
  final int lastPage;
  final DateTime downloadedAt;

  const IeltsDownloadedPdf({
    required this.bookId,
    required this.title,
    required this.localPath,
    required this.lastPage,
    required this.downloadedAt,
  });

  factory IeltsDownloadedPdf.fromMap(Map<String, dynamic> map) => IeltsDownloadedPdf(
        bookId: map['bookId'].toString(),
        title: map['title']?.toString() ?? '',
        localPath: map['localPath']?.toString() ?? '',
        lastPage: (map['lastPage'] as num?)?.toInt() ?? 1,
        downloadedAt: DateTime.tryParse(map['downloadedAt']?.toString() ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'bookId': bookId,
        'title': title,
        'localPath': localPath,
        'lastPage': lastPage,
        'downloadedAt': downloadedAt.toIso8601String(),
      };
}
