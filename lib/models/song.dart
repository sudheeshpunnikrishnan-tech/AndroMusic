import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.thumbnailUrl,
    this.duration,
  });

  final String id;
  final String title;
  final String artist;
  final String thumbnailUrl;
  final Duration? duration;

  factory Song.fromVideo(Video video) => Song(
        id: video.id.value,
        title: video.title,
        artist: video.author,
        thumbnailUrl: video.thumbnails.highResUrl,
        duration: video.duration,
      );
}
