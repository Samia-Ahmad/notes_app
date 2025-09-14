import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:notes_app_flutter/screens/note/view.dart';
import 'package:notes_app_flutter/widgets/custom_button_auth.dart';
import 'package:notes_app_flutter/widgets/text_form_field.dart';

class EditNote extends StatefulWidget {
  final String noteDocId;
  final String categoryDocId;
  final String value;

  const EditNote({super.key, required this.noteDocId, required this.categoryDocId, required this.value});

  @override
  State<EditNote> createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  GlobalKey<FormState> formstate = GlobalKey<FormState>();

  TextEditingController noteController = TextEditingController();


  bool isLoading = false;

  Future<void> editNote() async {
      CollectionReference collectionNote = FirebaseFirestore.instance.collection
      ('categories').doc(widget.categoryDocId).collection('note');

    if (formstate.currentState!.validate()) {
      try {
        isLoading = true;
        setState(() {}); 
        await collectionNote.doc(widget.noteDocId).update({
          'note': noteController.text,
        });
        Navigator.of(context).push(MaterialPageRoute(builder: (context) => NoteView(categoryId: widget.categoryDocId),));

        print("Note Updated");
      } catch (error) {
        isLoading = false;
        setState(() {});
        print("Failed to update note: $error");
      }
    }
  }

  @override
  void initState() {
   noteController.text = widget.value;
    super.initState();
  }

  @override
 void dispose() {
   noteController.dispose();
   super.dispose();
 }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Edit')),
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
              title: 'Save',
              onPressed: () {
                editNote();
              },
            ),
          ],
        ),
      ),
    );
  }
}
