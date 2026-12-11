import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';
import 'company/company_dashboard.dart';
import 'company/company_signup_screen.dart';
import 'distributor/distributor_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers to get user input
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Form key for validation
  final _formKey = GlobalKey<FormState>();

  String role = 'distributor';
  bool hidePassword = true;

  void login() {
    if (!_formKey.currentState!.validate()) return;

    final error = AppData.login(
      emailController.text.trim(),
      passwordController.text,
      role,
    );

    if (error != null) {
      showMsg(context, error);
      return;
    }

    // pushReplacement so the Back button cannot return to the login screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => role == 'company'
            ? const CompanyDashboard()
            : const DistributorDashboard(),
      ),
    );
  }

  // Dispose controllers when screen is removed
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.local_shipping,
                        size: 75,
                        color: Theme.of(context).colorScheme.primary,
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Smart Distribution',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Manage your orders efficiently',
                        style: TextStyle(fontSize: 15, color: Colors.grey),
                      ),

                      const SizedBox(height: 30),

                      // Role selector
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'distributor',
                            label: Text('Distributor'),
                            icon: Icon(Icons.local_shipping),
                          ),
                          ButtonSegment(
                            value: 'company',
                            label: Text('Company'),
                            icon: Icon(Icons.business),
                          ),
                        ],
                        selected: {role},
                        onSelectionChanged: (selection) {
                          setState(() => role = selection.first);
                        },
                      ),

                      const SizedBox(height: 25),

                      // Email field
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: Icon(Icons.email),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!value.contains('@') || !value.contains('.')) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Password field
                      TextFormField(
                        controller: passwordController,
                        obscureText: hidePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              hidePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() => hidePassword = !hidePassword);
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 25),

                      // Login button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: login,
                          child: const Text(
                            'Login',
                            style: TextStyle(fontSize: 17),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      if (role == 'company')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Don't have an account?"),
                            TextButton(
                              onPressed: () {
                                openScreen(
                                  context,
                                  const CompanySignUpScreen(),
                                );
                              },
                              child: const Text('Sign Up'),
                            ),
                          ],
                        )
                      else
                        const Text(
                          'Distributor accounts are created by your company.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(
              top: 4,
              right: 4,
              child: ThemeToggleButton(),
            ),
          ],
        ),
      ),
    );
  }
}