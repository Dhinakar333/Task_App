import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  String selectedRole = "employee";
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: auth.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 50),
                Image.asset("assets/taskapp.png", height: 150, width: 150),

                Text("Register",style: TextStyle(
                color: Colors.blue,
                  fontSize: 22,
                  letterSpacing: 5
                ),),
                const SizedBox(height: 20),
                TextFormField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: 'Name',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),),
                  validator: (v) => v == null || v.isEmpty ? 'Enter name' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: emailCtrl,
                  decoration:  InputDecoration(labelText: 'Email',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),),
                  validator: (v) => v == null || v.isEmpty ? 'Enter email' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: passCtrl,
                  decoration:  InputDecoration(labelText: 'Password',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),),
                  obscureText: true,
                  validator: (v) => v == null || v.length < 6 ? '6+ chars' : null,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration:  InputDecoration(labelText: "Role",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),),
                  items: ["employee"]
                      .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                      .toList(),
                  onChanged: (val) => setState(() => selectedRole = val!),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(Colors.blue)),
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    await auth.signup(
                      nameCtrl.text.trim(),
                      emailCtrl.text.trim(),
                      passCtrl.text.trim(),
                      selectedRole,
                    );
                    if (auth.error != null) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.error!)));
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Sign Up",style: TextStyle(
                  color: Colors.white,
                  ),),
                ),
                SizedBox(height: 20,),
                GestureDetector(
                  onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Already have an account? ",style: TextStyle(
                          color: Colors.black
                      )),
                      const Text("Login",style: TextStyle(
                        color: Colors.blue
                      )),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
