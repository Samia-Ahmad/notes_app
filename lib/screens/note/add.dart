import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:notes_app_flutter/screens/note/view.dart';
import 'package:notes_app_flutter/widgets/custom_button_auth.dart';
import 'package:notes_app_flutter/widgets/text_form_field.dart';

class AddNote extends StatefulWidget {
  final String docId;
  const AddNote({super.key, required this.docId});

  @override
  State<AddNote> createState() => _AddNoteState();
}

class _AddNoteState extends State<AddNote> {
  GlobalKey<FormState> formstate = GlobalKey<FormState>();

  TextEditingController noteController = TextEditingController();


  bool isLoading = false;

  Future<void> addNote() async {
      CollectionReference collectionNote = FirebaseFirestore.instance.collection
      ('categories').doc(widget.docId).collection('note');

    if (formstate.currentState!.validate()) {
      try {
        isLoading = true;
        setState(() {});
        await collectionNote.add({
          'note': noteController.text,
        });
        Navigator.of(context).push(MaterialPageRoute(builder: (context) => NoteView(categoryId: widget.docId),));

        print("Note Added");
      } catch (error) {
        isLoading = false;
        setState(() {});
        print("Failed to add note: $error");
      }
    }
  }

  @override
 void dispose() {
   noteController.dispose();
   super.dispose();
 }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Note')),
      body: Form(
        key: formstate,
        child: isLoading? Center(child: CircularProgressIndicator(),) :Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 22, horizontal: 12),
              child: CustomTextFeild(
                hinttext: 'Enter Your Note',
                myController: noteController,
                titleOfFeild: 'Name of note',
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return "Can't Be Empty";
                  }
                  return null;
                },
              ),
            ),
            CustomButtonAuth(
              title: 'Add',
              onPressed: () {
                addNote();
              },
            ),
          ],
        ),
      ),
    );
  }
}
