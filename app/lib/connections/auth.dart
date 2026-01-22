import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dopaxis_app/helpers/server.dart';
import 'package:dopaxis_app/main.dart';
import 'package:flutter/foundation.dart';

class AuthConnections {
  String pathLogin = "/api/auth/local";
  String pathMembership = "/api/membresias";
  String pathRegister = "/api/auth/local/register";
  String generalServer = "https://admin.docdocenarm.com";
  
  // Nuevas rutas para pagos nativos
  String pathCreateMembership = "/api/membresias/create-from-native-payment";
  String pathVerifyPayment = "/api/membresias/verify-payment";
  String pathCancelMembership = "/api/membresias/cancel";
  String pathRenewMembership = "/api/membresias/renew";
  String pathGetProducts = "/api/membresias/products";

  getUserByEmail(email) async {
    try {
      final Map<String, String> headers = {'Content-Type': 'application/json'};

      var response = await http.get(
          Uri.parse("$generalServer/api/users?filters[email][\$eq]=${email}"),
          headers: headers);
      var decodeData = json.decode(response.body);
      return decodeData;
    } catch (e) {
      print(e);
    }
  }

  login({email, password}) async {
    final String url = '$generalServer$pathLogin';
    final Map<String, String> headers = {'Content-Type': 'application/json'};
    final Map<String, dynamic> data = {
      'identifier': email,
      'password': password,
    };
    try {
      var response = await http.post(Uri.parse(url),
          headers: headers, body: jsonEncode(data))
          .timeout(Duration(seconds: 30));
      
      if (response.statusCode == 200) {
        var decodeData = json.decode(response.body);
        localStorage!.setString("jwt", decodeData['jwt']);
        localStorage!.setInt("id", decodeData['user']['id']);
        localStorage!.setString("email", decodeData['user']['email']);
        localStorage!.setString("name", decodeData['user']['name']);
        localStorage!.setString("state", decodeData['user']['state']);
        localStorage!.setString("university", decodeData['user']['university']);
        return [true, ""];
      } else {
        var decodeData = json.decode(response.body);
        String errorMessage = "Error de conexión";
        if (decodeData['error'] != null && decodeData['error']['message'] != null) {
          errorMessage = decodeData['error']['message'];
        } else if (response.statusCode == 401) {
          errorMessage = "Credenciales incorrectas";
        } else if (response.statusCode == 404) {
          errorMessage = "Servicio no disponible";
        } else if (response.statusCode >= 500) {
          errorMessage = "Error del servidor. Intenta más tarde";
        }
        return [false, errorMessage];
      }
    } catch (e) {
      String errorMessage = "Error de conexión";
      if (e.toString().contains('SocketException')) {
        errorMessage = "No hay conexión a internet";
      } else if (e.toString().contains('TimeoutException')) {
        errorMessage = "Tiempo de espera agotado";
      } else if (e.toString().contains('FormatException')) {
        errorMessage = "Error en el formato de respuesta";
      }
      return [false, errorMessage];
    }
  }

  Future registerUser({name, mail, password, state, university}) async {
    final String url = '$generalServer$pathRegister';
    final Map<String, String> headers = {'Content-Type': 'application/json'};
    final Map<String, dynamic> data = {
      'username': mail,
      'email': mail,
      'password': password,
      'name': name,
      'state': state,
      'university': university
    };
    try {
      var response = await http.post(Uri.parse(url),
          headers: headers, body: jsonEncode(data));
      var decodeData = json.decode(response.body);
      if (response.statusCode != 200) {
        return [false, decodeData['error']['message']];
      } else {
        localStorage!.setString("jwt", decodeData['jwt']);
        localStorage!.setInt("id", decodeData['user']['id']);
        localStorage!.setString("email", decodeData['user']['email']);
        localStorage!.setString("name", decodeData['user']['name']);
        localStorage!.setString("state", decodeData['user']['state']);
        localStorage!.setString("university", decodeData['user']['university']);
        return [true, ""];
      }
    } catch (e) {
      return [false, "Error de conexión"];
    }
  }

