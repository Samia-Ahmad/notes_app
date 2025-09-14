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

  List<QueryDocumentSnapshot> data = [];
  
  bool isLoading = true;

  getData() async {
  QuerySnapshot querySnapshot= await FirebaseFirestore.instance.collection("categories").doc(widget.categoryId).collection("note").get();
  ////only for Test
  await Future.delayed(Duration(seconds: 1));
  ////only for Test
  data.addAll(querySnapshot.docs);
  isLoading = false;
  setState(() {
    
  });
  }

  @override
  void initState() {
    getData();
    super.initState();
  }

  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        onPressed: () {
        Navigator.of(context).push(MaterialPageRoute(builder: (context) => AddNote(docId: widget.categoryId)));
      },
      child: Icon(Icons.add, color: Colors.white,),
      ),
      appBar: AppBar(
        title: Text('Note'),
        actions: [
          IconButton(onPressed: () async{
            GoogleSignIn googleSignIn = GoogleSignIn();
            googleSignIn.disconnect();
            await FirebaseAuth.instance.signOut();
            Navigator.of(context).pushNamedAndRemoveUntil("login", (route) => false);
          }, icon: Icon(Icons.exit_to_app),
          )
        ],
      ),
      body: PopScope(
  canPop: false, // لو false ما بسمح بالرجوع
  onPopInvokedWithResult: (didPop, result) {
    if (!didPop) {
      // المستخدم حاول يرجع بس ما سمحنا
      Navigator.of(context).pushNamedAndRemoveUntil("home" , (route) => false);
      print("Back button pressed but blocked!");
    }
  },
  child:   
       isLoading == true ? 
      Center(
      child: CircularProgressIndicator(),
      )
       : GridView.builder(
        itemCount: data.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, mainAxisExtent: 180,
          ),
          itemBuilder :(context, i) {
            return InkWell(
              onLongPress: () {
                                 AwesomeDialog(
                        context: context,
                        dialogType: DialogType.question,
                        animType: AnimType.rightSlide,
                        title: 'Choose Action',
                        desc: 'Are you sure you want to delete this note?',
                        btnCancelOnPress: () async{
                        },
                        btnOkOnPress: () async{
                          await FirebaseFirestore.instance.collection
                          ("categories").doc(widget.categoryId)
                          .collection("note").doc(data[i].id).delete();
                          Navigator.of(context).push(MaterialPageRoute(builder: (context) => NoteView(categoryId: widget.categoryId)));
                        },
                      ).show();
              },
  onTap: () {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => EditNote(
      noteDocId: data[i].id, 
      categoryDocId: widget.categoryId, 
      value: data[i]['note'])));
  },
              child: Card(
                child: Container(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(data[i]['note']),
                        ],
                      ),
                    )
                ),
            );
          },
        ),
      )
    );
  }
}

      
      
      
      
      
      
      
      
      
      
      
    