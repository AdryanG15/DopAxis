import 'dart:math';

import 'package:dopaxis_app/connections/areas.dart';
import 'package:dopaxis_app/connections/exam.dart';
import 'package:dopaxis_app/main.dart';
import 'package:dopaxis_app/ui/helpers/colors.dart';
import 'package:dopaxis_app/ui/helpers/navigate.dart';
import 'package:dopaxis_app/ui/simulators/select_areas_modal.dart';
import 'package:dopaxis_app/ui/widgets/loading.dart';
import 'package:dopaxis_app/ui/widgets/pay_information.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:quickalert/quickalert.dart';
import 'package:dopaxis_app/connections/auth.dart';

class SimulatorsPage extends StatefulWidget {
  final keyS;
  const SimulatorsPage({super.key, required this.keyS});

  @override
  State<SimulatorsPage> createState() => _SimulatorsPageState();
}

class _SimulatorsPageState extends State<SimulatorsPage> {
  static const _pageSize = 25;

  final PagingController _pagingController = PagingController(firstPageKey: 1);
  int area = 0;
  bool loading = true;

  loadData(pageKey) async {
    try {
      if (area == 0) {
        var response = await AreasConnections().getAreaEspecialidad(pageKey);
        
        // Verificar que la respuesta no sea null y tenga la estructura esperada
        if (response != null && response['data'] != null) {
          final isLastPage = response['data'].length < _pageSize;
          if (isLastPage) {
            _pagingController.appendLastPage(response['data']);
          } else {
            final nextPageKey = pageKey + 1;
            _pagingController.appendPage(response['data'], nextPageKey);
          }
        } else {
          // Si no hay datos, agregar página vacía
          _pagingController.appendLastPage([]);
        }
      } else {
        var response = await AreasConnections().getAreaEspecialidadVisual(pageKey);
        
        // Verificar que la respuesta no sea null y tenga la estructura esperada
        if (response != null && response['data'] != null) {
          final isLastPage = response['data'].length < _pageSize;
          if (isLastPage) {
            _pagingController.appendLastPage(response['data']);
          } else {
            final nextPageKey = pageKey + 1;
            _pagingController.appendPage(response['data'], nextPageKey);
          }
        } else {
          // Si no hay datos, agregar página vacía
          _pagingController.appendLastPage([]);
        }
      }
    } catch (e) {
      debugPrint('Error loading data: $e');
      // En caso de error, agregar página vacía para evitar crash
      _pagingController.appendLastPage([]);
    }
  }

  @override
  void initState() {
    _pagingController.addPageRequestListener((pageKey) {
      loadData(pageKey);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSmallPhone = MediaQuery.of(context).size.shortestSide < 400;
    
    return Padding(
        padding: EdgeInsets.all(isSmallPhone ? 8.0 : 10.0),
        child: CustomScrollView(
          slivers: <Widget>[
            SliverList(
              delegate: SliverChildListDelegate(
                [
                  Column(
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
                              icon: Icon(Icons.menu, size: isSmallPhone ? 20 : 24)),
                          IconButton(
                              padding: EdgeInsets.all(0.0),
                              onPressed: () {
                                Get.toNamed("/notifications");
                              },
                              icon: Icon(Icons.notifications, size: isSmallPhone ? 20 : 24))
                        ],
                      ),
                      _header(),
                      SizedBox(
                        height: isSmallPhone ? 15 : 20,
                      ),
                      _completeExamen(),
                      SizedBox(
                        height: isSmallPhone ? 15 : 20,
                      ),
                      _area(),
                      SizedBox(
                        height: isSmallPhone ? 8 : 10,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PagedSliverList(
              pagingController: _pagingController,
              builderDelegate: PagedChildBuilderDelegate(
                  itemBuilder: (context, item, index) => _modelCard(item)),
            ),
          ],
        ));
  }

  Column _modelCard(item) {
    return Column(
      children: [
        Material(
          elevation: 2,
          borderRadius: BorderRadius.all(Radius.circular(20)),
          child: ListTile(
            leading: CircleAvatar(
              child: Center(
                child: Text(
                    "${item['attributes']['Titulo'].toString().split(" ")[0][0]}"),
              ),
              backgroundColor: generarColorPastel(),
            ),
            onTap: () async {
              await navigateMembership(context, () {
                return showDialog(
                    context: context,
                    builder: (context) {
                      return SelectAreasModal(
                          idSelect: item['id'].toString(),
                          titleSelect: item['attributes']['Titulo'].toString(),
                          area: area);
                    });
              });
            },
            title: Text(
              "${item['attributes']['Titulo']}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Divider()
      ],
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

  Row _area() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () async {
            setState(() {
              area = 0;

              _pagingController.refresh();
            });

            // loadData(0);
          },
          child: Container(
            color: Colors.transparent,
            width: 130,
            child: Column(
              children: [
                Text(
                  "Especializado",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  height: 5,
                ),
                area != 0
                    ? SizedBox()
                    : Material(
                        elevation: 2,
                        borderRadius: BorderRadius.only(
                            topRight: Radius.circular(20.0),
                            topLeft: Radius.circular(20.0)),
                        child: Container(
                          width: double.infinity,
                          height: 5,
                          decoration: BoxDecoration(
                              color: Color.fromRGBO(89, 237, 178, 1),
                              borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(20.0),
                                  topLeft: Radius.circular(20.0))),
                        ),
                      )
              ],
            ),
          ),
        ),
        SizedBox(
          width: 15,
        ),
        GestureDetector(
          onTap: () {
            setState(() {
              area = 1;
              _pagingController.refresh();
            });
          },
          child: Container(
            width: 60,
            color: Colors.transparent,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Visual",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  height: 5,
                ),
                area != 1
                    ? SizedBox()
                    : Material(
                        elevation: 2,
                        borderRadius: BorderRadius.only(
                            topRight: Radius.circular(20.0),
                            topLeft: Radius.circular(20.0)),
                        child: Container(
                          width: double.infinity,
                          height: 5,
                          decoration: BoxDecoration(
                              color: Color.fromRGBO(89, 237, 178, 1),
                              borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(20.0),
                                  topLeft: Radius.circular(20.0))),
                        ),
                      )
              ],
            ),
          ),
        )
      ],
    );
  }