  getMembership(userId) async {
    try {
      var response = await http.get(
          Uri.parse("$generalServer$pathMembership?filters[user][\$eq]=$userId"),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': "Bearer ${localStorage!.getString("jwt")}"
          });
      
      if (response.statusCode == 200) {
        var decodeData = json.decode(response.body);
        if (decodeData != null && decodeData['data'] != null && decodeData['data'].length > 0) {
          // Estandarizar claves de localStorage
          localStorage!.setString("membresia", "activa");
          localStorage!.setString("membership", "true");
          localStorage!.setString("membershipType", decodeData['data'][0]['attributes']['planType']);
          localStorage!.setString("membershipEndDate", decodeData['data'][0]['attributes']['endDate'].toString());
          localStorage!.setString("endDate", decodeData['data'][0]['attributes']['endDate'].toString());
          localStorage!.setString("type", decodeData['data'][0]['attributes']['planType']);
          return decodeData['data'][0];
        } else {
          // Estandarizar claves de localStorage para membresía inactiva
          localStorage!.setString("membresia", "close");
          localStorage!.setString("membership", "false");
          localStorage!.remove("membershipType");
          localStorage!.remove("membershipEndDate");
          localStorage!.remove("endDate");
          localStorage!.setString("type", "-1");
          return null;
        }
      } else {
        debugPrint('Error getting membership: ${response.statusCode}');
        // Estandarizar claves de localStorage para error
        localStorage!.setString("membresia", "close");
        localStorage!.setString("membership", "false");
        localStorage!.remove("membershipType");
        localStorage!.remove("membershipEndDate");
        localStorage!.remove("endDate");
        localStorage!.setString("type", "-1");
        return null;
      }
    } catch (e) {
      debugPrint('Exception getting membership: $e');
      // Estandarizar claves de localStorage para excepción
      localStorage!.setString("membresia", "close");
      localStorage!.setString("membership", "false");
      localStorage!.remove("membershipType");
      localStorage!.remove("membershipEndDate");
      localStorage!.remove("endDate");
      localStorage!.setString("type", "-1");
      return null;
    }
  }

  // Crear membresía desde pago nativo
  Future createMembershipFromNativePayment({
    required int userId,
    required String planType,
    required String transactionId,
    required String platform,
    required double amount,
    required int startDate,
    required int endDate,
  }) async {
    try {
      final String url = '$generalServer$pathCreateMembership';
      debugPrint('Creating membership with URL: $url');
      debugPrint('Request data: userId=$userId, planType=$planType, transactionId=$transactionId, platform=$platform, amount=$amount, startDate=$startDate, endDate=$endDate');
      
      var response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': "Bearer ${localStorage!.getString("jwt")}"
        },
        body: jsonEncode({
          'userId': userId,
          'planType': planType,
          'transactionId': transactionId,
          'platform': platform,
          'amount': amount,
          'startDate': startDate,
          'endDate': endDate,
        }),
      );
      
      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        var decodeData = json.decode(response.body);
        debugPrint('Membership created successfully in backend');
        return [true, decodeData];
      } else {
        debugPrint('Failed to create membership: ${response.statusCode} - ${response.body}');
        return [false, 'Error del servidor: ${response.statusCode}'];
      }
    } catch (e) {
      return [false, 'Error de conexión: $e'];
    }
  }

  // Mejorada validación de receipts según recomendaciones de Apple
  Future verifyPaymentStatus({
    required String transactionId,
    required String platform,
  }) async {
    try {
      // Primero intentar validar contra producción (recomendado por Apple)
      var productionResponse = await http.post(
        Uri.parse("$generalServer$pathVerifyPayment"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': "Bearer ${localStorage!.getString("jwt")}"
        },
        body: jsonEncode({
          'transactionId': transactionId,
          'platform': platform,
          'environment': 'production', // Intentar producción primero
        }),
      );

      if (productionResponse.statusCode == 200) {
        var decodeData = json.decode(productionResponse.body);
        
        // Verificar si es válido
        if (decodeData['valid'] == true) {
          return [true, decodeData];
        }
        
        // Verificar si es error 21007 (sandbox receipt en producción)
        if (decodeData['status'] == 21007 || 
            decodeData['error']?.toString().contains('21007') == true ||
            decodeData['error']?.toString().contains('Sandbox receipt used in production') == true) {
          
          // Intentar validar contra sandbox
          var sandboxResponse = await http.post(
            Uri.parse("$generalServer$pathVerifyPayment"),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': "Bearer ${localStorage!.getString("jwt")}"
            },
            body: jsonEncode({
              'transactionId': transactionId,
              'platform': platform,
              'environment': 'sandbox', // Intentar sandbox
            }),
          );

          if (sandboxResponse.statusCode == 200) {
            var sandboxData = json.decode(sandboxResponse.body);
            if (sandboxData['valid'] == true) {
              return [true, sandboxData];
            }
          }
        }
      }

      return [false, 'Validación de pago fallida'];
    } catch (e) {
      return [false, 'Error de conexión durante validación'];
    }
  }

  // Cancelar membresía
  Future cancelMembership({required int userId}) async {
    try {
      var response = await http.post(
        Uri.parse("$generalServer$pathCancelMembership"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': "Bearer ${localStorage!.getString("jwt")}"
        },
        body: jsonEncode({
          'userId': userId,
        }),
      );
      
      var decodeData = json.decode(response.body);
      return [true, decodeData];
    } catch (e) {
      return [false, e.toString()];
    }
  }

  // Renovar membresía
  Future renewMembership({
    required int userId,
    required String planType,
    required String transactionId,
    required String platform,
    required int endDate,
  }) async {
    try {
      var response = await http.post(
        Uri.parse("$generalServer$pathRenewMembership"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': "Bearer ${localStorage!.getString("jwt")}"
        },
        body: jsonEncode({
          'userId': userId,
          'planType': planType,
          'transactionId': transactionId,
          'platform': platform,
          'endDate': endDate,
        }),
      );
      
      var decodeData = json.decode(response.body);
      return [true, decodeData];
    } catch (e) {
      return [false, e.toString()];
    }
  }

  // Obtener productos disponibles
  Future getAvailableProducts() async {
    try {
      var response = await http.get(
        Uri.parse("$generalServer$pathGetProducts"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${localStorage!.getString("jwt")}"
        },
      );
      
      var decodeData = json.decode(response.body);
      return [true, decodeData];
    } catch (e) {
      return [false, e.toString()];
    }
  }

  // Eliminar cuenta de usuario (requerido por Apple Guideline 5.1.1)
  Future deleteAccount({required int userId}) async {
    try {
      var response = await http.delete(
        Uri.parse("$generalServer/api/users/$userId"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': "Bearer ${localStorage!.getString("jwt")}"
        },
      );
      
      if (response.statusCode == 200) {
        // Limpiar datos locales
        await localStorage!.clear();
        return [true, "Cuenta eliminada exitosamente"];
      } else {
        var decodeData = json.decode(response.body);
        return [false, decodeData['error']?['message'] ?? 'Error al eliminar cuenta'];
      }
    } catch (e) {
      return [false, 'Error de conexión'];
    }
  }

  // Verificar si el usuario puede eliminar su cuenta
  Future<bool> canDeleteAccount({required int userId}) async {
    try {
      var response = await http.get(
        Uri.parse("$generalServer/api/users/$userId"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${localStorage!.getString("jwt")}"
        },
      );
      
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static const Set<String> _lifetimeAccessEmails = {
    'adry15gar@gmail.com',
    'med.a7d@gmail.com',
    'docdoc.btr@gmail.com',
    'drusi.tr@gmail.com',
    'mvc_janai@hotmail.com',
    'hageo.rodriguez.smrt@gmail.com',
  };

  static bool hasLifetimeAccess(String email) {
    return _lifetimeAccessEmails.contains(email.toLowerCase());
  }

  static bool hasCurrentUserLifetimeAccess() {
    try {
      final email = localStorage?.getString("email");
      if (email != null && email.isNotEmpty) {
        return hasLifetimeAccess(email);
      }
      return false;
    } catch (e) {
      debugPrint('Error checking lifetime access: $e');
      return false;
    }
  }
}
