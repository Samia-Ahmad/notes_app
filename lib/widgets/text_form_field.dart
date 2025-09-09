import 'package:flutter/material.dart';

class CustomTextFeild extends StatelessWidget {
  final String hinttext;
  final TextEditingController myController;
  final String titleOfFeild;
  final String? Function(String?)? validator;

  const CustomTextFeild({
    super.key,
    required this.hinttext,
    required this.myController,
    required this.titleOfFeild, 
    required this.validator,

  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          titleOfFeild,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        SizedBox(height: 5),

        TextFormField(
          validator: validator,
          controller: myController,
          decoration: InputDecoration(
            hintText: hinttext,
            hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
            contentPadding: EdgeInsets.symmetric(vertical: 2, horizontal: 20),
            filled: true,
            fillColor: Colors.grey[200],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: BorderSide(color: Colors.grey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: BorderSide(color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }
}
