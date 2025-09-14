import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:notes_app_flutter/widgets/custom_button_auth.dart';
import 'package:notes_app_flutter/widgets/custom_logo_auth.dart';
import 'package:notes_app_flutter/widgets/text_form_field.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:google_sign_in/google_sign_in.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  TextEditingController userNameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController emailController = TextEditingController();

GlobalKey<FormState> formstate = GlobalKey<FormState>();

  Future<UserCredential?> signInWithGoogle(BuildContext context) async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        // The user canceled the sign-in
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the credential
      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      // Navigate to home
      Navigator.of(context).pushNamedAndRemoveUntil("home", (route) => false);

      return userCredential;
    } catch (e) {
      print("Google sign-in error: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(22),
        child: ListView(
          children: [
            Form(
              key: formstate,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 50),
              
                  CustomLogoAuth(),
              
                  SizedBox(height: 20),
                  Text(
                    'Signup',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Signup To Continue Using The App',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  SizedBox(height: 20),
              
                  CustomTextFeild(
                    hinttext: 'Enter Your UserName',
                    myController: userNameController,
                    titleOfFeild: 'UserName',
                    validator: (val) {
                        if (val == "") {
                          return "Can't be empty";
                        }
                      },
                  ),
              
                  SizedBox(height: 20),
              
                  CustomTextFeild(
                    titleOfFeild: "Email",
                    hinttext: "Enter Your Email",
                    myController: emailController,
                    validator: (val) {
                        if (val == "") {
                          return "Can't be empty";
                        }
                      },
                  ),
              
                  SizedBox(height: 20),
              
                  CustomTextFeild(
                    titleOfFeild: "Password",
                    hinttext: "Enter Your Password",
                    myController: passwordController,
                    validator: (val) {
                        if (val == "") {
                          return "Can't be empty";
                        }
                      },
                  ),
              
                  Container(
                    margin: EdgeInsets.only(top: 10, bottom: 20),
                    alignment: Alignment.topRight,
                    child: Text(
                      "Forgot Password?",
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            CustomButtonAuth(
              title: 'Signup',
              onPressed: () async {
                if (formstate.currentState!.validate()) {
                  try {
                  final credential = await FirebaseAuth.instance
                      .createUserWithEmailAndPassword(
                        email: emailController.text,
                        password: passwordController.text,
                      );
                    FirebaseAuth.instance.currentUser!.sendEmailVerification();
                     AwesomeDialog(
                        context: context,
                        dialogType: DialogType.info,
                        animType: AnimType.rightSlide,
                        title: 'Check Your Inbox',
                        desc:
                            'Please check your email and click the link to verify your account.',
                        btnOkOnPress: () {
                          
                          Navigator.of(context).pushReplacementNamed("login");
                        },    
                      ).show();
                  
                } on FirebaseAuthException catch (e) {
                  if (e.code == 'weak-password') {
                    print('The password provided is too weak.');
                    AwesomeDialog(
                      context: context,
                      dialogType: DialogType.error,
                      animType: AnimType.rightSlide,
                      title: 'Error',
                      desc: 'The password provided is too weak.',
                    ).show();
                  } else if (e.code == 'email-already-in-use') {
                    print('The account already exists for that email.');
                    AwesomeDialog(
                      context: context,
                      dialogType: DialogType.error,
                      animType: AnimType.rightSlide,
                      title: 'Error',
                      desc: 'The account already exists for that email.',
                    ).show();
                  }
                } catch (e) {
                  print(e);
                }
                }
              },
            ),
            SizedBox(height: 20),
            Text(
              'Or SignUp With',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),

            CustomButtonAuth(
              title: 'SignUp with Google',
              image: 'assets/images/png/4.png',
              buttonColor: Colors.orangeAccent,
               onPressed: () async {
                final userCredential = await signInWithGoogle(context);
              },
            ),

            SizedBox(height: 16),

            Center(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: "Already Have An Account ? "),
                    TextSpan(
                      text: "Login",
                      style: TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.w900,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.of(context).pushNamed("login");
                        },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
