class YoutubeVideoInfo {
  final String videoId;
  final String title;
  final String channelName;
  final Duration? duration;
  final String videoUrl;

  const YoutubeVideoInfo({
    required this.videoId,
    required this.title,
    required this.channelName,
    required this.duration,
    required this.videoUrl,
  });

  String get durationLabel {
    final value = duration;
    if (value == null) return 'Unknown duration';

    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60);
    final seconds = value.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}