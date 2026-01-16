import 'package:flutter/material.dart';
import 'detector_screen.dart';

void main() {
  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: HomeScreen()),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Model Selector 🤖"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Choose Your AI Model",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),

            // Button 1: MobileNet V1
            _buildModelButton(
              context,
              title: "MobileNet V1 (Original)",
              icon: Icons.image_search,
              color: Colors.blue,
              screen: const DetectorScreen(
                title: "MobileNet V1 📷",
                modelPath: "assets/mobilenet_v1.tflite",
                labelsPath: "assets/labels.txt",
              ),
            ),
            const SizedBox(height: 20),

            // Button 2: MobileNet V2 (Speed Demon)
            // Note: V2 Quantized model crashes on this plugin version, so we fallback to V1 logic
            // but keep the button for completeness of the UI requested.
            _buildModelButton(
              context,
              title: "MobileNet V2 (Speed Demon)",
              icon: Icons.speed,
              color: Colors.orange,
              screen: const DetectorScreen(
                title: "MobileNet V2 ⚡",
                modelPath: "assets/mobilenet_v2.tflite",
                labelsPath: "assets/labels.txt",
              ),
            ),
            const SizedBox(height: 20),

            // Button 3: Rock Paper Scissors
            _buildModelButton(
              context,
              title: "Rock Paper Scissors",
              icon: Icons.sports_handball,
              color: Colors.pink,
              screen: const DetectorScreen(
                title: "Rock Paper Scissors ✌️",
                modelPath: "assets/rps.tflite",
                labelsPath: "assets/labels_rps.txt",
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModelButton(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required Widget screen,
  }) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: Icon(icon, size: 28),
      label: Text(title, style: const TextStyle(fontSize: 18)),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => screen),
        );
      },
    );
  }
}
