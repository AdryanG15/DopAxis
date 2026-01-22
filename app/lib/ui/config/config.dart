import 'dart:math';

import 'package:dopaxis_app/connections/auth.dart';
import 'package:dopaxis_app/connections/config.dart';
import 'package:dopaxis_app/main.dart';
import 'package:dopaxis_app/ui/helpers/colors.dart';
import 'package:dopaxis_app/ui/widgets/loading.dart';
import 'package:dopaxis_app/ui/widgets/pay_information.dart';
import 'package:dopaxis_app/ui/widgets/dopaxis_logo.dart';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:quickalert/quickalert.dart';
import 'package:url_launcher/url_launcher.dart';

class ConfigPage extends StatefulWidget {
  final keyS;

  const ConfigPage({super.key, required this.keyS});

  @override
  State<ConfigPage> createState() => _ConfigPageState();
}

class _ConfigPageState extends State<ConfigPage> {
  bool enable = false;
  TextEditingController _name = TextEditingController();
  TextEditingController _state = TextEditingController();
  TextEditingController _university = TextEditingController();
  TextEditingController _email = TextEditingController();
  TextEditingController _password = TextEditingController();
  String idMem = "";
  String status = "";
  @override
  void initState() {
    loadData();
    super.initState();
  }

  loadData() async {
    try {
      var response = await ConfigConnections().getProfileInfo();
      
      // Verificar que la respuesta no sea null y tenga la estructura esperada
      if (response != null && response['id'] != null) {
        var membership = await AuthConnections().getMembership(response['id']);
        
        setState(() {
          if (membership != null && membership['data'] != null && membership['data'].length > 0) {
            idMem = membership['data'][0]['attributes']['Id_Membresia'].toString();
            status = membership['data'][0]['attributes']['Status'].toString();
          }
          
          _name.text = response['name'] ?? '';
          _state.text = response['state'] ?? '';
          _university.text = response['university'] ?? '';
          _email.text = response['email'] ?? '';
        });
      } else {
        // Si no hay datos del perfil, establecer valores por defecto
        setState(() {
          _name.text = '';
          _state.text = '';
          _university.text = '';
          _email.text = '';
        });
      }
    } catch (e) {
      debugPrint('Error loading profile data: $e');
      // En caso de error, establecer valores por defecto
      setState(() {
        _name.text = '';
        _state.text = '';
        _university.text = '';
        _email.text = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(10.0),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                    padding: EdgeInsets.all(0.0),
                    onPressed: () {
                      widget.keyS.currentState!.openDrawer();
                    },
                    icon: Icon(Icons.menu)),
                IconButton(
                    padding: EdgeInsets.all(0.0),
                    onPressed: () {
                      Get.toNamed("/notifications");
                    },
                    icon: Icon(Icons.notifications))
              ],
            ),
            // Logo horizontal debajo del menú hamburguesa
            SizedBox(height: 20),
            Center(
              child: Container(
                height: 80,
                child: DopAxisLogo(
                  size: 70,
                  showText: false,
                  variant: 'horizontal',
                ),
              ),
            ),
            SizedBox(height: 20),
            Center(
              child: Text(
                "Mi Cuenta",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            localStorage!.getString("membresia") == "activa"
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ">Tu membresía está actualmente activa.",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 11, 128, 89)),
                      ),
                      Text(
                        "Fin: ${convertDate(localStorage!.getString("endDate"))} ",
                        style: TextStyle(color: Colors.black),
                      ),
                      Text(
                        "Estado: ${status} ",
                        style: TextStyle(color: Colors.black),
                      )
                    ],
                  )
                : Column(
                    children: [
                                              Text(
                            "En este momento, no dispones de una membresía activa. ¡Actualiza a la membresía premium para aprovechar al máximo todas las funciones de DopAxis!",
                          style: TextStyle(
                            fontSize: MediaQuery.of(context).size.shortestSide >= 600 ? 16 : 14,
                          ),
                          textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height: MediaQuery.of(context).size.shortestSide >= 600 ? 10 : 5,
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.shortestSide >= 600 ? 300 : double.infinity,
                        child: ElevatedButton(
                            onPressed: () {
                              showDialog(
                                  context: context,
                                  builder: (context) {
                                    return PayInformation();
                                  });
                            },
                            child: Text("Suscribirse en DopAxis")),
                      ),
                      SizedBox(
                        height: MediaQuery.of(context).size.shortestSide >= 600 ? 10 : 5,
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.shortestSide >= 600 ? 300 : double.infinity,
                        child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.greenAccent),
                            onPressed: () async {
                              getLoadingModal(context);
                              await AuthConnections()
                                  .getMembership(localStorage!.getInt("id"));
                              setState(() {});
                              Get.back();
                            },
                            child: Text(
                              "Recargar el estado de membresía.",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            )),
                      ),
                    ],
                  ),
            SizedBox(
              height: 10,
            ),
            enable
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _password.clear();
                            enable = false;
                          });
                        },
                        child: Text(
                          "Cancelar",
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      ElevatedButton(
                          onPressed: () async {
                            var update = await ConfigConnections()
                                .updateProfileInfo(
                                    _name.text,
                                    _state.text,
                                    _university.text,
                                    _email.text,
                                    _password.text);
                            if (update != "OK") {
                              await QuickAlert.show(
                                  title: "Alerta",
                                  context: context,
                                  type: QuickAlertType.error,
                                  text: update.toString(),
                                  confirmBtnText: 'Aceptar');
                            } else {
                              await QuickAlert.show(
                                  title: "Alerta",
                                  context: context,
                                  type: QuickAlertType.success,
                                  text: "Completado.",
                                  confirmBtnText: 'Aceptar');
                              setState(() {
                                enable = false;
                              });
                            }
                            _password.clear();
                          },
                          child: Text("Guardar"))
                    ],
                  )
                : SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.end,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        localStorage!.getString("membresia") != "activa" ||
                                localStorage!.getString("type") != "0" ||
                                status == "canceled" ||
                                status == ""
                            ? Container()
                            : Wrap(
                                children: [
                                 status == "canceled" ?    ElevatedButton(
                                      onPressed: () {
                                        showDialog(
                                            context: context,
                                            builder: (context) {
                                              return PayInformation();
                                            });
                                      },
                                      child: Text("Suscribirse en DopAxis")):Container(),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.redAccent),
                                      onPressed: () async {
                                        await QuickAlert.show(
                                            title: "Cancelar Membresía",
                                            context: context,
                                            type: QuickAlertType.warning,
                                            showCancelBtn: true,
                                            cancelBtnText: 'Cancelar',
                                            text: "",
                                            onConfirmBtnTap: () async {
                                              getLoadingModal(context);
                                              var update =
                                                  await AuthConnections()
                                                      .cancelMembership(userId: int.parse(idMem));
                                              await loadData();
                                              Get.back();
                                              Get.back();
                                            },
                                            confirmBtnText: 'Aceptar');
                                      },
                                      child: Text(
                                        "Cancelar Membresía",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white),
                                      )),
                                ],
                              ),
                        ElevatedButton(
                            onPressed: () async {
                              await QuickAlert.show(
                                  title: "Alerta",
                                  context: context,
                                  type: QuickAlertType.warning,
                                  text:
                                      "Si prefieres no modificar la contraseña, simplemente deja el campo correspondiente en blanco.",
                                  confirmBtnText: 'Aceptar');
                              setState(() {
                                enable = true;
                              });
                            },
                            child: Text("Editar")),
                      ],
                    ),
                  ),
            SizedBox(
              height: 10,
            ),
            _model("Nombre", _name),
            _model("Estado", _state),
            _model("Universidad", _university),
            _model("Correo", _email),
            _model("Contraseña", _password),
            SizedBox(height: 30),
            Divider(),
            // Sección de eliminación de cuenta (requerido por Apple Guideline 5.1.1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Eliminar Cuenta",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red[700],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Puedes eliminar tu cuenta y todos tus datos de forma permanente. Esta acción no se puede deshacer.",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => _showDeleteAccountDialog(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[600],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "Eliminar Mi Cuenta",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                children: [
                  Text(
                    "Consulta nuestros:",
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => launchUrl(Uri.parse('https://www.apple.com/legal/internet-services/itunes/dev/stdeula/')),
                        child: Text(
                          "Términos de Uso",
                          style: TextStyle(
                            color: primaryColor,
                            decoration: TextDecoration.underline,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Text(" y ", style: TextStyle(fontSize: 13)),
                      GestureDetector(
                        onTap: () => launchUrl(Uri.parse('https://github.com/Fonles-CIA-LTDA/privacys/blob/main/privacy_doc_doc')),
                        child: Text(
                          "Política de Privacidad",
                          style: TextStyle(
                            color: primaryColor,
                            decoration: TextDecoration.underline,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Material _model(label, controllerParam) {
    return Material(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: TextField(
          enabled: enable,
          controller: controllerParam,
          decoration: InputDecoration(
              label: Text(
            label,
            style: TextStyle(fontWeight: FontWeight.bold),
          )),
        ),
      ),
    );
  }

  Material _modelListTile(prefix, name, puntuation) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.all(Radius.circular(20)),
      child: ListTile(
        leading: CircleAvatar(
          child: Center(
            child: Text(prefix),
          ),
          backgroundColor: generarColorPastel(),
        ),
        onTap: () {},
        title: Text(
          name,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "Fecha: 28-12-2023",
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Puntuación",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            Text(
              puntuation,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }

  Color generarColorPastel() {
    Random random = Random();

    // Generar componentes de color
    int red = 200 + random.nextInt(56); // Rango: 200-255
    int green = 200 + random.nextInt(50); // Rango: 200-255
    int blue = 200 + random.nextInt(50); // Rango: 200-255

    // Crear y devolver el color pastel
    return Color.fromARGB(255, red, green, blue);
  }

  // Mostrar diálogo de confirmación para eliminar cuenta
  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Text('Eliminar Cuenta', style: TextStyle(fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¿Estás seguro de que quieres eliminar tu cuenta?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 12),
              Text(
                'Esta acción:',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 8),
              Text(
                '• Eliminará permanentemente tu cuenta\n'
                '• Borrará todos tus datos y progreso\n'
                '• Cancelará cualquier suscripción activa\n'
                '• No se puede deshacer',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancelar',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
            ElevatedButton(
              onPressed: () => _confirmDeleteAccount(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
              ),
              child: Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }

  // Confirmar eliminación de cuenta
  Future<void> _confirmDeleteAccount() async {
    Navigator.of(context).pop(); // Cerrar diálogo anterior
    
    try {
      final userId = localStorage!.getInt("id");
      if (userId == null) {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: 'Error',
          text: 'No se pudo identificar tu cuenta',
        );
        return;
      }

      // Mostrar loading
      getLoadingModal(context);
      
      final result = await AuthConnections().deleteAccount(userId: userId);
      
      Get.back(); // Cerrar loading
      
      if (result[0]) {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.success,
          title: 'Cuenta Eliminada',
          text: 'Tu cuenta ha sido eliminada exitosamente',
          confirmBtnText: 'Aceptar',
        );
        
        // Redirigir al login
        Get.offAllNamed('/login');
      } else {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: 'Error',
          text: result[1] ?? 'Error al eliminar la cuenta',
        );
      }
    } catch (e) {
      Get.back(); // Cerrar loading
      await QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: 'Error',
        text: 'Error inesperado al eliminar la cuenta',
      );
    }
  }

  convertDate(date) {
    if (date.toString().isNotEmpty) {
      DateTime fecha =
          DateTime.fromMillisecondsSinceEpoch(int.parse(date) * 1000);

      // Formatea la fecha en el formato que deseas
      String fechaFormateada =
          "${fecha.day}/${fecha.month}/${fecha.year} ${fecha.hour}:${fecha.minute}";
      return fechaFormateada;
    } else {
      return "";
    }
  }
}
