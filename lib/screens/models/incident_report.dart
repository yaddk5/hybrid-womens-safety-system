// lib/models/incident_report.dart

enum SeverityLevel { low, medium, high }

class IncidentReport {
  final String id;
  final String location;
  final String description;
  final SeverityLevel severity;
  final bool isAnonymous;
  final DateTime timestamp;

  const IncidentReport({
    required this.id,
    required this.location,
    required this.description,
    required this.severity,
    required this.isAnonymous,
    required this.timestamp,
  });

  String get severityLabel {
    switch (severity) {
      case SeverityLevel.low:
        return 'Low';
      case SeverityLevel.medium:
        return 'Medium';
      case SeverityLevel.high:
        return 'High';
    }
  }
}
