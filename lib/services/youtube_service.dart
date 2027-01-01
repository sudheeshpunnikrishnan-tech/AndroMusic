import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../models/song.dart';

class YoutubeService {
  final YoutubeExplode _yt = YoutubeExplode();

  Future<List<Song>> search(String query) async {
    final videos = await _yt.search.search(query);
    return videos.take(30).map(Song.fromVideo).toList();
  }

  Future<String> audioUrl(String videoId) async {
    final manifest = await _yt.videos.streamsClient.getManifest(videoId);
    final audio = manifest.audioOnly.withHighestBitrate();
    return audio.url.toString();
  }

  void dispose() => _yt.close();
}
