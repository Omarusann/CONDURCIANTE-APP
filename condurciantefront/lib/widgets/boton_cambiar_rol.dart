import 'package:condurciante/vistas/RolView.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../modelos/RolModel.dart';
import '../vistaModelos/RolViewModel.dart';
import '../vistaModelos/UsuarioViewModel.dart';
import '../vistaModelos/OfertaViewModel.dart';

class BotonCambiarRol extends StatelessWidget {
  const BotonCambiarRol({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.blue.shade800,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 4,
        ),
        onPressed: () async {
          final confirmar = await showDialog<bool>(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text('Confirmación'),
                content: const Text('¿Estás seguro de cambiar de rol?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancelar'),
                  ),
                  TextButton(
                    onPressed: () =>  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => RolView()),
                  ),
                    child: const Text('Aceptar'),
                  ),
                ],
              );
            },
          );

          if (confirmar ?? false) {

            final usuarioVM =
            Provider.of<UsuarioViewModel>(context, listen: false);

            // ⬅ AQUI SE ENVÍAN LOS 2 PARÁMETROS CORRECTOS
            await context.read<RolViewModel>().seleccionarRol(
              RolUsuario.indefinido,
              usuarioVM,
            );

            final ofertaVM =
            Provider.of<OfertaViewModel>(context, listen: false);

            // Asignar idComerciante si existe
            if (usuarioVM.idComerciante != null) {
              ofertaVM.idComerciante = usuarioVM.idComerciante!;
            }
          }
        },
        child: const Text('Cambiar Rol'),
      ),
    );
  }
}
