import 'package:flutter/material.dart';

void main(List<String> args) {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: HomePage());
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late Animation animation;
  late AnimationController controller;

  int score = 0;
  double maxHeight = 0;
  double maxWidth = 0;
  double vPos = 0;
  double hPos = 0;
  double batposition = 0;
  int speedLevel = 2;

  Direction vDir = Direction.down;
  Direction hDir = Direction.right;

  bool isStopped = false;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 100),
    );

    animation = Tween(begin: 1, end: 1000).animate(controller);

    animation.addListener(() {
      setState(() {
        hDir == Direction.right ? hPos += speedLevel : hPos -= speedLevel;
        vDir == Direction.down ? vPos += speedLevel : vPos -= speedLevel;
      });
      if (hDir == Direction.right && hPos == maxWidth - 50) {
        hDir = Direction.left;
      }
      if (hDir == Direction.left && hPos == 0) {
        hDir = Direction.right;
      }
      if (vDir == Direction.down && vPos >= maxHeight - 100) {
        if (hPos >= batposition && hPos <= batposition + 100) {
          // speedLevel = speedLevel + 1;
          vDir = Direction.up;
          score++;
          print('speed level -> $speedLevel');
          print('score -> $score');
        } else {
          controller.stop();
          showGameOverDialog();
        }
      }
      if (vDir == Direction.up && vPos == 0) {
        vDir = Direction.down;
      }
    });

    controller.forward();
  }

  void restart() {
    hPos = 0;
    vPos = 0;
    score = 1;
    vDir = Direction.down;
    hDir = Direction.right;
    isStopped = false;
    controller.forward();
  }

  Future<void> showGameOverDialog() async {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog.adaptive(
            title: Text('Unfortunately!'),
            content: Text('Game Over!'),
            actions: [
              MaterialButton(
                onPressed: () {
                  Navigator.pop(context);
                  restart();
                },
                child: Text('Restart'),
              ),
            ],
          ),
    );
  }

  void playPause() {
    setState(() {
      isStopped ? controller.forward() : controller.stop();
      isStopped = !isStopped;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tennis Game'),
        leading: IconButton(
          onPressed: playPause,
          icon: isStopped ? Icon(Icons.play_arrow_rounded) : Icon(Icons.pause),
        ),
        actions: [TextButton(onPressed: restart, child: Text('Restart'))],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            maxHeight = constraints.maxHeight;
            maxWidth = constraints.maxWidth;
            return SizedBox.expand(
              child: Stack(
                children: [
                  Positioned(right: 20, child: Text('Score: $score')),
                  Positioned(left: hPos, top: vPos, child: Ball()),
                  Positioned(
                    bottom: 0,
                    left: batposition,
                    child: GestureDetector(
                      onHorizontalDragUpdate: (details) {
                        setState(() {
                          if (batposition >= 0) {
                            batposition += details.delta.dx;
                          } else {
                            batposition = 0;
                          }
                          if (batposition <= maxWidth - 100) {
                            batposition += details.delta.dx;
                          } else {
                            batposition = maxWidth - 100;
                          }
                        });
                      },
                      child: Container(
                        height: 50,
                        width: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Colors.blue, Colors.yellow],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class Ball extends StatelessWidget {
  const Ball({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      width: 50,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [Colors.white, const Color.fromARGB(255, 50, 193, 24)],
        ),
        shape: BoxShape.circle,
      ),
    );
  }
}

enum Direction { up, down, left, right }
