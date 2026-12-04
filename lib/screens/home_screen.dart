import 'package:material_ui/material_ui.dart';
import 'create_group_screen.dart';
import 'groups_screen.dart';
import 'expenses_screen.dart';
import 'soldes_screen.dart';
import 'remboursements_screen.dart';
import 'profile_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

//cette classe représente la page d'accueil
class HomeScreen extends StatefulWidget  {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen>{

  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FC),
      //barre de navigation en bas
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF9B59B6),
        unselectedItemColor: Colors.grey,
        currentIndex: 0,

        onTap: (index) {
          if (index == 1) {
            Navigator.push(context,
              MaterialPageRoute(
                builder: (context) => const GroupsScreen(),
              ),
            );
          }
          if (index == 2) {
            Navigator.push(context,
              MaterialPageRoute(
                builder: (context) => const ExpensesScreen(),
              ),
            );
          }
          if (index == 3) {
            Navigator.push(context,
              MaterialPageRoute(
                builder: (context) => const SoldesScreen(),
              ),
            );
          }
          if (index == 4) {
            Navigator.push(context,
              MaterialPageRoute(
                builder: (context) => const RemboursementsScreen(),
              ),
            );
          }
          if (index == 5){
            Navigator.push(context,
              MaterialPageRoute(
                builder: (context) => const ProfileScreen(),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group),
            label: 'Groupes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.wallet),
            label: 'Dépenses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Soldes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz),
            label: 'Remboursements',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
      //barre supérieur de la page
      appBar: AppBar(
        title: const Text('Dépenses Partagées'),
        backgroundColor: const Color(0xFF9B59B6),
        foregroundColor: Colors.white,
      ),
      //contenu principale de la page
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //Mmessage de bienvenue
            const Text('Bienvenue !👋',
              style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold,),
            ),
            const SizedBox(height: 20),
            //carte du nombre de groupes
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF9B59B6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(FirebaseAuth.instance.currentUser!.uid)
                    .collection('groups')
                    .snapshots(),
                builder: (context, snapshot) {
                  final nombreGroupes = snapshot.data?.docs.length ?? 0;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nombre de groupes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$nombreGroupes groupes',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            //carte des dépenses du mois
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: () {
                final utilisateur = FirebaseAuth.instance.currentUser;

                if (utilisateur == null) {
                  return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
                }
                final maintenant = DateTime.now();
                final debutMois = DateTime(maintenant.year, maintenant.month, 1);
                final debutMoisSuivant =
                DateTime(maintenant.year, maintenant.month + 1, 1);

                return FirebaseFirestore.instance
                    .collection('users')
                    .doc(utilisateur.uid)
                    .collection('expenses')
                    .where(
                  'dateCreation',
                  isGreaterThanOrEqualTo: Timestamp.fromDate(debutMois),
                )
                    .where(
                  'dateCreation',
                  isLessThan: Timestamp.fromDate(debutMoisSuivant),
                )
                    .snapshots();
              }(),
              builder: (context, snapshot) {
                double total = 0;

                final depenses = snapshot.data?.docs ?? [];

                for (var depense in depenses) {
                  total +=
                      (depense.data()['montant'] as num?)?.toDouble() ?? 0;
                }
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dépenses du mois',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${total.toStringAsFixed(3)} DT',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF9B59B6),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

             ElevatedButton.icon(
              //action du bouton
              onPressed:(){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateGroupScreen(),
                  ),
                );
              },
              //icone du bouton
              icon:const Icon(Icons.group_add),
              
              //texte du bouton
              label: const Text('Créer un groupe'),
              //style du bouton
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9B59B6),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15),),
              ),
            ),
          ],
        ),
      ),
    );
  }
}