import 'package:flutter/material.dart';
import '../services/player_service.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key, required this.player, required this.onOpen});
  final PlayerService player;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final song = player.currentSong;
    if (song == null) return const SizedBox.shrink();
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: ListTile(
        onTap: onOpen,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.network(song.thumbnailUrl, width: 48, height: 48, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.music_note)),
        ),
        title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: player.isLoading
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
            : IconButton(
                icon: Icon(player.isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: player.toggle,
              ),
      ),
    );
  }
}
