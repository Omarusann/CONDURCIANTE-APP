import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../vistaModelos/UsuarioViewModel.dart';

class RegistroView extends StatelessWidget {
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final nombreCtrl = TextEditingController();
  final apPCtrl = TextEditingController();
  final apMCtrl = TextEditingController();

  RegistroView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<UsuarioViewModel>(context);
    const Color colorPrincipal = Color(0xFF04364F);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Registro'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: colorPrincipal,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/CONDURCIANTE.png',
                height: 100,
              ),
              const SizedBox(height: 16),
              const Text(
                'Crear cuenta',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: colorPrincipal,
                ),
              ),
              const SizedBox(height: 32),

              // Campo Usuario
              TextField(
                controller: userCtrl,
                decoration: InputDecoration(
                  labelText: 'Usuario',
                  hintText: 'Escribe tu nombre de usuario',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),

              // Campo Contraseña
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  hintText: 'Crea una contraseña',
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),

              // Campo Nombre
              TextField(
                controller: nombreCtrl,
                decoration: InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: const Icon(Icons.badge),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),

              // Apellido Paterno
              TextField(
                controller: apPCtrl,
                decoration: InputDecoration(
                  labelText: 'Apellido paterno',
                  prefixIcon: const Icon(Icons.account_box),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),

              // Apellido Materno
              TextField(
                controller: apMCtrl,
                decoration: InputDecoration(
                  labelText: 'Apellido materno',
                  prefixIcon: const Icon(Icons.account_box_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 32),

              // Botón Registrar
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorPrincipal,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  textStyle: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                onPressed: () async {
                  // Validación básica
                  if (userCtrl.text.isEmpty ||
                      passCtrl.text.isEmpty ||
                      nombreCtrl.text.isEmpty ||
                      apPCtrl.text.isEmpty ||
                      apMCtrl.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Todos los campos son obligatorios"),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  debugPrint("Intentando registrar usuario: ${userCtrl.text}");

                  bool ok = await vm.registrarUsuario(
                    userCtrl.text,
                    passCtrl.text,
                    nombreCtrl.text,
                    apPCtrl.text,
                    apMCtrl.text,
                  );

                  if (!ok) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(vm.errorMessage),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                    return;
                  }

                  // Registro exitoso → Ir a login
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, "/login");
                  }
                },
                child: const Text('Registrar Cuenta'),
              ),
              const SizedBox(height: 20),

              // Botón Login
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, "/login");
                },
                child: const Text(
                  "¿Ya tienes cuenta? Inicia sesión",
                  style: TextStyle(color: Colors.blue),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}