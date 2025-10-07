// lib/main.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

// ------------------- MAIN APP ENTRY POINT -------------------
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Halloween Storybook',
      theme: ThemeData(
        primarySwatch: Colors.orange,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ------------------- MODELS -------------------
class SpookyItem {
  final String imagePath;
  final bool isCorrect;
  final double id;

  SpookyItem({
    required this.imagePath,
    this.isCorrect = false,
    required this.id,
  });
}

// ------------------- SERVICES -------------------
class SoundService {
  final AudioPlayer _backgroundPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  Future<void> startBackgroundMusic() async {
    await _backgroundPlayer.setVolume(0.3);
    await _backgroundPlayer.setReleaseMode(ReleaseMode.loop);
    await _backgroundPlayer.play(AssetSource('audio/background.mp3'));
  }

  void playJumpScare() {
    _sfxPlayer.play(AssetSource('audio/jumpscare.mp3'));
  }

  void playWinSound() {
    _sfxPlayer.play(AssetSource('audio/win.mp3'));
  }

  void dispose() {
    _backgroundPlayer.dispose();
    _sfxPlayer.dispose();
  }
}

// ------------------- SCREENS -------------------
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Spooky Storybook',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const GameScreen()),
                );
              },
              child: const Text(
                'Start the Hunt!',
                style: TextStyle(fontSize: 24, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final SoundService _soundService = SoundService();
  bool _hasWon = false;

  final List<SpookyItem> _items = [
    SpookyItem(imagePath: 'assets/images/ghost.png', id: 1),
    SpookyItem(imagePath: 'assets/images/pumpkin.png', id: 2),
    SpookyItem(imagePath: 'assets/images/bat.png', id: 3),
    SpookyItem(imagePath: 'assets/images/ghost.png', id: 4),
    SpookyItem(imagePath: 'assets/images/pumpkin.png', id: 5),
    SpookyItem(imagePath: 'assets/images/candy.png', id: 6, isCorrect: true),
  ];

  @override
  void initState() {
    super.initState();
    _soundService.startBackgroundMusic();
  }

  @override
  void dispose() {
    _soundService.dispose();
    super.dispose();
  }

  void _onItemTapped(SpookyItem item) {
    if (_hasWon) return;

    if (item.isCorrect) {
      setState(() {
        _hasWon = true;
      });
      _soundService.playWinSound();
      _showWinDialog();
    } else {
      _soundService.playJumpScare();
    }
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.orange[800],
          title: const Text(
            "🎃 You Found It! 🎃",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "You found the Halloween candy! Happy Haunting!",
            style: TextStyle(color: Colors.white),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text("YAY!", style: TextStyle(color: Colors.white, fontSize: 18)),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find the Candy!'),
        backgroundColor: Colors.deepOrange,
      ),
      body: Container(
        color: const Color(0xFF10002B),
        child: Stack(
          children: _items.map((item) {
            return AnimatedSpookyItem(
              key: ValueKey(item.id),
              imagePath: item.imagePath,
              onTap: () => _onItemTapped(item),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ------------------- WIDGETS -------------------
class AnimatedSpookyItem extends StatefulWidget {
  final String imagePath;
  final VoidCallback onTap;
  final double size;

  const AnimatedSpookyItem({
    super.key,
    required this.imagePath,
    required this.onTap,
    this.size = 80.0,
  });

  @override
  State<AnimatedSpookyItem> createState() => _AnimatedSpookyItemState();
}

class _AnimatedSpookyItemState extends State<AnimatedSpookyItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;
  final Random _random = Random();

  Offset _currentPosition = Offset(
    Random().nextDouble() * 2 - 1,
    Random().nextDouble() * 2 - 1,
  );

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(seconds: _random.nextInt(5) + 5),
      vsync: this,
    );
    _setNewAnimation();
  }

  void _setNewAnimation() {
    final newPosition = Offset(
      _random.nextDouble() * 2 - 1,
      _random.nextDouble() * 2 - 1,
    );

    _animation = Tween<Offset>(
      begin: _currentPosition,
      end: newPosition,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _animation.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _currentPosition = newPosition;
          _controller.reset();
          _setNewAnimation();
          _controller.forward();
        });
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Align(
          alignment: Alignment(_animation.value.dx, _animation.value.dy),
          child: GestureDetector(
            onTap: widget.onTap,
            child: Image.asset(widget.imagePath, width: widget.size),
          ),
        );
      },
    );
  }
}