import 'package:flutter/foundation.dart';
import '../modelos/AcuerdoModel.dart';
import '../servicios/api_service.dart';
import 'AlertasComercianteViewModel.dart';

class AcuerdosViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Hacemos que estas variables no sean 'final' para poder actualizarlas si el ID llega tarde
  int usuarioId;
  bool esConductor;
  final AlertasComercianteViewModel? alertasVM;

  AcuerdosViewModel({
    required this.usuarioId,
    required this.esConductor,
    this.alertasVM,
  }) {
    // Solo intentamos cargar si el ID es válido desde el principio
    if (usuarioId > 0) {
      obtenerAcuerdosDelUsuario();
    }
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<AcuerdoModel> _acuerdos = [];
  List<AcuerdoModel> get acuerdos => _acuerdos;

  String? _error;
  String? get error => _error;

  // --- MÉTODO NUEVO PARA FORZAR LA RECARGA CUANDO LLEGA EL ID ---
  void actualizarIdYRecargar(int nuevoId, bool esConductorNuevo) {
    if (usuarioId == nuevoId) return; // Si es el mismo, no hacemos nada

    usuarioId = nuevoId;
    esConductor = esConductorNuevo;
    debugPrint('♻️ AcuerdosViewModel: ID actualizado a $nuevoId. Recargando datos...');
    obtenerAcuerdosDelUsuario();
  }

  Future<void> obtenerAcuerdosDelUsuario() async {
    // Si el ID es 0, no cargamos nada y aseguramos que el loading esté apagado
    if (usuarioId == 0) {
      debugPrint('⚠️ AcuerdosViewModel: ID 0 detectado. Esperando ID real...');
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null; // Limpiamos errores previos
    notifyListeners();

    try {
      debugPrint('🚀 Cargando acuerdos para ${esConductor ? "Conductor" : "Comerciante"} ID: $usuarioId');

      final acuerdosList = await _apiService.obtenerAcuerdos(
        conductorId: esConductor ? usuarioId : null,
        comercianteId: esConductor ? null : usuarioId,
      );

      _acuerdos = acuerdosList;
      debugPrint('✅ Acuerdos cargados: ${_acuerdos.length}');

    } catch (e) {
      debugPrint('❌ Error cargando acuerdos: $e');
      _error = 'No se pudieron cargar los acuerdos.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> confirmarPago(int acuerdoId) async {
    final index = _acuerdos.indexWhere((a) => a.idAcuerdo == acuerdoId);
    if (index == -1) return;

    _acuerdos[index].pago.estadoPago = 'Pagado';
    notifyListeners();

    try {
      await _apiService.confirmarPago(acuerdoId);
    } catch (e) {
      _acuerdos[index].pago.estadoPago = 'Pendiente';
      notifyListeners();
      _error = 'Error al confirmar pago.';
    }
  }

  Future<void> cancelarAcuerdo(int acuerdoId) async {
    // 1. Eliminación visual inmediata (UI Optimista)
    final index = _acuerdos.indexWhere((a) => a.idAcuerdo == acuerdoId);
    if (index == -1) return;

    final removed = _acuerdos.removeAt(index);
    notifyListeners();

    try {
      // 2. PRIMERO: Llamamos al API para cancelar el acuerdo.
      // Esto es lo único vital.
      await _apiService.cancelarAcuerdo(acuerdoId);

      // 3. SEGUNDO: Intentamos enviar alerta (SOLO SI ES POSIBLE)
      // Aquí está el arreglo:

      if (esConductor) {
        // CASO A: Soy Conductor.
        // Sí puedo avisar al Comerciante, porque la base de datos lo permite.
        final idDestino = removed.oferta.idComerciante;

        if (alertasVM != null && idDestino != null && idDestino > 0) {
          debugPrint('🔔 Conductor cancela -> Avisando a Comerciante $idDestino');
          // Envolvemos en try-catch interno para que NADA detenga la cancelación
          try {
            await alertasVM!.crearAlerta(
              comercianteId: idDestino,
              mensaje: 'El conductor canceló el acuerdo #$acuerdoId.',
            );
          } catch (e) {
            debugPrint('⚠️ No se pudo enviar la alerta, pero no importa.');
          }
        }
      } else {
        // CASO B: Soy Comerciante.
        // NO enviamos alerta al Conductor.
        // ¿Por qué? Porque tu Backend explota (IntegrityError) al intentar guardar
        // una alerta para un conductor en la tabla de comerciantes.
        debugPrint('ℹ️ Comerciante cancela. Omitiendo alerta al conductor por limitación del Backend.');
      }

    } catch (e) {
      // 4. Solo si falla LA CANCELACIÓN (Paso 2), restauramos la tarjeta.
      debugPrint('❌ Error crítico al cancelar: $e');
      _acuerdos.insert(index, removed);
      _error = 'Error de conexión. No se pudo cancelar.';
      notifyListeners();
    }
  }
}