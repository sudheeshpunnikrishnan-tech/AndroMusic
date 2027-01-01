import 'package:flutter/material.dart';
import '../services/player_service.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key, required this.player});
  final PlayerService player;

  String _time(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${d.inHours > 0 ? '${d.inHours}:' : ''}$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final song = player.currentSong;
    if (song == null) return const Scaffold(body: Center(child: Text('Nothing playing')));
    final total = player.duration.inMilliseconds.toDouble();
    final value = player.position.inMilliseconds.clamp(0, total.toInt()).toDouble();
    return Scaffold(
      appBar: AppBar(title: const Text('Now playing')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(song.thumbnailUrl, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.black26, child: Icon(Icons.music_note, size: 90))),
              ),
            ),
            const SizedBox(height: 28),
            Text(song.title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(song.artist, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            Slider(
              min: 0, max: total > 0 ? total : 1,
              value: total > 0 ? value : 0,
              onChanged: total > 0 ? (v) => player.seek(Duration(milliseconds: v.round())) : null,
            ),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(_time(player.position)), Text(_time(player.duration)),
            ]),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton(iconSize: 36, onPressed: player.previous, icon: const Icon(Icons.skip_previous)),
              const SizedBox(width: 18),
              player.isLoading
                  ? const SizedBox(width: 58, height: 58, child: CircularProgressIndicator())
                  : IconButton.filled(iconSize: 36, onPressed: player.toggle,
                      icon: Icon(player.isPlaying ? Icons.pause : Icons.play_arrow)),
              const SizedBox(width: 18),
              IconButton(iconSize: 36, onPressed: player.next, icon: const Icon(Icons.skip_next)),
            ]),
          ],
        ),
      ),
    );
  }
}
