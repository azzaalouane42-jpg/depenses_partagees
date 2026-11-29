import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'scanner_screen.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}
class _ExpensesScreenState extends State<ExpensesScreen> {
  final TextEditingController nomController = TextEditingController();
  final TextEditingController montantController = TextEditingController();

  //récupérer les groupes de l'utilisateur
  Stream<QuerySnapshot<Map<String, dynamic>>> get groupesStream {
    User? utilisateur = FirebaseAuth.instance.currentUser;

    if (utilisateur == null) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(utilisateur.uid)
        .collection('groups')
        .snapshots();
  }
  //récupérer les dépenses de l'utilisateur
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
  //ajouter une dépense
  Future<void> enregistrerDepense({
    required String nom,
    required double montant,
    required String groupeId,
    required String groupeNom,
    required String payeur,
    required List<String> participants,
  }) async {
    User? utilisateur = FirebaseAuth.instance.currentUser;

    if (utilisateur == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(utilisateur.uid)
        .collection('expenses')
        .add({
      'nom': nom,
      'montant': montant,
      'groupeId': groupeId,
      'groupeNom': groupeNom,
      'payeur': payeur,
      'participants': participants,
      'dateCreation': Timestamp.now(),
    });
  }
  //afficher le formulaire d'ajout
  void afficherFormulaireDepense() {
    String? groupeSelectionneId;
    String? groupeSelectionneNom;
    String? payeurSelectionne;

    List<String> membresGroupe = [];
    List<String> participantsSelectionnes = [];

    nomController.clear();
    montantController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Ajouter une dépense'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    //nom de la dépense
                    TextField(
                      controller: nomController,
                      decoration: const InputDecoration(
                        labelText: 'Nom de la dépense',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 15),

                    //choisir le groupe
                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: groupesStream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }
                        if (!snapshot.hasData ||
                            snapshot.data!.docs.isEmpty) {
                          return const Text('Aucun groupe disponible');
                        }
                        final groupes = snapshot.data!.docs;

                        return DropdownButtonFormField<String>(
                          initialValue: groupeSelectionneId,
                          decoration: const InputDecoration(
                            labelText: 'Choisir un groupe',
                            border: OutlineInputBorder(),
                          ),
                          items: groupes.map((groupe) {
                            return DropdownMenuItem<String>(
                              value: groupe.id,
                              child: Text(groupe.data()['nom'] ?? ''),
                            );
                          }).toList(),
                          onChanged: (valeur) {
                            setDialogState(() {
                              groupeSelectionneId = valeur;

                              if (valeur != null) {
                                final groupe = groupes.firstWhere(
                                      (g) => g.id == valeur,
                                );
                                groupeSelectionneNom =
                                    groupe.data()['nom'] ?? '';

                                membresGroupe = List<String>.from(
                                  groupe.data()['membres'] ?? [],
                                );
                              } else {
                                groupeSelectionneNom = null;
                                membresGroupe = [];
                              }
                              payeurSelectionne = null;
                              participantsSelectionnes = [];
                            });
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 15),

                    //hoisir la personne qui a payé
                    DropdownButtonFormField<String>(
                      initialValue: payeurSelectionne,
                      decoration: const InputDecoration(
                        labelText: 'Qui a payé ?',
                        border: OutlineInputBorder(),
                      ),
                      items: membresGroupe.map((membre) {
                        return DropdownMenuItem<String>(
                          value: membre,
                          child: Text(membre),
                        );
                      }).toList(),
                      onChanged: (valeur) {
                        setDialogState(() {
                          payeurSelectionne = valeur;
                        });
                      },
                    ),
                    const SizedBox(height: 15),
                    //choisir les participants
                    const Text(
                      'Qui participe à la dépense ?',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ...membresGroupe.map((membre) {
                      return CheckboxListTile(
                        title: Text(membre),
                        value: participantsSelectionnes.contains(membre),
                        onChanged: (valeur) {
                          setDialogState(() {
                            if (valeur == true) {
                              participantsSelectionnes.add(membre);
                            } else {
                              participantsSelectionnes.remove(membre);
                            }
                          });
                        },
                      );
                    }),
                    const SizedBox(height: 15),
                    //montant de la dépense
                    TextField(
                      controller: montantController,
                      keyboardType:
                      const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Montant (DT)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                //bouton annuler
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Annuler'),
                ),
                // bouton ajouter
                ElevatedButton(
                  onPressed: () async {
                    String nom = nomController.text.trim();

                    double? montant = double.tryParse(
                      montantController.text.trim().replaceAll(',', '.'),
                    );
                    if (nom.isEmpty ||
                        montant == null ||
                        montant <= 0 ||
                        groupeSelectionneId == null ||
                        payeurSelectionne == null ||
                        participantsSelectionnes.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Veuillez remplir tous les champs'),
                        ),
                      );
                      return;
                    }
                    //récupérer le gestionnaire des messages
                    final messenger = ScaffoldMessenger.of(context);

                    try {
                      await enregistrerDepense(
                        nom: nom,
                        montant: montant,
                        groupeId: groupeSelectionneId!,
                        groupeNom: groupeSelectionneNom ?? '',
                        payeur: payeurSelectionne!,
                        participants: participantsSelectionnes,
                      );
                      if (!dialogContext.mounted) return;

                      Navigator.pop(dialogContext);

                      if (!mounted) return;

                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Dépense ajoutée avec succès'),
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;

                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Erreur : $e'),
                        ),
                      );
                    }
                  },
                  child: const Text('Ajouter'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Supprimer une dépense
  Future<void> supprimerDepense(String id) async {
    User? utilisateur = FirebaseAuth.instance.currentUser;

    if (utilisateur == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(utilisateur.uid)
        .collection('expenses')
        .doc(id)
        .delete();
  }

  @override
  void dispose() {
    nomController.dispose();
    montantController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FC),

      appBar: AppBar(
        title: const Text('Mes dépenses'),
        backgroundColor: const Color(0xFF9B59B6),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.document_scanner),
            tooltip: 'Scanner un ticket',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ScannerScreen(),
                ),
              );
            },
          ),
        ],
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
              child: Text('Aucune dépense pour le moment'),
            );
          }
          final depenses = snapshot.data!.docs;

          return ListView.builder(
            itemCount: depenses.length,
            itemBuilder: (context, index) {
              final depense = depenses[index];
              final donnees = depense.data();

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF9B59B6),
                    child: Icon(
                      Icons.money,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(donnees['nom'] ?? ''),
                  subtitle: Text(
                    'Groupe : ${donnees['groupeNom'] ?? ''}\n'
                        'Montant : ${donnees['montant'] ?? 0} DT\n'
                        'Payé par : ${donnees['payeur'] ?? 'Non précisé'}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      supprimerDepense(depense.id);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF9B59B6),
        foregroundColor: Colors.white,
        onPressed: afficherFormulaireDepense,
        child: const Icon(Icons.add),
      ),
    );
  }
}