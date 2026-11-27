
import 'package:material_ui/material_ui.dart';
import 'customer_dashboard.dart';
import 'services/auth_service.dart';
import 'owner_login_page.dart';
void main() {
  runApp(const ChulaChaluApp());
}

const Color cream = Color(0xFFFFF5ED);
const Color terracotta = Color(0xFFB94E27);

class ChulaChaluApp extends StatelessWidget {
  const ChulaChaluApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chula Chalu',
      theme: ThemeData(
        fontFamily: 'Arial',
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: terracotta,
        ),
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isRegistering = false;
  String? selectedRole;
  bool isLoading = false;

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.grey,
        fontSize: 14,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: terracotta),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  Widget fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 7),
      child: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF444444),
          fontSize: 14,
        ),
      ),
    );
  }

  Widget textField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool isPassword = false,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel(label),
        TextFormField(
          controller: controller,
          obscureText: isPassword,
          keyboardType: keyboardType,
          decoration: inputDecoration(hint),
          validator: validator,
        ),
      ],
    );
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required.';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(value.trim())) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required.';
    }

    if (value.length < 6) {
      return 'Password must contain at least 6 characters.';
    }

    return null;
  }

  void switchMode() {
    setState(() {
      isRegistering = !isRegistering;
      formKey.currentState?.reset();
      selectedRole = null;
    });
  }

 

Future<void> submitForm() async {
  FocusScope.of(context).unfocus();

  if (!formKey.currentState!.validate()) {
    return;
  }



  setState(() {
    isLoading = true;
  });

  try {
    if (isRegistering) {
      await AuthService().register(
        name: nameController.text,
        phone: phoneController.text,
        email: emailController.text,
        password: passwordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration successful! Please login.'),
          backgroundColor: Colors.green,
        ),
      );

      setState(() {
        isRegistering = false;
        selectedRole = 'Customer';
        passwordController.clear();
        confirmPasswordController.clear();
      });
    } else {
      await AuthService().login(
        emailController.text,
        passwordController.text,
      );

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => const CustomerDashboard(),
        ),
      );
    }
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error.toString().replaceFirst('Exception: ', ''),
        ),
        backgroundColor: Colors.red,
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 420),
              margin: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 20,
              ),
              padding: const EdgeInsets.all(35),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 18,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Logo section
                  const SizedBox(height: 5),
                  const Text(
                    'Chula Chalu',
                    style: TextStyle(
                      color: terracotta,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Good food, delivered to your door!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF777777),
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 30),

                  Text(
                    isRegistering
                        ? 'Create Account'
                        : 'Welcome Back!',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    isRegistering
                        ? 'Register to get started'
                        : 'Login to continue',
                    style: const TextStyle(
                      color: Color(0xFF777777),
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 25),

                  Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isRegistering) ...[
                          fieldLabel('Select Your Role'),

                          DropdownButtonFormField<String>(
                            initialValue: selectedRole,
                            isExpanded: true,
                            decoration: inputDecoration('Select Role'),
                            items: [
                              'Customer',
                              'Restaurant Owner',
                              'Delivery Partner',
                              'Admin',
                            ].map((role) {
                              return DropdownMenuItem(
                                value: role,
                                child: Text(role),
                              );
                            }).toList(),
                           onChanged: (value) {
  if (value == 'Restaurant Owner') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const OwnerLoginPage(),
      ),
    );
  } else {
    setState(() {
      selectedRole = value;
    });
  }
},
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please select your role.';
                              }
                              return null;
                            },
                          ),
                        ],

                        if (isRegistering) ...[
                          textField(
                            label: 'Full Name',
                            hint: 'Enter your name',
                            controller: nameController,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Name is required.';
                              }
                              if (value.trim().length < 2) {
                                return 'Name must contain at least 2 characters.';
                              }
                              return null;
                            },
                          ),

                          textField(
                            label: 'Phone Number',
                            hint: 'Enter your phone number',
                            controller: phoneController,
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Phone number is required.';
                              }
                              if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                                return 'Enter a valid 10-digit phone number.';
                              }
                              return null;
                            },
                          ),
                        ],

                        textField(
                          label: 'Email Address',
                          hint: 'Enter your email',
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: validateEmail,
                        ),

                        textField(
                          label: 'Password',
                          hint: isRegistering
                              ? 'Create a password'
                              : 'Enter your password',
                          controller: passwordController,
                          isPassword: true,
                          validator: validatePassword,
                        ),

                        if (isRegistering)
                          textField(
                            label: 'Confirm Password',
                            hint: 'Confirm your password',
                            controller: confirmPasswordController,
                            isPassword: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please confirm your password.';
                              }
                              if (value != passwordController.text) {
                                return 'Passwords do not match.';
                              }
                              return null;
                            },
                          ),

                        const SizedBox(height: 25),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : submitForm,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: terracotta,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                vertical: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                           child: isLoading
    ? const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2,
        ),
      )
    : Text(
        isRegistering ? 'Register' : 'Login',
        style: const TextStyle(fontSize: 16),
      ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      Text(
                        isRegistering
                            ? 'Already have an account? '
                            : "Don't have an account? ",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF555555),
                        ),
                      ),
                      GestureDetector(
                        onTap: switchMode,
                        child: Text(
                          isRegistering ? 'Login here' : 'Register here',
                          style: const TextStyle(
                            color: terracotta,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
