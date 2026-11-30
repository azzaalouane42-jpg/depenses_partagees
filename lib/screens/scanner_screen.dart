import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

// Cette classe représente la page du scanner
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {

  final ImagePicker picker = ImagePicker();

  String texteReconnu = '';
  bool chargement = false;

  // Scanner le ticket avec la caméra
  Future<void> scannerTicket() async {

    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
    );

    if (image == null) return;

    setState(() {
      chargement = true;
      texteReconnu = '';
    });

    final TextRecognizer recognizer =
    TextRecognizer(script: TextRecognitionScript.latin);

    try {
      final InputImage inputImage =
      InputImage.fromFilePath(image.path);

      final RecognizedText resultat =
      await recognizer.processImage(inputImage);

      setState(() {
        texteReconnu = resultat.text;
        chargement = false;
      });

    } catch (e) {
      setState(() {
        texteReconnu = 'Erreur : $e';
        chargement = false;
      });
    } finally {
      await recognizer.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FC),

      appBar: AppBar(
        title: const Text('Scanner un ticket'),
        backgroundColor: const Color(0xFF9B59B6),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            const Icon(
              Icons.receipt_long,
              size: 80,
              color: Color(0xFF9B59B6),
            ),

            const SizedBox(height: 20),

            const Text(
              'Scanner votre ticket',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: chargement ? null : scannerTicket,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Prendre une photo'),
            ),
            const SizedBox(height: 20),

            if (chargement)
              const CircularProgressIndicator(),

            if (texteReconnu.isNotEmpty)
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      texteReconnu,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}