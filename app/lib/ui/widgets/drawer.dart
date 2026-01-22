import 'package:dopaxis_app/main.dart';
import 'package:dopaxis_app/ui/helpers/navigate.dart';
import 'package:dopaxis_app/ui/widgets/responsive_logo.dart';
import 'package:dopaxis_app/connections/auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';

getDrawer(context) {
  // Verificar acceso vitalicio
  final hasLifetimeAccess = AuthConnections.hasCurrentUserLifetimeAccess();
  final userEmail = localStorage?.getString("email") ?? "";
  final bool isSmallPhone = MediaQuery.of(context).size.shortestSide < 400;
  
  return Drawer(
    backgroundColor: Colors.white,
    child: SafeArea(
        child: Column(
      children: [
        // Header con botón de cerrar
        Container(
          padding: EdgeInsets.symmetric(horizontal: isSmallPhone ? 12 : 16, vertical: isSmallPhone ? 6 : 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(width: isSmallPhone ? 30 : 40), // Espacio para centrar el logo
              Expanded(
                child: Center(
                  child: DrawerLogo(),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(isSmallPhone ? 15 : 20),
                ),
                child: IconButton(
                  onPressed: () {
                    Get.back();
                  },
                  icon: Icon(
                    Icons.close,
                    color: Colors.grey[700],
                    size: isSmallPhone ? 18 : 20,
                  ),
                  padding: EdgeInsets.all(isSmallPhone ? 6.0 : 8.0),
                  constraints: BoxConstraints(
                    minWidth: isSmallPhone ? 30 : 36,
                    minHeight: isSmallPhone ? 30 : 36,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Indicador de acceso vitalicio
        if (hasLifetimeAccess)
          Container(
            margin: EdgeInsets.symmetric(horizontal: isSmallPhone ? 12 : 16, vertical: isSmallPhone ? 6 : 8),
            padding: EdgeInsets.all(isSmallPhone ? 10 : 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade600, Colors.purple.shade800],
              ),
              borderRadius: BorderRadius.circular(isSmallPhone ? 10 : 12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.workspace_premium,
                  color: Colors.amber.shade400,
                  size: isSmallPhone ? 20 : 24,
                ),
                SizedBox(width: isSmallPhone ? 8 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "🌟 Acceso Premium Vitalicio",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: isSmallPhone ? 12 : 14,
                        ),
                      ),
                      Text(
                        userEmail,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: isSmallPhone ? 10 : 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        // Contenido scrolleable
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 10),
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                onTap: () {
                  Get.toNamed("/home");
                },
                title: Text(
                  "Simuladores",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Text(
                  "POWERED BY DopAxis",
                  style: TextStyle(fontSize: 10),
                ),
              ),
              Divider(),
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                onTap: () {
                  navigateMembership(context, () {
                    Get.toNamed("/flash-cards/menu");
                  });
                },
                title: Text(
                  "Flash Cards",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Text(
                  "POWERED BY DopAxis",
                  style: TextStyle(fontSize: 10),
                ),
              ),
              Divider(),
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                onTap: () {
                  navigateMembership(context, () {
                    Get.toNamed("/escalas/menu");
                  });
                },
                title: Text(
                  "Escalas",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Text(
                  "POWERED BY DopAxis",
                  style: TextStyle(fontSize: 10),
                ),
              ),
              Divider(),
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                onTap: () {
                  Get.toNamed("/top-users");
                },
                title: Text(
                  "Top Usuarios",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Text(
                  "POWERED BY DopAxis",
                  style: TextStyle(fontSize: 10),
                ),
              ),
              Divider(),
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                onTap: () {
                  navigateMembership(context, () {
                    Get.toNamed("/study-material");
                  });
                },
                title: Text(
                  "Material de estudio",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Text(
                  "POWERED BY DopAxis",
                  style: TextStyle(fontSize: 10),
                ),
              ),
              Divider(),

              SizedBox(height: 20), // Espacio antes del botón de logout
            ],
          ),
        ),
        ),
        // Botón de logout fijo en la parte inferior
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: Icon(
              Icons.logout,
              color: Colors.redAccent,
            ),
            onTap: () {
              localStorage!.clear();
              Get.offAllNamed("/welcome");
            },
            title: Text(
              "Cerrar Sesión",
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent),
            ),
          ),
        ),
      ],
    )),
  );
}
