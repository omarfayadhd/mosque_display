/// Represents a time snapshot from any verification source.
class VerifiableTime {
  final int timestamp;
  final int elapsedRealtime;
  final String source;
  final int confidence;

  VerifiableTime({
    required this.timestamp,
    required this.elapsedRealtime,
    required this.source,
    required this.confidence,
  });
}
