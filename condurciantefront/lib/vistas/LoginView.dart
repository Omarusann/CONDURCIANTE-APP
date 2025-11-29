import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../vistaModelos/UsuarioViewModel.dart';

class LoginView extends StatelessWidget {
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<UsuarioViewModel>(context);
    const Color colorPrincipal = Color(0xFF04364F);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Image.asset(
                'assets/images/CONDURCIANTE.png',
                height: 100,
              ),
              const SizedBox(height: 16),
              const Text(
                'Iniciar Sesión',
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
                  hintText: 'Ingresa tu usuario',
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
                  hintText: 'Ingresa tu contraseña',
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),

              // Botón de Ingresar
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorPrincipal,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  textStyle: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                onPressed: () async {
                  bool ok = await vm.login(userCtrl.text, passCtrl.text);
                  if (ok && context.mounted) {
                    Navigator.pushNamed(context, "/seleccionarRol");
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Usuario o contraseña incorrectos"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: const Text('Iniciar Sesión'),
              ),
              const SizedBox(height: 24),

              // Botón para Registrarse
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿No tienes una cuenta?'),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, "/registro");
                    },
                    child: const Text('Registrarse'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
