import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:notes_app_flutter/screens/note/view.dart';
import 'package:notes_app_flutter/widgets/custom_button_auth.dart';
import 'package:notes_app_flutter/widgets/text_form_field.dart';

class EditNote extends StatefulWidget {
  final String noteDocId;
  final String categoryDocId;
  final String value;
  final String imagePath;

  const EditNote({
    super.key,
    required this.noteDocId,
    required this.categoryDocId,
    required this.value,
    required this.imagePath,
  });

  @override
  State<EditNote> createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  final GlobalKey<FormState> formstate = GlobalKey<FormState>();
  final TextEditingController noteController = TextEditingController();

  bool isLoading = false;
  File? newImageFile;
  String? imagePath;

  @override
  void initState() {
    noteController.text = widget.value;
    imagePath = widget.imagePath;
    super.initState();
  }

  // اختار صورة جديدة في background
  Future<void> pickNewImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.camera);
      if (pickedFile == null) return;

      // معالجة الصورة خارج الـ UI thread
      File tempFile = File(pickedFile.path);
      String imageName = "${DateTime.now().millisecondsSinceEpoch}_${basename(pickedFile.path)}";
      final directory = await getApplicationDocumentsDirectory();
      final savedPath = '${directory.path}/$imageName';

      // copy file in background
      File savedImage = await tempFile.copy(savedPath);

      if (!mounted) return;
      setState(() {
        newImageFile = savedImage;
        imagePath = savedImage.path;
      });
    } catch (e) {
      print("Error picking image: $e");
    }
  }

Future<bool> editNote() async {
  if (!formstate.currentState!.validate()) return false;

  setState(() => isLoading = true);

  try {
    if (newImageFile != null && widget.imagePath != "none") {
      final oldFile = File(widget.imagePath);
      if (await oldFile.exists()) await oldFile.delete();
    }

    await FirebaseFirestore.instance
        .collection('categories')
        .doc(widget.categoryDocId)
        .collection('note')
        .doc(widget.noteDocId)
        .update({
      'note': noteController.text,
      'image_path': imagePath ?? "none",
    });

    print("Note updated with image path: $imagePath");
    return true;
  } catch (e) {
    print("Failed to update note: $e");
    return false;
  } finally {
    if (mounted) setState(() => isLoading = false);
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
      appBar: AppBar(title: Text('Edit Note')),
      body: Form(
        key: formstate,
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      padding:
                          EdgeInsets.symmetric(vertical: 22, horizontal: 12),
                      child: CustomTextFeild(
                        hinttext: 'Enter Your Note',
                        myController: noteController,
                        titleOfFeild: 'Note',
                        validator: (val) =>
                            (val == null || val.isEmpty) ? "Can't Be Empty" : null,
                      ),
                    ),
                    if (imagePath != null && imagePath != "none")
                      Image.file(File(imagePath!), height: 150, fit: BoxFit.cover),
                    SizedBox(height: 10),
                    ElevatedButton(
                        onPressed: pickNewImage, child: Text('Change Image')),
                    SizedBox(height: 20),
                    CustomButtonAuth(title: 'Save', onPressed:   () async {
    bool success = await editNote();
    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => NoteView(categoryId: widget.categoryDocId),
        ),
      );
    }
  },),
                  ],
                ),
              ),
      ),
    );
  }
}
