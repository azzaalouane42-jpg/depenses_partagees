import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RemboursementsScreen extends StatelessWidget {
  const RemboursementsScreen({super.key});

  // Récupérer les dépenses depuis Firebase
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

  // Calculer les remboursements
  List<Map<String, dynamic>> calculerRemboursements(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> depenses,
      ) {
    Map<String, Map<String, double>> soldesGroupes = {};
    Map<String, String> nomsGroupes = {};

    for (var depense in depenses) {
      final donnees = depense.data();

      String groupeId = donnees['groupeId'] ?? '';
      String groupeNom = donnees['groupeNom'] ?? '';
      String payeur = donnees['payeur'] ?? '';

      double montant =
      (donnees['montant'] as num).toDouble();

      List<String> participants =
      List<String>.from(donnees['participants'] ?? []);

      if (participants.isEmpty || payeur.isEmpty) continue;

      double part = montant / participants.length;

      soldesGroupes.putIfAbsent(groupeId, () => {});
      nomsGroupes[groupeId] = groupeNom;

      // Ajouter le montant payé
      soldesGroupes[groupeId]![payeur] =
          (soldesGroupes[groupeId]![payeur] ?? 0) + montant;

      // Soustraire la part de chaque participant
      for (String membre in participants) {
        soldesGroupes[groupeId]![membre] =
            (soldesGroupes[groupeId]![membre] ?? 0) - part;
      }
    }

    List<Map<String, dynamic>> remboursements = [];

    // Trouver les personnes qui doivent payer et recevoir
    soldesGroupes.forEach((groupeId, soldes) {
      List<Map<String, dynamic>> debiteurs = [];
      List<Map<String, dynamic>> crediteurs = [];

      soldes.forEach((nom, solde) {
        double montant = double.parse(solde.toStringAsFixed(2));

        if (montant < -0.01) {
          debiteurs.add({
            'nom': nom,
            'montant': -montant,
          });
        } else if (montant > 0.01) {
          crediteurs.add({
            'nom': nom,
            'montant': montant,
          });
        }
      });

      int i = 0;
      int j = 0;

      // Associer les débiteurs aux créanciers
      while (i < debiteurs.length && j < crediteurs.length) {
        double montant = debiteurs[i]['montant'] <
            crediteurs[j]['montant']
            ? debiteurs[i]['montant']
            : crediteurs[j]['montant'];

        montant = double.parse(montant.toStringAsFixed(2));

        if (montant > 0) {
          remboursements.add({
            'groupe': nomsGroupes[groupeId] ?? '',
            'payeur': debiteurs[i]['nom'],
            'receveur': crediteurs[j]['nom'],
            'montant': montant,
          });
        }

        debiteurs[i]['montant'] =
            double.parse((debiteurs[i]['montant'] - montant).toStringAsFixed(2));

        crediteurs[j]['montant'] =
            double.parse((crediteurs[j]['montant'] - montant).toStringAsFixed(2));

        if (debiteurs[i]['montant'] < 0.01) {
          i++;
        }

        if (crediteurs[j]['montant'] < 0.01) {
          j++;
        }
      }
    });

    return remboursements;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FC),

      appBar: AppBar(
        title: const Text('Remboursements'),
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
          if (snapshot.hasError) {
            return const Center(
              child: Text('Erreur de chargement'),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Aucun remboursement disponible'),
            );
          }
          final remboursements =
          calculerRemboursements(snapshot.data!.docs);

          if (remboursements.isEmpty) {
            return const Center(
              child: Text('Aucun remboursement nécessaire'),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(15),

            children: [

              const Text(
                'Qui doit payer qui ?',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF9B59B6),
                ),
              ),
              const SizedBox(height: 15),

              ...remboursements.map((remboursement) {

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),

                  child: Padding(
                    padding: const EdgeInsets.all(12),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [

                        Text(
                          'Groupe : ${remboursement['groupe']}',
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 10),

                        Row(
                          children: [
                            const Icon(
                              Icons.person,
                              color: Colors.red,
                            ),
                            const SizedBox(width: 8),

                            Expanded(
                              child: Text(
                                remboursement['payeur'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward,
                              color: Color(0xFF9B59B6),
                            ),
                            const SizedBox(width: 8),

                            const Icon(
                              Icons.person,
                              color: Colors.green,
                            ),
                            Expanded(
                              child: Text(
                                remboursement['receveur'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Center(
                          child: Text(
                            '${remboursement['montant'].toStringAsFixed(2)} DT',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF9B59B6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),

                        const Center(
                          child: Text(
                            'Montant à rembourser',
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}