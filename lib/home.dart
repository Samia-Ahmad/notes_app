import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:notes_app_flutter/screens/categories/edit.dart';
import 'package:notes_app_flutter/screens/note/view.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<QueryDocumentSnapshot> allData = [];
  List<QueryDocumentSnapshot> data = [];
  
  bool isLoading = true;
  String searchText = "";

  getData() async {
  QuerySnapshot querySnapshot = await FirebaseFirestore.instance
      .collection("categories")
      .where("id", isEqualTo: FirebaseAuth.instance.currentUser!.uid)
      .get();

  // للتجربة
  await Future.delayed(Duration(seconds: 1));

  allData = List.from(querySnapshot.docs); // أهم تعديل
  data = List.from(allData); // نعرض كل البيانات مبدئيًا
  setState(() {
    isLoading = false;
  });
}


 void filterData(String query) {
    List<QueryDocumentSnapshot> filtered = allData.where((doc) {
      String name = doc['name'].toString().toLowerCase();
      return name.contains(query.toLowerCase());
    }).toList();

    setState(() {
      data = filtered;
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
        Navigator.of(context).pushNamed("add_category");
      },
      child: Icon(Icons.add, color: Colors.white,),
      ),
      appBar: AppBar(
        title: TextField(
          decoration: InputDecoration(
            hintText: 'Search categories...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.grey),
          ),
          style: TextStyle(color: Colors.black),
          onChanged: (val) {
            searchText = val;
            filterData(searchText);
          },
        ),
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
      body: isLoading == true ? 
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
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => NoteView(categoryId: data[i].id),));
              },
              onLongPress: () {
                 AwesomeDialog(
                        context: context,
                        dialogType: DialogType.question,
                        animType: AnimType.rightSlide,
                        title: 'Choose Action',
                        desc: 'What do you want to do with this category?',
                        btnCancelText: 'Delete',
                        btnOkText: 'Edit',
                        btnCancelOnPress: () async{
                          await FirebaseFirestore.instance.collection("categories").doc(data[i].id).delete();
                          Navigator.of(context).pushReplacementNamed("home");
                        },
                        btnOkOnPress: () async{
                          Navigator.of(context).push(MaterialPageRoute(builder: (context) => EditCategory(docid: data[i].id, oldName: data[i]['name']),));
                        },
                      ).show();
              },
              child: Card(
                child: Container(
                      padding: EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Image.asset('assets/images/png/folder.png', height: 100,),
                          Text(data[i]['name']),
                        ],
                      ),
                    )
                ),
            );
          },
        ),
    );
  }
}