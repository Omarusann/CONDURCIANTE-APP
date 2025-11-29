import 'dart:convert';
import 'package:condurciante/modelos/VehiculoModel.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../modelos/AcuerdoModel.dart';
import '../modelos/AlertaModel.dart';
import '../modelos/OfertaModel.dart';
import '../modelos/PagoModel.dart';
import '../modelos/ViajeModel.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:condurciante/modelos/VehiculoModel.dart';
import 'package:http/http.dart' as http;
import '../modelos/OfertaModel.dart';
import '../modelos/ViajeModel.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Sebas: 192.168.1.72  Cecy: 192.168.11.116 UNI: 10.2.83.0

  static const String baseUrlViajes = 'http://192.168.1.72:8000/api/viajes/';
  static const String baseUrlOfertas = 'http://192.168.1.72:8000/api/ofertas/';
  static const String baseUrlVehiculo = 'http://192.168.1.72:8000/api/vehiculos/';
  static const String baseUrlUsuarios = 'http://192.168.1.72:8000/api/usuario/';
  static const String baseUrlConductor = 'http://192.168.1.72:8000/api/conductor/';
  static const String baseUrlAlertas = 'http://192.168.1.72:8000/api/alertas/';
  static const String baseUrlAcuerdos = 'http://192.168.1.72:8000/api/acuerdo/';

  static const String googleApiKey = "AIzaSyBmMQJlye_EJCrqpsjneLWxSz8e4a_s9kI"; //PONER API KEY SIN RESTRICCIONES //  API CON RESTRICCIONES: AIzaSyCql6iL5F2tzbgA9ewLXYNOLzumjZnuOJk
  // AIzaSyBmMQJlye_EJCrqpsjneLWxSz8e4a_s9kI -> API SIN RESTRICCIONES
  static String token = "";

  Future<Map<String, String>> _headers({bool conToken = true}) async {
    final headers = {'Content-Type': 'application/json'};

    if (conToken) {
      final token = await ApiService.obtenerToken();
      if (token != null) {
        headers['Authorization'] = 'Token $token';
      }
    }

    return headers;
  }


  //Si jala se queda igual
  Future<Map<String, dynamic>> agregarViaje(ViajeModel viaje) async {
    final response = await http.post(
      Uri.parse(baseUrlViajes),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(viaje.toJson()),
    );

    debugPrint("Status code: ${response.statusCode}");
    debugPrint("Response body: ${response.body}");

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al crear viaje: ${response.statusCode} ${response.body}');
    }
  }
  Future<Map<String, dynamic>> modificarViaje(ViajeModel viaje) async {
    if (viaje.idViaje == null) {
      throw Exception("No se puede modificar un viaje sin idViaje");
    }
    final url = "$baseUrlViajes/${viaje.idViaje}"; // Endpoint con ID
    final response = await http.put(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(viaje.toJson()),
    );
    debugPrint("Status code: ${response.statusCode}");
    debugPrint("Response body: ${response.body}");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al modificar viaje: ${response.statusCode} ${response.body}');
    }
  }

  Future<Map<String, dynamic>> modificarVehiculo(VehiculoModel vehiculo) async {
    if (vehiculo.id_vehiculo == null) {
      throw Exception("No se puede modificar un viaje sin idViaje");
    }
    final url = "$baseUrlViajes/${vehiculo.id_vehiculo}"; // Endpoint con ID
    final response = await http.put(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(vehiculo.toJson()),
    );
    debugPrint("Status code: ${response.statusCode}");
    debugPrint("Response body: ${response.body}");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al modificar vehiculo: ${response.statusCode} ${response.body}');
    }
  }

  Future<Map<String, dynamic>> agregarVehiculo(
      VehiculoModel vehiculo,
      int idConductor,
      ) async {
    final String? token = await ApiService.obtenerToken();

    // 1️⃣ Crear vehículo
    final response = await http.post(
      Uri.parse(ApiService.baseUrlVehiculo),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(vehiculo.toJson()),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Error al crear vehículo: ${response.body}");
    }

    final vehiculoCreado = jsonDecode(response.body);
    final int idVehiculo = vehiculoCreado["id_vehiculo"];

    // 2️⃣ URL correcta: /api/conductor/asignar-vehiculo/
    final String urlAsignacion =
        "${ApiService.baseUrlConductor}asignar-vehiculo/$idConductor/$idVehiculo/";

    debugPrint("URL asignación: $urlAsignacion");

    // 3️⃣ Asignar vehículo al conductor
    final asignacionResponse = await http.post(
      Uri.parse(urlAsignacion),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    if (asignacionResponse.statusCode != 200) {
      throw Exception(
          "Error al asignar vehículo al conductor: ${asignacionResponse.body}");
    }

    return vehiculoCreado;
  }

  Future<void> actualizarDiasDisponibles(int idConductor, List<String> dias) async {
    final String? token = await ApiService.obtenerToken();

    if (token == null) {
      throw Exception("No hay token almacenado. El usuario no ha iniciado sesión.");
    }

    if (idConductor == 0) {
      throw Exception("ID del conductor inválido (0).");
    }

    if (dias.isEmpty) {
      throw Exception("La lista de días disponibles está vacía.");
    }

    final String url = "${ApiService.baseUrlConductor}actualizar-dias/$idConductor/";
    debugPrint("🌐 URL actualizar días: $url");

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode({"dias_disponibles": dias}),
    );

    debugPrint("📨 Enviando días: $dias");
    debugPrint("📥 Respuesta: ${response.body}");

    if (response.statusCode != 200) {
      throw Exception("Error al actualizar días disponibles: ${response.body}");
    }
  }

  // Renombrado para consistencia en español
  Future<List<dynamic>> obtenerConductores() async {
    final response = await http.get(Uri.parse("$baseUrlViajes/conductores/"));

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception("Error al obtener conductores: ${response.statusCode}");
    }
  }

  // Nuevo metodo que el ViajeViewModel necesitará, según el diagrama.
  Future<List<ViajeModel>> obtenerViajes() async {
    final url = Uri.parse(baseUrlViajes);
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final String responseBody = utf8.decode(response.bodyBytes);
      final List<dynamic> body = jsonDecode(responseBody);
      return body.map((dynamic item) => ViajeModel.fromJson(item)).toList();
    } else {
      throw Exception("Error al obtener los viajes. Código de estado: ${response.statusCode}");
    }
  }

  Future<List<VehiculoModel>> obtenerVehiculos() async {
    final url = Uri.parse(baseUrlVehiculo);
    final response = await http.get(url, headers: await _headers());
    if (response.statusCode == 200) {
      final String responseBody = utf8.decode(response.bodyBytes);
      final List<dynamic> body = jsonDecode(responseBody);
      return body.map((dynamic item) => VehiculoModel.fromJson(item)).toList();
    } else {
      throw Exception("Error al obtener los vehiculos. Código de estado: ${response.statusCode}");
    }
  }



  // --- NUEVO METODO PARA OBTENER LA RUTA ---
  Future<Map<String, dynamic>> obtenerRuta(LatLng origen,
      LatLng destino) async {
    final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json?origin=${origen
            .latitude},${origen.longitude}&destination=${destino
            .latitude},${destino.longitude}&key=$googleApiKey');

    // --- MEJORA DE DEPURACIÓN 1 ---
    // Imprimimos la URL exacta que vamos a llamar. Esto nos permite copiarla y
    // pegarla en un navegador para ver la respuesta de Google directamente.
    debugPrint("URL de Google Directions: $url");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      // Si todo va bien, devolvemos el JSON decodificado.
      return jsonDecode(response.body);
    } else {
      // --- MEJORA DE DEPURACIÓN 2 (LA MÁS IMPORTANTE) ---
      // Si hay un error, ahora imprimiremos el código de estado Y la respuesta completa.
      debugPrint("----------- ERROR EN GOOGLE DIRECTIONS API -----------");
      debugPrint("Código de Estado: ${response.statusCode}");
      debugPrint("Respuesta del servidor: ${response.body}");
      debugPrint("--------------------------------------------------");

      // Lanzamos una excepción con la información detallada de la respuesta.
      throw Exception("Error al obtener la ruta: ${response.body}");
    }
  }

  // --- NUEVO METODO PARA BUSCAR LUGARES ---
  Future<List<dynamic>> buscarLugares(String input) async {
    // Si la búsqueda está vacía, no hacemos nada.
    if (input.isEmpty) {
      return [];
    }

    // Creamos la URL para la API de Places Autocomplete.
    // Le pasamos el texto del usuario, la clave de API y algunos parámetros
    // para acotar la búsqueda a México y específicamente a Zacatecas.
    final String url =
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&key=$googleApiKey&components=country:mx&location=22.7709,-102.5734&radius=50000&strictbounds=true';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'OK') {
        // Devolvemos la lista de 'predictions' (sugerencias).
        return data['predictions'];
      } else {
        // La API de Google respondió pero con un error (ej. clave inválida).
        throw Exception('Error de la API de Places: ${data['error_message']}');
      }
    } else {
      // La llamada HTTP falló.
      throw Exception('Fallo al cargar las sugerencias de lugares');
    }
  }

  // --- NUEVO METODO PARA GEOCODIFICACIÓN INVERSA ---
  Future<String> obtenerDireccionDeLatLng(LatLng posicion) async {
    final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=${posicion
            .latitude},${posicion.longitude}&key=$googleApiKey');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'OK') {
        // La primera dirección en la lista suele ser la más precisa.
        return data['results'][0]['formatted_address'];
      } else {
        return "Dirección no encontrada";
      }
    } else {
      throw Exception("Error de Geocoding: ${response.body}");
    }
  }

  // --- NUEVO METODO PARA OBTENER DETALLES DE UN LUGAR ---
  Future<Map<String, dynamic>> obtenerDetallesLugar(String placeId) async {
    final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&fields=geometry,formatted_address&key=$googleApiKey');

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'OK') {
        // Devolvemos el objeto 'result' que contiene la geometría y la dirección.
        return data['result'];
      } else {
        throw Exception(
            'Error de la API de Place Details: ${data['error_message']}');
      }
    } else {
      throw Exception('Fallo al cargar los detalles del lugar');
    }
  }

  //-------------------------------------------------------------------------------------------------