  Container _completeExamen() {
    return Container(
        width: double.infinity,
        height: 106,
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          color: colorGeneralBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17.49),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                        text: TextSpan(children: [
                      TextSpan(
                        text: "280",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.70,
                        ),
                      ),
                      TextSpan(text: "Preguntas")
                    ])),
                    SizedBox(
                      height: 5,
                    ),
                    Flexible(
                      child: Text(
                        'Examen completo de 280 preguntas',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ElevatedButton(
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.white),
                    onPressed: () async {
                      await navigateMembership(context, () async {
                        getLoadingModal(context);
                        var idExam = await ExamConnections()
                            .generateTotalExam("Completo");
                        Get.back();
                        Get.toNamed("/exam?id=${idExam['data']}");
                      });
                    },
                    child: Text(
                      "Haz el examen",
                      style: TextStyle(fontSize: 13),
                    )),
              )
            ],
          ),
        ));
  }

  Container _header() {
    final bool isSmallPhone = MediaQuery.of(context).size.shortestSide < 400;
    
    return Container(
      width: double.infinity,
      child: Text(
        "Hola, ${localStorage!.getString("name").toString().split(" ")[0]}",
        style: TextStyle(
          fontSize: isSmallPhone ? 18 : 20, 
          fontWeight: FontWeight.bold
        ),
      ),
    );
  }

  // Verificar suscripción antes de permitir acceso
  Future<void> navigateMembership(BuildContext context, Function callback) async {
    try {
      // PRIMERO: Verificar acceso vitalicio
      if (AuthConnections.hasCurrentUserLifetimeAccess()) {
        debugPrint('🌟 Usuario con acceso vitalicio detectado en simuladores');
        callback();
        return;
      }

      // SEGUNDO: Verificar si el usuario tiene suscripción activa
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
            debugPrint('✅ Membresía activa, permitiendo acceso a simuladores');
            callback();
            return;
          } else {
            debugPrint('❌ Membresía expirada el: $endDateTime');
          }
        } catch (e) {
          debugPrint('❌ Error parseando fecha de expiración: $e');
        }
      }
      
      // Usuario no tiene suscripción activa ni acceso vitalicio, mostrar modal de suscripción
      debugPrint('🔒 No hay acceso activo, mostrando modal de suscripción en simuladores');
      _showSubscriptionRequiredDialog(context);
    } catch (e) {
      debugPrint('❌ Error verificando membresía en simuladores: $e');
      _showSubscriptionRequiredDialog(context);
    }
  }

  void _showSubscriptionRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.lock, color: Colors.orange, size: 24),
              SizedBox(width: 8),
              Text("Contenido Premium"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Este contenido requiere una suscripción activa.",
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 12),
              Text(
                "Suscríbete para acceder a:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              _buildFeatureItem("Simuladores completos"),
              _buildFeatureItem("Exámenes personalizados"),
              _buildFeatureItem("Flashcards exclusivas"),
              _buildFeatureItem("Material de estudio premium"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showSubscriptionModal(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text("Suscribirse"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 16),
          SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  void _showSubscriptionModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return PayInformation();
      },
    );
  }

  void getLoadingModal(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );
  }
}
