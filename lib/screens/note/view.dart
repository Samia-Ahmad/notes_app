import 'dart:io';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:notes_app_flutter/screens/categories/edit.dart';
import 'package:notes_app_flutter/screens/note/add.dart';
import 'package:notes_app_flutter/screens/note/edit.dart';

class NoteView extends StatefulWidget {
  final String categoryId;
  const NoteView({super.key, required this.categoryId});

  @override
  State<NoteView> createState() => _NoteView();
}

class _NoteView extends State<NoteView> {
  List <QueryDocumentSnapshot> allData = [];
  List<QueryDocumentSnapshot> data = [];
  bool isLoading = true;
  String searchText = "";

  getData() async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection("categories")
        .doc(widget.categoryId)
        .collection("note")
        .get();

    await Future.delayed(Duration(seconds: 1)); // test delay
    allData=List.from(querySnapshot.docs);
    data = List.from(allData);

    setState(() {
          isLoading = false;
    });
  }

void filterData(String query) {
  List <QueryDocumentSnapshot> filtered = allData.where((doc) {
    String note = doc['note'].toString().toLowerCase();
    return note.contains(query.toLowerCase());
  },).toList();

  setState(() {
    data = filtered;
  });
}


  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddNote(docId: widget.categoryId),
            ),
          );
        },
        child: Icon(Icons.add, color: Colors.white),
      ),
      appBar: AppBar(
        title: TextField(
          decoration: InputDecoration(
            hintText: 'Search Notes...', 
            border: InputBorder.none, 
            hintStyle: TextStyle(color: Colors.grey),
          ),
          style: TextStyle(color: Colors.black),
          onChanged: (value) {
            searchText = value;
            filterData(searchText);
          },
        ),
        actions: [
          IconButton(
            onPressed: () async {
              GoogleSignIn googleSignIn = GoogleSignIn();
              googleSignIn.disconnect();
              await FirebaseAuth.instance.signOut();
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil("login", (route) => false);
            },
            icon: Icon(Icons.exit_to_app),
          ),
        ],
      ),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil("home", (route) => false);
          }
        },
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : GridView.builder(
                itemCount: data.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 200,
                ),
                itemBuilder: (context, i) {
                  final noteData = data[i].data() as Map<String, dynamic>;
                  final noteText = noteData['note'] ?? '';
                  final imagePath = noteData['image_path'] ?? 'none';

                  return InkWell(
                    onLongPress: () {
                      AwesomeDialog(
                        context: context,
                        dialogType: DialogType.question,
                        animType: AnimType.rightSlide,
                        title: 'Choose Action',
                        desc: 'Are you sure you want to delete this note?',
                        btnCancelOnPress: () {},
                        btnOkOnPress: () async {
                          try {
                            // 1️⃣ احصل على مسار الصورة
                            final noteData =
                                data[i].data() as Map<String, dynamic>;
                            final imagePath = noteData['image_path'] ?? 'none';

                            // 2️⃣ احذف الصورة من الجهاز لو موجودة
                            if (imagePath != "none") {
                              final file = File(imagePath);
                              if (await file.exists()) {
                                await file.delete();
                                print("Image deleted from local storage");
                              }
                            }

                            // 3️⃣ احذف النوت من Firestore
                            await FirebaseFirestore.instance
                                .collection("categories")
                                .doc(widget.categoryId)
                                .collection("note")
                                .doc(data[i].id)
                                .delete();

                            // 4️⃣ تحديث الصفحة
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) =>
                                    NoteView(categoryId: widget.categoryId),
                              ),
                            );
                          } catch (e) {
                            print("Failed to delete note/image: $e");
                          }
                        },
                      ).show();
                    },
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => EditNote(
                            noteDocId: data[i].id,
                            categoryDocId: widget.categoryId,
                            value: noteText,
                            imagePath: imagePath,
                          ),
                        ),
                      );
                    },
                    child: Card(
                      child: Container(
                        padding: EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Text(
                              noteText,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 10),
                            if (imagePath != "none" &&
                                File(imagePath).existsSync())
                              Image.file(
                                File(imagePath),
                                height: 80,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
