import 'job_status.dart';

/// Small persistent snapshot of a finished conversion for the History screen.
class ConversionHistoryEntry {
  const ConversionHistoryEntry({
    required this.id,
    required this.fileName,
    required this.outputFileName,
    required this.outputFormat,
    required this.inputSizeBytes,
    required this.status,
    required this.completedAt,
  });

  final String id;
  final String fileName;
  final String outputFileName;
  final String outputFormat;
  final int inputSizeBytes;
  final JobStatus status;
  final DateTime completedAt;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'fileName': fileName,
    'outputFileName': outputFileName,
    'outputFormat': outputFormat,
    'inputSizeBytes': inputSizeBytes,
    'status': status.name,
    'completedAt': completedAt.toIso8601String(),
  };

  factory ConversionHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ConversionHistoryEntry(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      outputFileName: json['outputFileName'] as String,
      outputFormat: json['outputFormat'] as String,
      inputSizeBytes: (json['inputSizeBytes'] as num).toInt(),
      status: JobStatus.fromId(json['status'] as String?),
      completedAt: DateTime.parse(json['completedAt'] as String),
    );
  }
}
