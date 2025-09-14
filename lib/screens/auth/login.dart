import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:notes_app_flutter/widgets/custom_button_auth.dart';
import 'package:notes_app_flutter/widgets/custom_logo_auth.dart';
import 'package:notes_app_flutter/widgets/text_form_field.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:google_sign_in/google_sign_in.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  TextEditingController passwordController = TextEditingController();
  TextEditingController emailController = TextEditingController();

  GlobalKey<FormState> formstate = GlobalKey<FormState>();

  bool isLoading = false;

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
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Container(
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
                          'Login',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Login To Continue Using The App',
                          style: TextStyle(color: Colors.grey[600]),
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

                        InkWell(
                          onTap: () async {
                            if (emailController.text.isEmpty) {
                              AwesomeDialog(
                                context: context,
                                dialogType: DialogType.error,
                                animType: AnimType.rightSlide,
                                title: 'Error',
                                desc: 'Please enter your email.',
                              ).show();
                              return;
                            }

                            try {
                              await FirebaseAuth.instance
                                  .sendPasswordResetEmail(
                                    email: emailController.text,
                                  );

                              AwesomeDialog(
                                context: context,
                                dialogType: DialogType.info,
                                animType: AnimType.rightSlide,
                                title: 'Reset Password Email Sent',
                                desc:
                                    'If an account exists for this email, you will receive a password reset link. Please check your inbox.',
                              ).show();
                            } catch (e) {
                              print('Error sending password reset email: $e');
                              // عادةً هذا الكاتش نادرًا ينفذ، لأنه Firebase عادةً لا يرمي خطأ
                              AwesomeDialog(
                                context: context,
                                dialogType: DialogType.error,
                                animType: AnimType.rightSlide,
                                title: 'Error',
                                desc:
                                    'Something went wrong. Please try again later.',
                              ).show();
                            }
                          },

                          child: Container(
                            margin: EdgeInsets.only(top: 10, bottom: 20),
                            alignment: Alignment.topRight,
                            child: Text(
                              "Forgot Password?",
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // زر تسجيل الدخول
                  CustomButtonAuth(
                    title: 'Login',
                    onPressed: () async {
                      if (formstate.currentState!.validate()) {
                        try {
                          isLoading = true;
                          setState(() {});
                          final credential = await FirebaseAuth.instance
                              .signInWithEmailAndPassword(
                                email: emailController.text.trim(),
                                password: passwordController.text.trim(),
                              );
                          isLoading = false;
                          setState(() {});
                          if (credential.user!.emailVerified) {
                            Navigator.of(context).pushReplacementNamed('home');
                          } else {
                            AwesomeDialog(
                              context: context,
                              dialogType: DialogType.error,
                              animType: AnimType.rightSlide,
                              title: 'Error',
                              desc:
                                  'Please check your email and click the link to verify your account.',
                            ).show();
                          }
                        } on FirebaseAuthException catch (e) {
                          String errorMessage;
                          isLoading = false;
                          setState(() {});
                          if (e.code == 'invalid-credential') {
                            errorMessage =
                                'The email or password is incorrect.';
                          } else if (e.code == 'too-many-requests') {
                            errorMessage =
                                'Too many attempts. Please try again later or reset your password.';
                          } else {
                            errorMessage =
                                'An unexpected error occurred. Please try again.';
                          }

                          AwesomeDialog(
                            context: context,
                            dialogType: DialogType.error,
                            animType: AnimType.rightSlide,
                            title: 'Error',
                            desc: errorMessage,
                          ).show();
                        }
                      } else {
                        print('Not Valid');
                      }
                    },
                  ),

                  SizedBox(height: 20),
                  Text(
                    'Or Login With',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 20),

                  CustomButtonAuth(
                    title: 'Log in with Google',
                    image: 'assets/images/png/4.png',
                    buttonColor: Colors.orangeAccent,
                    onPressed: () async {
                      isLoading = true;
                      setState(() {});
                      final userCredential = await signInWithGoogle(context);
                      isLoading = false;
                      setState(() {});
                    },
                  ),

                  SizedBox(height: 16),

                  Center(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: "Don't Have An Account ? "),
                          TextSpan(
                            text: "Rigester",
                            style: TextStyle(
                              color: Colors.amber,
                              fontWeight: FontWeight.w900,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Navigator.of(
                                  context,
                                ).pushReplacementNamed("signup");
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
