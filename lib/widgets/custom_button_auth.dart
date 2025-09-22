import 'package:flutter/material.dart';

class CustomButtonAuth extends StatelessWidget {
  final void Function()? onPressed;
  final String title;
  final String? image;
  final Color? buttonColor;
  const CustomButtonAuth({
    super.key,
    required this.title,
    this.image,
    this.onPressed,
    this.buttonColor = Colors.amber,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(buttonColor),
        foregroundColor: WidgetStatePropertyAll(Colors.white),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: TextStyle(fontSize: 18)),
          SizedBox(width: 10),

          if (image != null) ...[
            const SizedBox(width: 10),
            Image.asset(image!, width: 24),
          ],
        ],
      ),
    );
  }
}




class CustomButtonUpload extends StatelessWidget {
  final void Function()? onPressed;
  final String title;
  final String? image;
  final Color? buttonColor;
  final bool isSelected;
  const CustomButtonUpload ({
    super.key,
    required this.title,
    this.image,
    this.onPressed,
    this.buttonColor = Colors.amber, required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        backgroundColor: isSelected ? WidgetStatePropertyAll(buttonColor) : WidgetStatePropertyAll(Colors.orange),
        foregroundColor: WidgetStatePropertyAll(Colors.white),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: TextStyle(fontSize: 18)),
          SizedBox(width: 10),

          if (image != null) ...[
            const SizedBox(width: 10),
            Image.asset(image!, width: 24),
          ],
        ],
      ),
    );
  }
}
