import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/player_service.dart';
import 'services/youtube_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final youtube = YoutubeService();
  final player = PlayerService(youtube);
  runApp(AndroMusicApp(youtube: youtube, player: player));
}

class AndroMusicApp extends StatelessWidget {
  const AndroMusicApp({super.key, required this.youtube, required this.player});
  final YoutubeService youtube;
  final PlayerService player;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'AndroMusic',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF9B7BFF), brightness: Brightness.dark),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFF101014),
    ),
    home: HomeScreen(player: player, youtube: youtube),
  );
}
