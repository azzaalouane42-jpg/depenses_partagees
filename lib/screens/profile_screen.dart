import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  //récupérer l'utilisateur connecté
  final user = FirebaseAuth.instance.currentUser;

  //déconnexion de l'utilisateur
  Future<void> _deconnexion() async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Déconnexion réussie'),
        ),
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'Erreur lors de la déconnexion'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FC),
      //barre supérieure
      appBar: AppBar(
        title: const Text('Mon Profil'),
        backgroundColor: const Color(0xFF9B59B6),
        foregroundColor: Colors.white,
      ),
      //contenu de la page
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 30),
            //photo de profil
            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFFE8D5F0),
              child: Icon(
                Icons.person,
                size: 60,
                color: Color(0xFF9B59B6),
              ),
            ),
            const SizedBox(height: 20),
            //titre
            const Text(
              'Mon compte',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            //nnformations de l'utilisateur
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.email,
                  color: Color(0xFF9B59B6),
                ),
                title: const Text('Adresse e-mail'),
                subtitle: Text(
                  user?.email ?? 'Email non disponible',
                ),
              ),
            ),
            const SizedBox(height: 30),
            //bouton de déconnexion
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _deconnexion,
                icon: const Icon(Icons.logout),
                label: const Text('Déconnexion'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9B59B6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}