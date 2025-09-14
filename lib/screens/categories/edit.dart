import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:notes_app_flutter/widgets/custom_button_auth.dart';
import 'package:notes_app_flutter/widgets/text_form_field.dart';

class EditCategory extends StatefulWidget {
  final String docid;
  final String oldName;
  const EditCategory({super.key, required this.docid, required this.oldName});

  @override
  State<EditCategory> createState() => _EditCategoryState();
}

class _EditCategoryState extends State<EditCategory> {
  GlobalKey<FormState> formstate = GlobalKey<FormState>();

  TextEditingController nameController = TextEditingController();

  CollectionReference categories = FirebaseFirestore.instance.collection(
    'categories',
  );

  bool isLoading = false;

  Future<void> editCategory() async {
    if (formstate.currentState!.validate()) {
      try {
        isLoading = true;
        setState(() {});
        await categories.doc(widget.docid).update({
          "name" : nameController.text
      });
        Navigator.of(context).pushNamedAndRemoveUntil('home', (route) => false);

        print("Category Added");
      } catch (error) {
        isLoading = false;
        setState(() {});
        print("Failed to add category: $error");
      }
    }
  }

  @override
 void dispose() {
   nameController.dispose();
   super.dispose();
 }

@override
  void initState() {
    super.initState();
    nameController.text = widget.oldName;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Edit Category')),
      body: Form(
        key: formstate,
        child: isLoading? Center(child: CircularProgressIndicator(),) :Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 22, horizontal: 12),
              child: CustomTextFeild(
                hinttext: 'Enter Name',
                myController: nameController,
                titleOfFeild: 'Name of Category',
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
                editCategory();
              },
            ),
          ],
        ),
      ),
    );
  }
}

//i can use here in this page Set instead of update , with merge = true
//set => can add if the doc id does not exist
//Merge = false => feild delete
//merge = true => update normally(not delete)