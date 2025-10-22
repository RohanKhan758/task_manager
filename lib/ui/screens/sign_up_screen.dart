import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:task_manager/data/services/api_caller.dart';
import 'package:task_manager/data/utils/urls.dart';
import 'package:task_manager/ui/widgets/screen_background.dart';
import 'package:task_manager/ui/widgets/snack_bar_message.dart';

import '../widgets/centered_progress_indicator.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  static const String name = '/SignUp';

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _emailTEController = TextEditingController();
  final _firstNameTEController = TextEditingController();
  final _lastNameTEController = TextEditingController();
  final _mobileNumberTEController = TextEditingController();
  final _passwordTEController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _signUpInProgress = false;

  // Focus order helpers (so Enter/Next advances correctly)
  final _emailFN = FocusNode();
  final _firstNameFN = FocusNode();
  final _lastNameFN = FocusNode();
  final _mobileFN = FocusNode();
  final _passwordFN = FocusNode();

  @override
  void dispose() {
    _emailTEController.dispose();
    _firstNameTEController.dispose();
    _lastNameTEController.dispose();
    _mobileNumberTEController.dispose();
    _passwordTEController.dispose();

    _emailFN.dispose();
    _firstNameFN.dispose();
    _lastNameFN.dispose();
    _mobileFN.dispose();
    _passwordFN.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScreenBackground(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 120),
                  Text(
                    'Join With Us',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const SizedBox(height: 24),
                  // Email
                  TextFormField(
                    controller: _emailTEController,
                    focusNode: _emailFN,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) => _firstNameFN.requestFocus(),
                    decoration: const InputDecoration(hintText: 'Email'),
                    validator: _validateEmail,
                  ),

                  const SizedBox(height: 8),
                  // First name
                  TextFormField(
                    controller: _firstNameTEController,
                    focusNode: _firstNameFN,
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) => _lastNameFN.requestFocus(),
                    decoration: const InputDecoration(hintText: 'First name'),
                    validator: (v) => _validateRequired(v, label: 'First name'),
                  ),

                  const SizedBox(height: 8),
                  // Last name
                  TextFormField(
                    controller: _lastNameTEController,
                    focusNode: _lastNameFN,
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) => _mobileFN.requestFocus(),
                    decoration: const InputDecoration(hintText: 'Last name'),
                    validator: (v) => _validateRequired(v, label: 'Last name'),
                  ),

                  const SizedBox(height: 8),
                  // Mobile Number
                  TextFormField(
                    controller: _mobileNumberTEController,
                    focusNode: _mobileFN,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) => _passwordFN.requestFocus(),
                    decoration: const InputDecoration(
                      hintText: 'Mobile number',
                    ),
                    validator: _validatePhone,
                  ),

                  const SizedBox(height: 8),
                  // Password
                  TextFormField(
                    controller: _passwordTEController,
                    focusNode: _passwordFN,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(hintText: 'Password'),
                    validator: _validatePassword,
                  ),

                  const SizedBox(height: 16),
                  Visibility(
                    visible: _signUpInProgress== false,
                    replacement: CenteredProgressIndicator(),
                    child: FilledButton(
                      onPressed: _submit,
                      child: const Icon(Icons.arrow_circle_right_outlined),
                    ),
                  ),

                  const SizedBox(height: 36),
                  Center(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                        text: 'Already have an Account?',
                        children: [
                          TextSpan(
                            text: ' sign in',
                            style: const TextStyle(color: Colors.green),
                            recognizer: TapGestureRecognizer()
                              ..onTap = _onTapLoginButton,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onTapLoginButton() => Navigator.pop(context);

  //submit button
  void _submit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fix the highlighted fields')),
      );
      return;
    }
    _signUp();
  }

  Future<void> _signUp() async {
    _signUpInProgress = true;
    setState(() {});
    Map<String, dynamic> requestBody = {
      "email": _emailTEController.text.trim(),
      "firstName": _firstNameTEController.text.trim(),
      "lastName": _lastNameTEController.text.trim(),
      "mobile": _mobileNumberTEController.text.trim(),
      "password": _passwordTEController.text,
    };

    final ApiResponse response = await ApiCaller.postRequest(
      url: Urls.registrationUrl,
      body: requestBody
    );

    _signUpInProgress = false;
    setState(() {

    });

    if (response.isSuccess){
      _cleatTextFields();
      showSnackBarMessage(context,'Registration Success! Please login.');
    } else{
      showSnackBarMessage(context, response.errorMessage!);
    }
  }

  // ---------------- Validators ----------------

  String? _validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    // Simple email pattern; replace with stricter one if needed
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(v)) return 'Enter a valid email';
    return null;
  }

  String? _validateRequired(String? value, {required String label}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$label is required';
    if (v.length < 2) return '$label must be at least 2 characters';
    return null;
  }

  String? _validatePhone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Mobile number is required';
    // Accept 10–15 digits (covers most formats; you can tighten for your locale)
    if (v.length < 10 || v.length > 15) return 'Enter a valid mobile number';
    return null;
  }

  String? _validatePassword(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Must be at least 8 characters';
    // optional: letter + number check
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(v);
    final hasDigit = RegExp(r'\d').hasMatch(v);
    if (!hasLetter || !hasDigit) return 'Include letters and numbers';
    return null;
  }

  void _cleatTextFields(){
    _emailTEController.clear();
    _firstNameTEController.clear();
    _lastNameTEController.clear();
    _mobileNumberTEController.clear();
    _passwordTEController.clear();
  }
}
