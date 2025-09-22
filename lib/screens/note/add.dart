import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:notes_app_flutter/screens/note/view.dart';
import 'package:notes_app_flutter/widgets/custom_button_auth.dart';
import 'package:notes_app_flutter/widgets/text_form_field.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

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

  Future<void> addNote(context) async {
      CollectionReference collectionNote = FirebaseFirestore.instance.collection
      ('categories').doc(widget.docId).collection('note');

    if (formstate.currentState!.validate()) {
      try {
        isLoading = true;
        setState(() {});
        await collectionNote.add({
          'note': noteController.text,
          'image_path' : localPath ?? "none",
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

  File ? file;
String? localPath;

  // ================= Image Picker & Local Storage =================
  Future<void> getImage(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? pickedImage = await picker.pickImage(source: ImageSource.camera);
      if (pickedImage == null) return;

      File tempFile = File(pickedImage.path);
      String imageName = "${DateTime.now().millisecondsSinceEpoch}_${basename(pickedImage.path)}";

      // احصل على مجلد التطبيق المحلي
      final directory = await getApplicationDocumentsDirectory();
      final savedPath = '${directory.path}/$imageName';

      File savedImage = await tempFile.copy(savedPath);

      setState(() {
        file = savedImage;
        localPath = savedImage.path;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Image added to the note successfully")),
      );
    } catch (e) {
      print("Error picking image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to add image")),
      );
    }
  }


//   getImage() async {
//     final ImagePicker picker = ImagePicker();
//    final XFile? imageCamera = await picker.pickImage(source: ImageSource.camera);
//    if (imageCamera != null) {
//     file = File(imageCamera!.path);

//     var imageName = "${DateTime.now().millisecondsSinceEpoch}_${basename(imageCamera.path)}";
//     final storageRef = FirebaseStorage.instance.ref().child("images/$imageName");
//     await storageRef.putFile(file!);
//     url = await storageRef.getDownloadURL();
//    }

// setState(() {
  
// });

//   }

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
CustomButtonUpload(title: 'Upload', isSelected: localPath == null? false : true , onPressed: () async{
 await getImage(context);
},),

            CustomButtonAuth(
              title: 'Add',
              onPressed: () {
                addNote(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
