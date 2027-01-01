import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song.dart';
import 'youtube_service.dart';

class PlayerService extends ChangeNotifier {
  PlayerService(this._youtube) {
    _playerStateSub = _player.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isLoading = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;
      if (state.processingState == ProcessingState.completed) next();
      notifyListeners();
    });
    _positionSub = _player.positionStream.listen((value) {
      _position = value;
      notifyListeners();
    });
    _durationSub = _player.durationStream.listen((value) {
      _duration = value ?? Duration.zero;
      notifyListeners();
    });
  }

  final YoutubeService _youtube;
  final AudioPlayer _player = AudioPlayer();
  late final StreamSubscription<PlayerState> _playerStateSub;
  late final StreamSubscription<Duration> _positionSub;
  late final StreamSubscription<Duration?> _durationSub;
  List<Song> queue = [];
  int index = -1;
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  Song? get currentSong => index >= 0 && index < queue.length ? queue[index] : null;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  Duration get position => _position;
  Duration get duration => _duration;

  Future<void> playSong(Song song, {List<Song>? fromQueue}) async {
    if (fromQueue != null) queue = List<Song>.from(fromQueue);
    final found = queue.indexWhere((item) => item.id == song.id);
    if (found < 0) queue = [song];
    index = found < 0 ? 0 : found;
    _position = Duration.zero;
    _duration = song.duration ?? Duration.zero;
    _isLoading = true;
    notifyListeners();
    try {
      final url = await _youtube.audioUrl(song.id);
      await _player.setUrl(url);
      await _player.play();
    } catch (_) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggle() async {
    if (_player.playing) {
      await _player.pause();
    } else if (currentSong != null) {
      await _player.play();
    }
  }

  Future<void> next() async {
    if (queue.isEmpty) return;
    index = (index + 1) % queue.length;
    await playSong(queue[index]);
  }

  Future<void> previous() async {
    if (queue.isEmpty) return;
    if (_position > const Duration(seconds: 3)) {
      await seek(Duration.zero);
      return;
    }
    index = (index - 1 + queue.length) % queue.length;
    await playSong(queue[index]);
  }

  Future<void> seek(Duration value) => _player.seek(value);

  @override
  void dispose() {
    _playerStateSub.cancel();
    _positionSub.cancel();
    _durationSub.cancel();
    _player.dispose();
    _youtube.dispose();
    super.dispose();
  }
}
