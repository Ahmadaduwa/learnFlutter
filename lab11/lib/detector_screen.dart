import 'dart:io';
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_tflite/flutter_tflite.dart';

class DetectorScreen extends StatefulWidget {
  final String title;
  final String modelPath;
  final String labelsPath;

  const DetectorScreen({
    super.key,
    required this.title,
    required this.modelPath,
    required this.labelsPath,
  });

  @override
  State<DetectorScreen> createState() => _DetectorScreenState();
}

class _DetectorScreenState extends State<DetectorScreen> {
  File? _image;
  List? _outputs;
  final _picker = ImagePicker();
  bool _loading = false;
  bool _modelLoaded = false;

  @override
  void initState() {
    super.initState();
    _loading = true;
    loadModel();
  }

  Future<void> loadModel() async {
    try {
      String? res = await Tflite.loadModel(
        model: widget.modelPath,
        labels: widget.labelsPath,
      );
      dev.log("Model Loaded: $res");
      setState(() {
        _loading = false;
        _modelLoaded = true;
      });
    } catch (e) {
      dev.log("Error loading model: $e");
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    Tflite.close();
    super.dispose();
  }

  pickImage(ImageSource source) async {
    try {
      var image = await _picker.pickImage(source: source);
      if (image == null) return;

      setState(() {
        _loading = true;
        _image = File(image.path);
      });
      classifyImage(_image!);
    } catch (e) {
      dev.log("Error picking image: $e");
      setState(() {
        _loading = false;
      });
    }
  }

  classifyImage(File image) async {
    if (!_modelLoaded) return;
    try {
      var output = await Tflite.runModelOnImage(
        path: image.path,
        numResults: 3,
        threshold: 0.1,
        imageMean: 127.5,
        imageStd: 127.5,
      );
      setState(() {
        _loading = false;
        _outputs = output;
      });
    } catch (e) {
      dev.log("Error identifying: $e");
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Container(
                width: MediaQuery.of(context).size.width,
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _image == null
                        ? Container(
                            height: 300,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Text('No image selected.'),
                            ),
                          )
                        : Container(
                            height: 300,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(_image!, fit: BoxFit.cover),
                            ),
                          ),
                    const SizedBox(height: 30),
                    _outputs != null && _outputs!.isNotEmpty
                        ? Column(
                            children: _outputs!.map((result) {
                              return Card(
                                elevation: 3,
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                child: ListTile(
                                  title: Text(
                                    "${result["label"]}",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  subtitle: Text(
                                    "Confidence: ${(result["confidence"] * 100).toStringAsFixed(1)}%",
                                  ),
                                  trailing: Text(
                                    "#${_outputs!.indexOf(result) + 1}",
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          )
                        : const Text("Waiting for image..."),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FloatingActionButton(
                          heroTag: "cam",
                          onPressed: () => pickImage(ImageSource.camera),
                          child: const Icon(Icons.camera_alt),
                        ),
                        const SizedBox(width: 20),
                        FloatingActionButton(
                          heroTag: "gal",
                          onPressed: () => pickImage(ImageSource.gallery),
                          child: const Icon(Icons.photo_library),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