//-------------------OFERTAS-----------------------------------------------------------------------
// --- GET: Obtener todas las ofertas ---
  Future<List<OfertaModel>> obtenerOfertas() async {
    final token = await obtenerTokenDelUsuario();

    final response = await http.get(
      Uri.parse(baseUrlOfertas), // Backend debe filtrar por token
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );
    debugPrint('📥 Respuesta del backend ofertas: ${response.body}');

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => OfertaModel.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener ofertas: ${response.statusCode} - ${response.body}');
    }
  }

  // Función para obtener el token guardado
  Future<String> obtenerTokenDelUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token'); // Asegúrate de guardar el token al hacer login
    if (token == null) throw Exception('Usuario no autenticado');
    return token;
  }

  Future<Map<String, dynamic>> agregarOferta(OfertaModel oferta) async {
    final token = await obtenerTokenDelUsuario();

    final response = await http.post(
      Uri.parse(baseUrlOfertas),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(oferta.toJson()),
    );
    debugPrint('📤 Enviando oferta: ${jsonEncode(oferta.toJson())}');
    debugPrint('📥 Respuesta del backend: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Error al crear oferta: ${response.statusCode} - ${response.body}');
    }
  }

  Future<void> actualizarOferta(OfertaModel oferta) async {
    final token = await obtenerTokenDelUsuario();
    final response = await http.put(
      Uri.parse('$baseUrlOfertas${oferta.id_oferta}/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(oferta.toJson()),
    );

    debugPrint('📤 Actualizando oferta: ${jsonEncode(oferta.toJson())}');
    debugPrint('📥 Respuesta del backend: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Error al actualizar oferta: ${response.statusCode} - ${response.body}');
    }
  }

  Future<void> eliminarOferta(int id) async {
    final token = await obtenerTokenDelUsuario();

    final response = await http.delete(
      Uri.parse('$baseUrlOfertas$id/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    debugPrint('📤 Eliminando oferta ID: $id');
    debugPrint('📥 Respuesta del backend: ${response.body}');

    if (response.statusCode != 204) {
      throw Exception('Error al eliminar oferta: ${response.statusCode} - ${response.body}');
    }
  }

  // =====================================================================
  // ========== 🔐 TOKEN: GUARDAR / OBTENER / BORRAR ======================
  // =====================================================================

  // Guardar token después de iniciar sesión
  static Future<void> guardarToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("token", token);
  }

  // Obtener token para enviarlo en peticiones
  static Future<String?> obtenerToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  // Borrar token para cerrar sesión
  static Future<void> borrarToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
  }

  // Guardar id_conductor en SharedPreferences
  static Future<void> guardarIdConductor(int idConductor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("id_conductor", idConductor);
  }

