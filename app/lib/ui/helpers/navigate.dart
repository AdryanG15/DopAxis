import 'package:flutter/material.dart';
import 'package:dopaxis_app/connections/auth.dart';
import 'package:dopaxis_app/main.dart';
import 'package:quickalert/quickalert.dart';
import 'package:get/get.dart';
import 'package:dopaxis_app/ui/widgets/pay_information.dart';

Future<void> navigateMembership(context, functions) async {
  try {
    // PRIMERO: Verificar acceso vitalicio
    if (AuthConnections.hasCurrentUserLifetimeAccess()) {
      debugPrint('🌟 Usuario con acceso vitalicio detectado');
      functions();
      return;
    }

    // SEGUNDO: Verificar si el usuario tiene suscripción activa usando múltiples claves
    final membership = localStorage!.getString("membership");
    final membresia = localStorage!.getString("membresia");
    final membershipEndDate = localStorage!.getString("membershipEndDate");
    final endDate = localStorage!.getString("endDate");
    
    // Verificar si hay membresía activa
    bool hasActiveMembership = false;
    String? endDateToCheck;
      
    // Verificar usando claves nuevas
    if (membership == "true" && membershipEndDate != null) {
      hasActiveMembership = true;
      endDateToCheck = membershipEndDate;
    }
    // Verificar usando claves viejas
    else if (membresia == "activa" && endDate != null) {
      hasActiveMembership = true;
      endDateToCheck = endDate;
    }
    
    if (hasActiveMembership && endDateToCheck != null) {
      // Verificar si la suscripción no ha expirado
      try {
        final endDateTimestamp = int.parse(endDateToCheck);
        final endDateTime = endDateTimestamp < 9999999999 
            ? DateTime.fromMillisecondsSinceEpoch(endDateTimestamp * 1000) 
            : DateTime.fromMillisecondsSinceEpoch(endDateTimestamp);
        
        if (endDateTime.isAfter(DateTime.now())) {
          // Usuario tiene suscripción activa, permitir acceso
          debugPrint('✅ Membresía activa, permitiendo acceso');
          functions();
          return;
        } else {
          debugPrint('❌ Membresía expirada el: $endDateTime');
        }
      } catch (e) {
        debugPrint('❌ Error parseando fecha de expiración: $e');
      }
    }
    
    // Usuario no tiene suscripción activa ni acceso vitalicio, mostrar modal de suscripción
    debugPrint('🔒 No hay acceso activo, mostrando modal de suscripción');
    _showSubscriptionRequiredDialog(context);
  } catch (e) {
    debugPrint('❌ Error verificando membresía: $e');
    _showSubscriptionRequiredDialog(context);
  }
}

void _showSubscriptionRequiredDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) {
      final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
      
      return AlertDialog(
        content: Container(
          width: isTablet ? 400 : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: isTablet ? 15 : 10,
              ),
              Center(
                child: Icon(
                  Icons.info,
                  color: Colors.blue,
                  size: isTablet ? 40 : 30,
                ),
              ),
              SizedBox(
                height: isTablet ? 15 : 10,
              ),
              Text(
                "Disponible sólo para suscriptores",
                style: TextStyle(
                  fontWeight: FontWeight.bold, 
                  fontSize: isTablet ? 18 : 15
                ),
              ),
              SizedBox(
                height: isTablet ? 15 : 10,
              ),
              Text(
                "¿Deseas suscribirte ahora?",
                style: TextStyle(fontSize: isTablet ? 16 : 13),
              ),
              SizedBox(
                height: isTablet ? 15 : 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      Get.back();
                    },
                    child: Text("No"),
                  ),
                  SizedBox(
                    width: isTablet ? 15 : 10,
                  ),
                  ElevatedButton(
                    onPressed: () {
                      showDialog(
                        context: context, 
                        builder: (context) {
                          return PayInformation();
                        },
                      );
                    }, 
                    child: Text("Si"),
                  ),
                ],
              )
            ],
          ),
        ),
      );
    },
  );
}
