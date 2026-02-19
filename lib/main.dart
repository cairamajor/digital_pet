import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});

  @override
  State<DigitalPetApp> createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {

  String petName = "Your Pet";
  int happinessLevel = 50; // 0..100
  int hungerLevel = 50; // 0..100

  final TextEditingController _nameController = TextEditingController();

  Timer? _hungerTimer;
  Timer? _winTimer;

  Duration _happyStreak = Duration.zero;

  bool _gameOver = false;
  bool _winner = false;

  @override
  void initState() {
    super.initState();

    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_gameOver || _winner) return;
      _increaseHunger(5);
    });

    _winTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_gameOver || _winner) return;

      setState(() {
        if (happinessLevel > 80) {
          _happyStreak += const Duration(seconds: 1);
        } else {
          _happyStreak = Duration.zero;
        }
      });

      if (_happyStreak >= const Duration(minutes: 3)) {
        _triggerWin();
      }
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  int _clamp100(int v) => v.clamp(0, 100);

  Color _moodColor(int happiness) {
    if (happiness > 70) return Colors.green;
    if (happiness >= 30) return Colors.yellow;
    return Colors.red;
  }

  String _moodText(int happiness) {
    if (happiness > 70) return "Happy";
    if (happiness >= 30) return "Neutral";
    return "Unhappy";
  }

  IconData _moodIcon(int happiness) {
    if (happiness > 70) return Icons.sentiment_satisfied_alt;
    if (happiness >= 30) return Icons.sentiment_neutral;
    return Icons.sentiment_dissatisfied;
  }

  void _showBlockingDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  
  void _setPetName() {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) return;

    setState(() {
      petName = newName;
      _nameController.clear();
    });
  }

  void _playWithPet() {
    if (_gameOver || _winner) return;

    setState(() {
      happinessLevel = _clamp100(happinessLevel + 10);
    });

    _updateHungerAfterPlay();
    _checkLoss();
  }

  void _feedPet() {
    if (_gameOver || _winner) return;

    setState(() {
      hungerLevel = _clamp100(hungerLevel - 10);
    });

    _updateHappinessAfterFeed();
    _checkLoss();
  }

  void _updateHappinessAfterFeed() {
    setState(() {
      if (hungerLevel < 30) {
        happinessLevel = _clamp100(happinessLevel - 20);
      } else {
        happinessLevel = _clamp100(happinessLevel + 10);
      }
    });
  }

  void _updateHungerAfterPlay() {
    setState(() {
      hungerLevel = _clamp100(hungerLevel + 5);
      if (hungerLevel >= 100) {
        hungerLevel = 100;
        happinessLevel = _clamp100(happinessLevel - 20);
      }
    });
  }

  void _increaseHunger(int amount) {
    setState(() {
      hungerLevel = _clamp100(hungerLevel + amount);

      
      if (hungerLevel >= 100) {
        hungerLevel = 100;
        happinessLevel = _clamp100(happinessLevel - 20);
      }
    });

    _checkLoss();
  }


  void _checkLoss() {
    if (_gameOver || _winner) return;

    // Loss
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      _triggerGameOver();
    }
  }

  void _triggerGameOver() {
    setState(() {
      _gameOver = true;
    });
    _showBlockingDialog("Game Over", "$petName is too hungry and unhappy.");
  }

  void _triggerWin() {
    setState(() {
      _winner = true;
    });
    _showBlockingDialog("You Win", "$petName stayed very happy for 3 minutes!");
  }

  void _resetGame() {
    setState(() {
      petName = "Your Pet";
      happinessLevel = 50;
      hungerLevel = 50;
      _happyStreak = Duration.zero;
      _gameOver = false;
      _winner = false;
      _nameController.clear();
    });
  }

  String _formatStreak(Duration d) {
    final s = d.inSeconds;
    final mm = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return "$mm:$ss";
  }

  @override
  Widget build(BuildContext context) {
    final mood = _moodText(happinessLevel);
    final streak = _formatStreak(_happyStreak);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Digital Pet"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            children: [
              // Name customization
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: "Enter pet name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _setPetName,
                    child: const Text("Set Name"),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Text(
                "Name: $petName",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              // Mood indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Mood: $mood", style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Icon(_moodIcon(happinessLevel)),
                ],
              ),

              const SizedBox(height: 14),

              // Pet image
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  _moodColor(happinessLevel),
                  BlendMode.modulate,
                ),
                child: Image.asset(
                  "assets/pet_image.png",
                  height: 180,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 18),

              Text("Happiness Level: $happinessLevel", style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 8),
              Text("Hunger Level: $hungerLevel", style: const TextStyle(fontSize: 18)),

              const SizedBox(height: 12),

              
              Text(
                "Win Timer $streak / 03:00",
                style: const TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _playWithPet,
                child: const Text("Play with Your Pet"),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _feedPet,
                child: const Text("Feed Your Pet"),
              ),

              const SizedBox(height: 18),

              OutlinedButton(
                onPressed: _resetGame,
                child: const Text("Reset"),
              ),

              const SizedBox(height: 10),

              if (_gameOver)
                const Text("GAME OVER", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              if (_winner)
                const Text("YOU WIN!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
