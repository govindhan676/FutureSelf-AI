import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  CameraController? cameraController;
  late stt.SpeechToText speech;
  late FlutterTts tts;

  bool isListening = false;
  String userText = "Start speaking...";
  String botText = "";

  late AnimationController micAnim;
  late AnimationController waveAnim;
  late AnimationController robotAnim;

  @override
  void initState() {
    super.initState();

    initCamera();

    speech = stt.SpeechToText();
    tts = FlutterTts();

    micAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..repeat(reverse: true);

    waveAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    robotAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  Future initCamera() async {
    cameraController = CameraController(cameras[0], ResolutionPreset.medium);
    await cameraController!.initialize();
    setState(() {});
  }

  Future startListening() async {
    bool available = await speech.initialize();

    if (available) {
      setState(() => isListening = true);

      speech.listen(onResult: (result) {
        setState(() {
          userText = result.recognizedWords;
        });

        if (result.finalResult) {
          generateReply(userText);
        }
      });
    }
  }

  void stopListening() {
    speech.stop();
    setState(() => isListening = false);
  }

  Future generateReply(String input) async {
    String reply;

    if (input.toLowerCase().contains("sad")) {
      reply = "I understand how you feel 😔 Stay strong. I'm here for you ❤️";
    } else {
      reply = "Hey machi 😎 I'm always here to talk!";
    }

    setState(() => botText = "");

    for (int i = 0; i < reply.length; i++) {
      await Future.delayed(const Duration(milliseconds: 15));
      setState(() {
        botText += reply[i];
      });
    }

    await tts.speak(reply);
  }

  @override
  void dispose() {
    micAnim.dispose();
    waveAnim.dispose();
    robotAnim.dispose();
    cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🌌 BACKGROUND
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/bg.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 10),
                const Text(
                  "FutureSelf AI 🤖",
                  style: TextStyle(
                      color: Colors.yellow,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // 🎥 CAMERA PANEL
                    Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Container(
                          width: 260,
                          height: 180,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.cyan, width: 2),
                          ),
                          child: cameraController != null &&
                                  cameraController!.value.isInitialized
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: CameraPreview(cameraController!),
                                )
                              : const Center(
                                  child: CircularProgressIndicator()),
                        ),

                        // 🎤 MIC + WAVE
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedBuilder(
                              animation: waveAnim,
                              builder: (_, __) {
                                return Container(
                                  height: 10,
                                  width: 200,
                                  color:
                                      Colors.pink.withOpacity(waveAnim.value),
                                );
                              },
                            ),
                            ScaleTransition(
                              scale:
                                  Tween(begin: 0.8, end: 1.3).animate(micAnim),
                              child: const Icon(Icons.mic,
                                  color: Colors.white, size: 40),
                            ),
                          ],
                        )
                      ],
                    ),

                    // 🤖 ROBOT PANEL
                    Container(
                      width: 260,
                      height: 260,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.blueAccent),
                      ),
                      child: Column(
                        children: [
                          AnimatedBuilder(
                            animation: robotAnim,
                            builder: (_, __) {
                              return Transform.scale(
                                scale: 1 + (robotAnim.value * 0.1),
                                child: const Icon(
                                  Icons.smart_toy,
                                  size: 80,
                                  color: Colors.cyan,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "FutureSelf AI is speaking...",
                            style: TextStyle(color: Colors.cyan),
                          ),
                          const SizedBox(height: 10),

                          // 💬 CHAT BOX
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  Text("You: $userText",
                                      style:
                                          const TextStyle(color: Colors.white)),
                                  const SizedBox(height: 10),
                                  Text(botText,
                                      style: const TextStyle(
                                          color: Colors.greenAccent)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: isListening ? stopListening : startListening,
                  child: Text(isListening ? "Stop" : "Talk 🎤"),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
