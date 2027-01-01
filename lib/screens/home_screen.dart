import 'package:flutter/material.dart';
import '../models/song.dart';
import '../services/player_service.dart';
import '../services/youtube_service.dart';
import '../widgets/mini_player.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.player, required this.youtube});
  final PlayerService player;
  final YoutubeService youtube;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  List<Song> _results = [];
  bool _loading = false;
  String? _error;

  Future<void> _find() async {
    final query = _search.text.trim();
    if (query.isEmpty) return;
    setState(() { _loading = true; _error = null; });
    try {
      final results = await widget.youtube.search(query);
      if (mounted) setState(() => _results = results);
    } catch (e) {
      if (mounted) setState(() => _error = 'Search failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openPlayer() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AnimatedBuilder(
        animation: widget.player,
        builder: (_, __) => PlayerScreen(player: widget.player),
      ),
    ));
  }

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('AndroMusic')),
    body: Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _find(),
          decoration: InputDecoration(
            hintText: 'Search songs or artists',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(onPressed: _find, icon: const Icon(Icons.arrow_forward)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ),
      if (_loading) const LinearProgressIndicator(),
      if (_error != null) Padding(padding: const EdgeInsets.all(12), child: Text(_error!)),
      Expanded(
        child: _results.isEmpty
          ? const Center(child: Text('Search for music to get started'))
          : ListView.builder(
              itemCount: _results.length,
              itemBuilder: (context, i) {
                final song = _results[i];
                return ListTile(
                  leading: ClipRRect(borderRadius: BorderRadius.circular(6),
                    child: Image.network(song.thumbnailUrl, width: 56, height: 56, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.music_note))),
                  title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Text(song.duration == null ? '' : '${song.duration!.inMinutes}:${(song.duration!.inSeconds % 60).toString().padLeft(2, '0')}'),
                  onTap: () async {
                    try {
                      await widget.player.playSong(song, fromQueue: _results);
                      if (mounted) _openPlayer();
                    } catch (e) {
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Playback failed: $e')));
                    }
                  },
                );
              },
            ),
      ),
      AnimatedBuilder(
        animation: widget.player,
        builder: (_, __) => MiniPlayer(player: widget.player, onOpen: _openPlayer),
      ),
    ]),
  );
}