// Obtener id_conductor
  static Future<int?> obtenerIdConductor() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt("id_conductor");
  }


  // =====================================================================
  // =============== 🔧 PETICIONES SEGURAS (con token) ===================
  // =====================================================================

  // GET con token
  static Future<http.Response> get(String url) async {
    final token = await obtenerToken();
    return http.get(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Token $token',
      },
    );
  }

  // POST con token
  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    final token = await obtenerToken();
    debugPrint("Token usado en POST: $token");

    final response = await http.post(
      Uri.parse("http://192.168.1.72:8000/api/$endpoint/"),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Token $token',
      },
      body: jsonEncode(body),
    );

    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  // PUT con token
  static Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> body) async {
    final token = await obtenerToken();

    final response = await http.put(
      Uri.parse("http://192.168.1.72:8000/api/$endpoint/"),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Token $token',
      },
      body: jsonEncode(body),
    );

    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  // DELETE con token
  static Future<http.Response> delete(String endpoint) async {
    final token = await obtenerToken();

    return http.delete(
      Uri.parse("http://192.168.1.72:8000/api/$endpoint/"),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Token $token',
      },
    );
  }


  static Future<Map<String, dynamic>> registrarUsuario(Map<String, dynamic> usuarioData) async {
    final url = Uri.parse('$baseUrlUsuarios' + 'registrar/');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(usuarioData),
    );

    debugPrint("📤 Enviando datos de registro: ${jsonEncode(usuarioData)}");
    debugPrint("📥 Respuesta del backend: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Error al registrar usuario: ${response.statusCode} - ${response.body}');
    }
  }
   //cecy
  Future<void> aceptarOferta(int id) async {
    final token = await obtenerTokenDelUsuario();

    final response = await http.put(
      Uri.parse('$baseUrlOfertas$id/aceptar/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Error al aceptar la oferta: ${response.body}');
    }
  }

  ///////////////alertas//////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////

  Future<List<AlertaModel>> obtenerAlertas(int comercianteId) async {
    final token = await obtenerTokenDelUsuario();

    final response = await http.get(
      Uri.parse('$baseUrlAlertas?comercianteId=$comercianteId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    debugPrint('📥 Respuesta del backend alertas: ${response.body}');

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => AlertaModel.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener alertas: ${response.statusCode} - ${response.body}');
    }
  }
  // En ApiService (Reemplazando la lógica actual de obtenerAlertas)
  // En tu ApiService

  Future<void> crearAlerta2({required int comercianteId, required String mensaje}) async {
    final token = await obtenerTokenDelUsuario();
    String url = baseUrlAlertas.endsWith('/') ? baseUrlAlertas : '$baseUrlAlertas/';
    final uri = Uri.parse(url);
    debugPrint('📤 Creando alerta para comerciante $comercianteId en: $uri');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode({
        'comerciante': comercianteId,
        'mensaje': mensaje,
        'leido':false,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      debugPrint('❌ Error backend alerta: ${response.body}');
      throw Exception('Error al crear alerta: ${response.statusCode}');
    } else {
      debugPrint('✅ Alerta creada correctamente.');
    }
  }

  Future<void> negociarOferta(int idOferta, double nuevoPrecio) async {
    final token = await obtenerTokenDelUsuario();
    final url = Uri.parse('$baseUrlOfertas$idOferta/negociar/');

    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode({'precio': nuevoPrecio}),
    );

    debugPrint('📤 Negociando oferta ID $idOferta con precio $nuevoPrecio');
    debugPrint('📥 Respuesta del backend: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Error al negociar: ${response.statusCode} - ${response.body}');
    }
  }

  Future<List<String>> cargarAlertas(int comercianteId) async {
    final token = await obtenerTokenDelUsuario();

    final response = await http.get(
      Uri.parse('$baseUrlAlertas?comercianteId=$comercianteId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    debugPrint('📥 Respuesta del backend cargar alertas: ${response.body}');

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      // Mapear mensajes de alertas
      final alertas = data.map<String>((a) => a['mensaje'].toString()).toList();
      return alertas;
    } else {
      throw Exception(
          'Error al cargar alertas: ${response.statusCode} - ${response.body}'
      );
    }
  }
  Future<List<AcuerdoModel>> obtenerAcuerdos({
    int? conductorId,
    int? comercianteId,
  }) async {
    final token = await obtenerTokenDelUsuario();

    // 1. CORRECCIÓN DE PARÁMETROS (Sin "Id")
    final queryParameters = <String, String>{};
    if (conductorId != null) queryParameters['conductor'] = '$conductorId';
    if (comercianteId != null) queryParameters['comerciante'] = '$comercianteId';

    final uri = Uri.parse(baseUrlAcuerdos).replace(queryParameters: queryParameters);

    debugPrint('🕵️‍♂️ API ACUERDOS: $uri');

    final response = await http.get(uri, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Token $token',
    });

    if (response.statusCode != 200) {
      throw Exception('Error: ${response.statusCode}');
    }

    final List data = jsonDecode(response.body);
    List<AcuerdoModel> acuerdos = [];

    for (var acuerdoJson in data) {
      try {
        final idOferta = acuerdoJson['id_oferta'];

        // Corrección de URL de Oferta
        String urlBaseLimpia = baseUrlOfertas.endsWith('/')
            ? baseUrlOfertas.substring(0, baseUrlOfertas.length - 1)
            : baseUrlOfertas;
        final uriOferta = Uri.parse('$urlBaseLimpia/$idOferta/');

        final ofertaResponse = await http.get(
          uriOferta,
          headers: {'Authorization': 'Token $token'},
        );

        if (ofertaResponse.statusCode != 200) {
          debugPrint('⚠️ Oferta $idOferta no encontrada (404). Saltando.');
          continue;
        }

        final ofertaJson = jsonDecode(ofertaResponse.body);

        // ============================================================
        // 🛠️ PARCHE: CORRECCIÓN DE DATOS (TEXTO A NÚMEROS)
        // ============================================================

        // Tipo de Viaje
        if (ofertaJson['tipoViaje'] is String) {
          String texto = ofertaJson['tipoViaje'].toString().toLowerCase();
          if (texto.contains('vuelta') && texto.contains('ida')) {
            ofertaJson['tipoViaje'] = 2; // idaYVuelta
          } else if (texto == 'vuelta') {
            ofertaJson['tipoViaje'] = 1;
          } else {
            ofertaJson['tipoViaje'] = 0; // ida
          }
        }

        // Datos del Viaje interno
        if (ofertaJson['viaje'] != null && ofertaJson['viaje'] is Map) {
          var viajeJson = ofertaJson['viaje'];

          // Tipo Transporte
          if (viajeJson['tipoTransporte'] is String) {
            String t = viajeJson['tipoTransporte'].toString().toLowerCase();
            if (t == 'ligero') viajeJson['tipoTransporte'] = 0;
            else if (t == 'pesado') viajeJson['tipoTransporte'] = 2;
            else viajeJson['tipoTransporte'] = 1; // moderado
          }

          // Tipo Mercancía
          if (viajeJson['tipoMercancia'] is String) {
            String m = viajeJson['tipoMercancia'].toString().toLowerCase();
            if (m == 'ligera') viajeJson['tipoMercancia'] = 0;
            else if (m == 'pesada') viajeJson['tipoMercancia'] = 2;
            else viajeJson['tipoMercancia'] = 1; // moderada
          }
        }
        // ============================================================

        // Precio seguro
        double precioParsed = 0.0;
        if (ofertaJson['precio'] != null) {
          precioParsed = double.tryParse(ofertaJson['precio'].toString()) ?? 0.0;
        }

        final pagoSimulado = PagoModel(
          idPago: acuerdoJson['id_pago'] ?? 0,
          total: precioParsed,
          estadoPago: 'Pendiente',
        );
        int idComercianteReal = 0;
        if (ofertaJson['id_comerciante'] != null) {
          idComercianteReal = int.tryParse(ofertaJson['id_comerciante'].toString()) ?? 0;
        } else if (ofertaJson['comerciante'] != null) {
          idComercianteReal = int.tryParse(ofertaJson['comerciante'].toString()) ?? 0;
        }
        acuerdos.add(AcuerdoModel(
          idAcuerdo: acuerdoJson['id_acuerdo'] ?? 0,
          estadoAcuerdo: acuerdoJson['estadoAcuerdo'] ?? 'Activo',
          viajesRealizados: acuerdoJson['viajesRealizados'] ?? 0,
          oferta: OfertaModel.fromJson(ofertaJson),
          pago: pagoSimulado,
          conductorId: acuerdoJson['id_conductor'] ?? 0,
          comercianteId:idComercianteReal,
        ));

      } catch (e) {
        debugPrint('❌ Error procesando acuerdo ID ${acuerdoJson['id_acuerdo']}: $e');
      }
    }
    if (conductorId != null) {
      // Si soy conductor, solo dejo pasar acuerdos donde YO soy el conductor
      acuerdos = acuerdos.where((a) => a.conductorId == conductorId).toList();
    }
    if (comercianteId != null) {
      // Si soy comerciante, solo dejo pasar acuerdos donde la oferta es MÍA
      acuerdos = acuerdos.where((a) => a.comercianteId == comercianteId).toList();
    }
    // 👆👆👆 FIN DEL FILTRO MANUAL 👆👆👆

    debugPrint('Acuerdos filtrados y listos: ${acuerdos.length}');
    return acuerdos;
  }
  Future<void> cancelarAcuerdo(int acuerdoId) async {
    final token = await obtenerTokenDelUsuario();

    // 1. CORRECCIÓN DE URL (El error suele estar aquí)
    // Aseguramos que la base termine en barra '/'
    String baseUrl = baseUrlAcuerdos.endsWith('/')
        ? baseUrlAcuerdos
        : '$baseUrlAcuerdos/';

    // Construimos la ruta: .../api/acuerdos/15/cancelar/
    final uri = Uri.parse('${baseUrl}${acuerdoId}/cancelar/');

    debugPrint('🚀 Intentando cancelar en: $uri');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      // Algunos backends requieren un cuerpo JSON vacío, otros no.
      // Enviar esto suele ser seguro:
      body: jsonEncode({'estado': 'cancelado'}),
    );

    debugPrint('📥 Respuesta Cancelar: ${response.statusCode}');

    // 2. VALIDACIÓN
    if (response.statusCode == 200 || response.statusCode == 204) {
      // ¡Éxito! No hacemos nada y dejamos que el ViewModel siga.
      return;
    } else {
      // Si falló (404, 500, etc), lanzamos error para que el ViewModel restaure la tarjeta.
      throw Exception('Error Backend: ${response.statusCode} - ${response.body}');
    }
  }
  Future<void> crearAlerta({required int comercianteId, required String mensaje}) async {
    final token = await obtenerTokenDelUsuario();

    // Aseguramos la URL con barra al final
    String url = baseUrlAlertas.endsWith('/') ? baseUrlAlertas : '$baseUrlAlertas/';
    final uri = Uri.parse(url);

    debugPrint('📤 Creando alerta para comerciante $comercianteId en: $uri');

    // TRUCO: Enviamos el ID con varios nombres para que Django no tenga excusa
    final body = {
      "comerciante": comercianteId,     // Nombre estándar
      "comerciante_id": comercianteId,  // Nombre de base de datos
      "id_comerciante": comercianteId,  // Nombre común
      "mensaje": mensaje,
      "leido": false,                   // Obligatorio para tu DB
    };

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Token $token',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Alerta creada exitosamente.');
      } else {
        // Si falla, solo lo imprimimos en consola, no rompemos la app
        debugPrint('⚠️ Alerta rechazada por el backend (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      debugPrint('⚠️ Error de conexión al enviar alerta: $e');
    }
  }

  Future<void> confirmarPago(int acuerdoId) async {
    final token = await obtenerTokenDelUsuario();
    final response = await http.post(
      Uri.parse('$baseUrlAcuerdos$acuerdoId/confirmar_pago/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode({'estadoPago': 'Pagado'}), // opcional, según tu backend
    );
    if (response.statusCode != 200) {
      throw Exception(
          'Error al confirmar pago: ${response.statusCode} - ${response.body}');
    }
  }

  // --- NUEVO MÉTODO PARA GPS ---
  Future<LatLng?> obtenerUbicacionActual() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Verificar si el GPS está prendido
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('El servicio de ubicación está desactivado.');
      return null;
    }

    // 2. Verificar permisos
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('Permisos de ubicación denegados');
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('Permisos de ubicación denegados permanentemente');
      return null;
    }

    // 3. Obtener posición
    try {
      Position position = await Geolocator.getCurrentPosition();
      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      debugPrint("Error obteniendo GPS: $e");
      return null;
    }
  }


  Future<void> eliminarVehiculo(int idVehiculo) async {
    final token = await obtenerTokenDelUsuario();
    final url = Uri.parse('${ApiService.baseUrlVehiculo}$idVehiculo/');

    final response = await http.delete(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    debugPrint('📤 Eliminando vehículo ID: $idVehiculo');
    debugPrint('📥 Respuesta del backend: ${response.body}');

    if (response.statusCode != 204) {
      throw Exception('Error al eliminar vehículo: ${response.statusCode} - ${response.body}');
    }
  }

  static Future<http.Response> getConToken(String endpoint) async {
    final token = await obtenerToken();

    return await http.get(
      Uri.parse("$baseUrlUsuarios$endpoint"),
      headers: {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Token $token",
      },
    );
  }

  static Future<http.Response> cambiarContrasena(
      Map<String, String> data
      ) async {
    final token = await ApiService.obtenerToken();

    final url = Uri.parse("${baseUrlUsuarios}cambiar-contrasena/");

    return await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(data),
    );
  }
}



