import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

void main() {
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

/* ================= HOME PAGE ================= */

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3F6),
      appBar: AppBar(
        title: const Text("HerbAura 🌿"),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          children: [
            featureCard(
              context,
              Icons.camera_alt,
              "Identify Plant",
              const CameraPage(),
            ),
            featureCard(
              context,
              Icons.healing,
              "Seasonal Diseases",
              const InfoPage(
                title: "Seasonal Diseases",
                description:
                    "Herbal remedies for common seasonal illnesses.",
              ),
            ),
            featureCard(
              context,
              Icons.restaurant,
              "Recipes",
              const InfoPage(
                title: "Herbal Recipes",
                description:
                    "Healthy recipes prepared using medicinal herbs.",
              ),
            ),
            featureCard(
              context,
              Icons.self_improvement,
              "Self Care & Wellness",
              const InfoPage(
                title: "Self Care & Wellness",
                description:
                    "Natural wellness tips using herbs.",
              ),
            ),
            featureCard(
              context,
              Icons.medical_services,
              "First Aid with Herbs",
              const InfoPage(
                title: "First Aid with Herbs",
                description:
                    "Emergency herbal first aid information.",
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget featureCard(
    BuildContext context,
    IconData icon,
    String title,
    Widget page,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Colors.green),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ================= CAMERA PAGE ================= */

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  File? image;
  Map<String, dynamic>? result;
  bool loading = false;

  final ImagePicker picker = ImagePicker();

  // 🔴 CHANGE IP IF NEEDED
  final String backendUrl = "http://192.168.43.187:8000/scan_plant";

  Future<void> scanPlant() async {
    final XFile? photo =
        await picker.pickImage(source: ImageSource.camera);

    if (photo == null) return;

    setState(() {
      image = File(photo.path);
      loading = true;
      result = null;
    });

    var request =
        http.MultipartRequest("POST", Uri.parse(backendUrl));

    request.files.add(
      await http.MultipartFile.fromPath("image", photo.path),
    );

    var response = await request.send();

    if (response.statusCode == 200) {
      final responseData =
          await response.stream.bytesToString();
      result = json.decode(responseData);
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Identify Plant"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              if (image != null)
                Image.file(image!, height: 250),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: scanPlant,
                icon: const Icon(Icons.camera_alt),
                label: const Text("Scan Plant"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
              ),

              const SizedBox(height: 20),

              if (loading)
                const CircularProgressIndicator(),

              if (result != null) ...[
                const SizedBox(height: 20),
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Plant Name: ${result!["plant_name"]}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "Confidence: ${result!["confidence"]}%",
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/* ================= INFO PAGE ================= */

class InfoPage extends StatelessWidget {
  final String title;
  final String description;

  const InfoPage({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.green,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}
