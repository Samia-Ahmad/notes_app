import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:notes_app_flutter/widgets/custom_button_auth.dart';
import 'package:notes_app_flutter/widgets/text_form_field.dart';

class AddCategory extends StatefulWidget {
  const AddCategory({super.key});

  @override
  State<AddCategory> createState() => _AddCategoryState();
}

class _AddCategoryState extends State<AddCategory> {
  GlobalKey<FormState> formstate = GlobalKey<FormState>();

  TextEditingController nameController = TextEditingController();

  CollectionReference categories = FirebaseFirestore.instance.collection(
    'categories',
  );

  bool isLoading = false;

  Future<void> addCategory() async {
    if (formstate.currentState!.validate()) {
      try {
        isLoading = true;
        setState(() {});
        await categories.add({
          'name': nameController.text,
          'id': FirebaseAuth.instance.currentUser!.uid,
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Category')),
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
              title: 'Add',
              onPressed: () {
                addCategory();
              },
            ),
          ],
        ),
      ),
    );
  }
}
