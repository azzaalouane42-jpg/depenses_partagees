import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


//cette classe représente l'écran des soldes
class SoldesScreen extends StatefulWidget {
  const SoldesScreen({super.key});

  @override
  State<SoldesScreen> createState() => _SoldesScreenState();
}

class _SoldesScreenState extends State<SoldesScreen> {

  //récupérer les dépenses depuis Firebase
  Stream<QuerySnapshot<Map<String, dynamic>>> get depensesStream {
    User? utilisateur = FirebaseAuth.instance.currentUser;

    if (utilisateur == null) {
      return const Stream.empty();
    }
    return FirebaseFirestore.instance
        .collection('users')
        .doc(utilisateur.uid)
        .collection('expenses')
        .snapshots();
  }
  //calculer les soldes de chaque membre
  Map<String, double> calculerSoldes(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> depenses) {

    Map<String, double> soldes = {};

    for (var depense in depenses) {
      final donnees = depense.data();

      String payeur = donnees['payeur'] ?? '';
      double montant = (donnees['montant'] as num).toDouble();

      List<String> participants =
      List<String>.from(donnees['participants'] ?? []);

      if (participants.isEmpty) continue;

      double part = montant / participants.length;

      //ajouter le montant payé
      soldes[payeur] = (soldes[payeur] ?? 0) + montant;

      //soustraire la part de chaque participant
      for (String membre in participants) {
        soldes[membre] = (soldes[membre] ?? 0) - part;
      }
    }
    return soldes;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FC),

      appBar: AppBar(
        title: const Text('Mes Soldes'),
        backgroundColor: const Color(0xFF9B59B6),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: depensesStream,
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Aucune dépense disponible'),
            );
          }
          final depenses = snapshot.data!.docs;
          final soldes = calculerSoldes(depenses);

          if (soldes.isEmpty) {
            return const Center(
              child: Text('Aucun solde disponible'),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(15),
            children: [
              const Text(
                'Situation des soldes',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF9B59B6),
                ),
              ),
              const SizedBox(height: 15),
              ...soldes.entries.map((entry) {
                bool positif = entry.value >= 0;
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: positif
                          ? Colors.green
                          : Colors.red,
                      child: Icon(
                        positif ? Icons.arrow_upward : Icons.arrow_downward,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      entry.key,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      positif
                          ? 'Cette personne doit recevoir'
                          : 'Cette personne doit payer',
                    ),
                    trailing: Text(
                      '${entry.value.abs().toStringAsFixed(2)} DT',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: positif ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ],
          );
        },
      ),
    );
  }
}