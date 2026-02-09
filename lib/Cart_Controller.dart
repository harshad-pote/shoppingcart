import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Esp32CarControlScreen extends StatefulWidget {
  const Esp32CarControlScreen({super.key});

  @override
  State<Esp32CarControlScreen> createState() =>
      _Esp32CarControlScreenState();
}

class _Esp32CarControlScreenState
    extends State<Esp32CarControlScreen> {
  final String esp32CarIp =
      "http://192.168.22.156";

  Future<void> sendCommand(String command) async {
    try {
      await http.get(Uri.parse("$esp32CarIp/$command"));
    } catch (e) {
      debugPrint("ESP32 error: $e");
    }
  }

  Widget controlButton({
    required String text,
    required String command,
    required IconData icon,
    Color color = Colors.blue,
  }) {
    return InkWell(
      onTap: () => sendCommand(command),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 6),
            Text(
              text,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget stopButton() {
    return InkWell(
      onTap: () => sendCommand("stop"),
      child: Container(
        width: 100,
        height: 100,
        decoration: const BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.stop,
            color: Colors.white, size: 42),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("ESP32 Control")),
      body: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          controlButton(
            text: "FORWARD",
            command: "backward",
            icon: Icons.arrow_upward,
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              controlButton(
                text: "LEFT",
                command: "right",
                icon: Icons.arrow_back,
                color: Colors.purple,
              ),
              const SizedBox(width: 30),
              stopButton(),
              const SizedBox(width: 30),
              controlButton(
                text: "RIGHT",
                command: "left",
                icon: Icons.arrow_forward,
                color: Colors.purple,
              ),
            ],
          ),
          const SizedBox(height: 30),
          controlButton(
            text: "BACKWARD",
            command: "forward",
            icon: Icons.arrow_downward,
          ),
        ],
      ),
    );
  }
}
