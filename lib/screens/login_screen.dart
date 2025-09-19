import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';
import 'admin_dashboard.dart';
import 'task_list_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Welcome!",style: TextStyle(
                fontSize: 22,
                color: Colors.blue,
                letterSpacing: 5
              ),),
              Image.asset("assets/taskapp.png", height: 150, width: 150),
              const SizedBox(height: 30),
              TextFormField(
                controller: emailCtrl,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Enter email' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: passCtrl,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                obscureText: true,
                validator: (v) => v == null || v.length < 6 ? 'Enter 6+ chars' : null,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(Colors.blue)),
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  await auth.login(emailCtrl.text.trim(), passCtrl.text.trim());

                  if (auth.error != null) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.error!)));
                  } else {
                    if (auth.role == "admin") {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminDashboard()));
                    } else {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const TaskListScreen()));
                    }
                  }
                },
                child: const Text("Login",style: TextStyle(
                  color: Colors.white,
                ),),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                ),
                child: const Text("Create account"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
