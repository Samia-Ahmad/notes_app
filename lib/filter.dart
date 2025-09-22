import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class FilterFirestore extends StatefulWidget {
  const FilterFirestore({super.key});

  @override
  State<FilterFirestore> createState() => _FilterFirestoreState();
}

class _FilterFirestoreState extends State<FilterFirestore> {
  final Stream<QuerySnapshot> usersStream =
      FirebaseFirestore.instance.collection('users').snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filter')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          DocumentReference doc1 =
              FirebaseFirestore.instance.collection('users').doc("1");
          DocumentReference doc2 =
              FirebaseFirestore.instance.collection('users').doc("3");

          WriteBatch batch = FirebaseFirestore.instance.batch();

          batch.set(doc1, {
            "username": "Ali",
            "money": 800,
            "phone": "559809",
            "age": 30,
          });

          batch.set(doc2, {
            "username": "Ahmad",
            "money": 400,
            "phone": "3029809",
            "age": 50,
          });

          batch.commit();
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: usersStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Text('Error');
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Text('Loading...');
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var user = snapshot.data!.docs[index];

              return InkWell(
                onTap: () async {
                  // Transaction: read + write safely
                  DocumentReference documentReference = FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.id); // ✅ use user.id, not data[i]

                  await FirebaseFirestore.instance.runTransaction(
                    (transaction) async {
                      DocumentSnapshot snapshot =
                          await transaction.get(documentReference);

                      if (!snapshot.exists) return; // check first

                      var snapshotData =
                          snapshot.data() as Map<String, dynamic>;

                      int money = (snapshotData['money'] ?? 0) + 100;

                      transaction.update(documentReference, {'money': money});
                    },
                  );

                  // optional navigation after update
                  // Navigator.of(context).pushReplacement(
                  //   MaterialPageRoute(
                  //     builder: (context) => const FilterFirestore(),
                  //   ),
                  // );
                },
                child: Card(
                  child: ListTile(
                    trailing: Text(
                      "${user['money']}\$",
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Text("age : ${user['age']}"),
                    title: Text(
                      user['username'],
                      style: const TextStyle(fontSize: 30),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}





// the above is snapshot data sourece : real time data
// but this is data source initState() : one time query

// ListView.builder(
//           itemCount: data.length,
//           itemBuilder: (context, i) {
//             return InkWell(
//               onTap: () async {
//                 //Transaction : for read and write at same time
//                 DocumentReference documentReference = FirebaseFirestore.instance
//                     .collection('users')
//                     .doc(data[i].id);

//                 await FirebaseFirestore.instance
//                     .runTransaction((transaction) async {
//                       DocumentSnapshot snapshot = await transaction.get(
//                         documentReference,
//                       );

//                       if (!snapshot.exists) return; // check first

//                       var snapshotData =
//                           snapshot.data() as Map<String, dynamic>;

//                       int money = (snapshotData['money'] ?? 0) + 100;

//                       transaction.update(documentReference, {'money': money});
//                     })
//                     .then((value) {
//                       // ✅ this runs after the transaction completes
//                       Navigator.of(context).pushAndRemoveUntil(
//                         MaterialPageRoute(
//                           builder: (context) => const FilterFirestore(),
//                         ),
//                         (route) => false,
//                       );
//                     });
//               },

           