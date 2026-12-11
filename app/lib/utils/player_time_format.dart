String formatSmartDuration(Duration value) {
  final safe = value.isNegative ? Duration.zero : value;
  final totalSeconds = safe.inSeconds;
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;

  if (hours > 0) {
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return '$hours:$mm:$ss';
  }
  if (minutes > 0) {
    final ss = seconds.toString().padLeft(2, '0');
    return '$minutes:$ss';
  }
  return '$seconds';
}
