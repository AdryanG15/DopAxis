import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:dopaxis_app/connections/native_payments.dart';
import 'package:dopaxis_app/connections/auth.dart';
import 'package:dopaxis_app/main.dart';
import 'package:dopaxis_app/ui/helpers/colors.dart';
import 'package:quickalert/quickalert.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:url_launcher/url_launcher.dart';

class PayInformation extends StatefulWidget {
  const PayInformation({super.key});

  @override
  State<PayInformation> createState() => _PayInformationState();
}

class _PayInformationState extends State<PayInformation> {
  final NativePaymentsService _paymentsService = NativePaymentsService();
  List<ProductDetails> _products = [];
  bool _isLoading = false;
  bool _isAvailable = false;

  @override
  void initState() {
    super.initState();
    _initializePayments();
    _paymentsService.purchaseUpdates.listen((purchases) async {
      for (final purchase in purchases) {
        debugPrint('🛒 Processing purchase update: ${purchase.productID} - Status: ${purchase.status}');
        
        if (purchase.status == PurchaseStatus.purchased && purchase.pendingCompletePurchase) {
          final success = await _paymentsService.handlePurchaseComplete(purchase);
          
          if (success) {
            debugPrint('✅ Purchase completed successfully');
            if (mounted) {
              await _refreshMembershipAndShowSuccess();
            }
          } else {
            debugPrint('❌ Purchase processing failed');
            if (mounted) {
              _showPurchaseError(purchase);
            }
          }
        } else if (purchase.status == PurchaseStatus.error) {
          debugPrint('❌ Purchase error: ${purchase.error}');
          if (mounted) {
            _showPurchaseError(purchase);
          }
        } else if (purchase.status == PurchaseStatus.canceled) {
          debugPrint('⚠️ Purchase canceled by user');
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
        }
      }
    });
  }

  Future<void> _initializePayments() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final available = await _paymentsService.isAvailable();
      debugPrint('Inicializando pagos... Disponible: $available');
      
      if (available) {
        final products = await _paymentsService.getProducts();
        debugPrint('Productos obtenidos: ${products.length}');
        
        setState(() {
          _products = products;
          _isAvailable = true;
          _isLoading = false;
        });
        
        if (_products.isEmpty) {
          debugPrint('⚠️ No se encontraron productos reales, usando productos de respaldo');
          setState(() {
            _products = [
              ProductDetails(
                id: 'monthly_subscription_1',
                title: 'Mensual',
                description: 'Suscripción mensual',
                price: '\$99.00 MXN',
                rawPrice: 99.0,
                currencyCode: 'MXN',
              ),
              ProductDetails(
                id: 'three_months_subscription_3',
                title: '3 meses',
                description: 'Suscripción 3 meses',
                price: '\$249.00 MXN',
                rawPrice: 249.0,
                currencyCode: 'MXN',
              ),
              ProductDetails(
                id: 'six_months_subscription_6',
                title: '6 meses',
                description: 'Suscripción 6 meses',
                price: '\$449.00 MXN',
                rawPrice: 449.0,
                currencyCode: 'MXN',
              ),
            ];
            _isAvailable = true;
            _isLoading = false;
          });
          
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showErrorPopup();
          });
        }
      } else {
        debugPrint('❌ Pagos no disponibles');
        setState(() {
          _isAvailable = false;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Error inicializando pagos: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorPopup() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.orange, size: 24),
              SizedBox(width: 8),
              Text('Aviso', style: TextStyle(fontSize: 18)),
            ],
          ),
          content: Text(
            'Los productos de suscripción no están disponibles en este momento. Verifica tu conexión o intenta más tarde.',
            style: TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Entendido', style: TextStyle(color: Theme.of(context).primaryColor)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _purchaseProduct(ProductDetails product) async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (!_products.any((p) => p.id == product.id)) {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: "Producto no disponible",
          text: "Este producto no está configurado correctamente en App Store Connect. Contacta soporte.",
          confirmBtnText: "Entendido",
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      if (!_isAvailable) {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: "Pagos no disponibles",
          text: "Los pagos en la aplicación no están disponibles en este momento. Intenta más tarde.",
          confirmBtnText: "Entendido",
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final purchaseParam = PurchaseParam(productDetails: product);
      await InAppPurchase.instance.buyNonConsumable(
        purchaseParam: purchaseParam,
      );
    } catch (e) {
      debugPrint('❌ Purchase initiation error: $e');
      setState(() {
        _isLoading = false;
      });
      
      String errorMessage = "Error al Iniciar la Compra";
      String errorDetails = "";
      
      if (e.toString().contains('storekit_invalid_payment_object')) {
        errorMessage = "Error en la Configuración del Producto";
        errorDetails = "Verifica que el producto esté configurado correctamente en App Store Connect y que hayas aceptado el 'Paid Apps Agreement'.";
      } else if (e.toString().contains('invalid_payment_object')) {
        errorMessage = "Error en la Configuración de Pagos";
        errorDetails = "Contacta soporte técnico para verificar la configuración.";
      } else if (e.toString().contains('product_not_found')) {
        errorMessage = "Producto No Encontrado";
        errorDetails = "Los productos pueden tardar hasta 1 hora en estar disponibles. Intenta más tarde.";
      } else if (e.toString().contains('network') || e.toString().contains('SocketException')) {
        errorMessage = "Error de Conexión";
        errorDetails = "Verifica tu conexión a internet e intenta nuevamente.";
      } else if (e.toString().contains('cancelled') || e.toString().contains('userCancelled')) {
        // Usuario canceló, no mostrar error
        return;
      } else if (e.toString().contains('not_available')) {
        errorMessage = "Pagos No Disponibles";
        errorDetails = "Los pagos en la aplicación no están disponibles en este momento. Intenta más tarde.";
      } else {
        errorMessage = "Error Técnico";
        errorDetails = "Ocurrió un error inesperado: ${e.toString()}";
      }
      
      await QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: errorMessage,
        text: errorDetails,
        confirmBtnText: "Entendido",
      );
    }
  }

  Widget _buildProductButton(String label, String productId) {
    final productList = _products.where((p) => p.id == productId).toList();
    final hasRealProduct = productList.isNotEmpty && productList.first.price != 'No disponible';
    final isAvailable = hasRealProduct && _isAvailable && !_isLoading;
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final bool isSmallPhone = MediaQuery.of(context).size.shortestSide < 400;
    
    if (productList.isNotEmpty) {
      debugPrint('Producto: ${productList.first.id} - Precio: ${productList.first.price}');
    }
    
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: isTablet ? 15.0 : (isSmallPhone ? 8.0 : 10.0),
        horizontal: isTablet ? 20.0 : (isSmallPhone ? 5.0 : 0.0),
      ),
      child: SizedBox(
        width: double.infinity,
        height: isTablet ? 80 : (isSmallPhone ? 50 : 60),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isAvailable ? primaryColor : Colors.grey[300],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(isTablet ? 20 : (isSmallPhone ? 12 : 14)),
            ),
            elevation: isAvailable ? 2 : 0,
          ),
          onPressed: isAvailable ? () => _purchaseProduct(productList.first) : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isAvailable ? Colors.white : Colors.grey[600],
                    fontSize: isTablet ? 26 : (isSmallPhone ? 16 : 22),
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: isSmallPhone ? 8 : 12),
              Text(
                isAvailable ? productList.first.price : 'No disponible',
                style: TextStyle(
                  color: isAvailable ? Colors.white : Colors.grey[600],
                  fontSize: isTablet ? 24 : (isSmallPhone ? 14 : 20),
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasLifetimeAccess = AuthConnections.hasCurrentUserLifetimeAccess();
    
    if (hasLifetimeAccess) {
      return _buildLifetimeAccessView();
    }
    
    return _buildSubscriptionModal();
  }

  Widget _buildLifetimeAccessView() {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final bool isSmallPhone = MediaQuery.of(context).size.shortestSide < 400;
    
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(isSmallPhone ? 15 : 20)),
      child: Container(
        padding: EdgeInsets.all(isSmallPhone ? 16 : 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isSmallPhone ? 15 : 20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade600,
              Colors.purple.shade800,
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(isSmallPhone ? 12 : 16),
              decoration: BoxDecoration(
                color: Colors.amber.shade400,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.workspace_premium,
                size: isSmallPhone ? 30 : 40,
                color: Colors.white,
              ),
            ),
            SizedBox(height: isSmallPhone ? 15 : 20),
            
            Text(
              "🌟 Acceso Premium Vitalicio",
              style: TextStyle(
                fontSize: isSmallPhone ? 18 : (isTablet ? 28 : 24),
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isSmallPhone ? 8 : 10),
            
            Text(
              "¡Felicidades! Tienes acceso completo y permanente a todo el contenido premium de DopAxis.",
              style: TextStyle(
                fontSize: isSmallPhone ? 14 : 16,
                color: Colors.white.withOpacity(0.9),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isSmallPhone ? 15 : 20),
            
            Container(
              padding: EdgeInsets.all(isSmallPhone ? 12 : 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(isSmallPhone ? 8 : 12),
              ),
              child: Column(
                children: [
                  _buildBenefitItem("✅ Simulador completo de 280 preguntas", isSmallPhone),
                  _buildBenefitItem("✅ Examen personalizado", isSmallPhone),
                  _buildBenefitItem("✅ Retroalimentación detallada", isSmallPhone),
                  _buildBenefitItem("✅ Estadísticas de progreso", isSmallPhone),
                  _buildBenefitItem("✅ Flashcards por especialidad", isSmallPhone),
                  _buildBenefitItem("✅ Escalas y criterios diagnósticos", isSmallPhone),
                  _buildBenefitItem("✅ Examen visual personalizado", isSmallPhone),
                  _buildBenefitItem("✅ Contenido premium exclusivo", isSmallPhone),
                ],
              ),
            ),
            SizedBox(height: isSmallPhone ? 15 : 20),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: isSmallPhone ? 12 : 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(isSmallPhone ? 8 : 10),
                  ),
                ),
                child: Text(
                  "¡Perfecto!",
                  style: TextStyle(
                    color: Colors.purple.shade800,
                    fontWeight: FontWeight.bold,
                    fontSize: isSmallPhone ? 14 : 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitItem(String text, bool isSmallPhone) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isSmallPhone ? 3 : 4),
      child: Row(
        children: [
          Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: isSmallPhone ? 12 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionModal() {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final bool isSmallPhone = MediaQuery.of(context).size.shortestSide < 400;
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isSmallPhone ? 15 : 20),
      ),
      child: Container(
        width: isTablet 
            ? MediaQuery.of(context).size.width * 0.6  // Más pequeño en iPad
            : MediaQuery.of(context).size.width * 0.95,
        height: isTablet 
            ? MediaQuery.of(context).size.height * 0.7  // Más pequeño en iPad
            : MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isSmallPhone ? 15 : 20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: _isLoading
            ? _buildLoadingView()
            : _buildPaymentsView(),
      ),
    );
  }

  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
          ),
          SizedBox(height: 20),
          Text(
            "Cargando productos...",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildPaymentsView() {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final bool isSmallPhone = MediaQuery.of(context).size.shortestSide < 400;
    
    if (_products.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 48),
              SizedBox(height: 20),
              Text(
                "No se encontraron productos de suscripción disponibles.",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                "Por favor, intenta más tarde o contacta soporte si el problema persiste.",
                style: TextStyle(fontSize: 15, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  "Cerrar",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(isSmallPhone ? 15 : 20),
          decoration: BoxDecoration(
            color: primaryColor, // Azul elegante de DopAxis
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(isSmallPhone ? 15 : 20),
              topRight: Radius.circular(isSmallPhone ? 15 : 20),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "DopAxis Premium",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isSmallPhone ? 18 : (isTablet ? 28 : 24),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Desbloquea todo el contenido",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: isSmallPhone ? 12 : (isTablet ? 20 : 16),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Get.back(),
                icon: Icon(Icons.close, color: Colors.white, size: isSmallPhone ? 20 : 24),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isSmallPhone ? 15 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Elige tu plan de suscripción:",
                  style: TextStyle(
                    fontSize: isSmallPhone ? 16 : (isTablet ? 24 : 20),
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: isSmallPhone ? 12 : (isTablet ? 20 : 15)),
                _buildProductButton("Mensual", "monthly_subscription_1"),
                _buildProductButton("3 meses", "three_months_subscription_3"),
                _buildProductButton("6 meses", "six_months_subscription_6"),
                SizedBox(height: isSmallPhone ? 20 : 30),
                Text(
                  "Todo incluido en tu membresía:",
                  style: TextStyle(
                    fontSize: isSmallPhone ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: isSmallPhone ? 10 : 15),
                _buildFeaturesList(),
                SizedBox(height: isSmallPhone ? 15 : 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _restorePurchases(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[600],
                          padding: EdgeInsets.symmetric(vertical: isSmallPhone ? 12 : 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(isSmallPhone ? 8 : 10),
                          ),
                        ),
                        child: Text(
                          "Restaurar Compras",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: isSmallPhone ? 12 : 14,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: isSmallPhone ? 8 : 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor, // Azul elegante de DopAxis
                          padding: EdgeInsets.symmetric(vertical: isSmallPhone ? 12 : 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(isSmallPhone ? 8 : 10),
                          ),
                        ),
                        child: Text(
                          "Cerrar",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: isSmallPhone ? 12 : 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: Column(
                    children: [
                      Text(
                        "Al suscribirte aceptas nuestros",
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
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
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Text(" y ", style: TextStyle(fontSize: 12)),
                          GestureDetector(
                            onTap: () => launchUrl(Uri.parse('https://github.com/Fonles-CIA-LTDA/privacys/blob/main/privacy_doc_doc')),
                            child: Text(
                              "Política de Privacidad",
                              style: TextStyle(
                                color: primaryColor,
                                decoration: TextDecoration.underline,
                                fontSize: 12,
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
        ),
      ],
    );
  }

  Widget _buildFeaturesList() {
    final features = [
      'Simulador completo de 280 preguntas',
      'Examen personalizado para número de preguntas y especialidad',
      'Retroalimentación escrita / flashcard de cada pregunta',
      'Examen visual personalizado (Ultrasonido, Radiografía, etc.)',
      'Estadísticas de cada examen realizado, progreso',
      'Flashcards de cada especialidad',
      'Escalas / Clasificación / Criterios diagnósticos',
      'Forma práctica de aprender sobre Vacunas',
      'Enlace a Guías de Práctica Clínica',
    ];

    return Column(
      children: features.map((feature) => _buildFeatureItem(feature)).toList(),
    );
  }

  Widget _buildFeatureItem(String feature) {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final bool isSmallPhone = MediaQuery.of(context).size.shortestSide < 400;
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isSmallPhone ? 3 : (isTablet ? 6 : 4)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle,
            color: Colors.green,
            size: isSmallPhone ? 16 : (isTablet ? 24 : 20),
          ),
          SizedBox(width: isSmallPhone ? 8 : (isTablet ? 15 : 10)),
          Expanded(
            child: Text(
              feature,
              style: TextStyle(
                fontSize: isSmallPhone ? 12 : (isTablet ? 16 : 14),
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getPlanTypeFromProductId(String productId) {
    switch (productId) {
      case 'monthly_subscription_1':
        return '0';
      case 'three_months_subscription_3':
        return '1';
      case 'six_months_subscription_6':
        return '2';
      default:
        return '0';
    }
  }

  String _getEndDateFromProductId(String productId) {
    final now = DateTime.now();
    int daysToAdd;
    
    switch (productId) {
      case 'monthly_subscription_1':
        daysToAdd = 30;
        break;
      case 'three_months_subscription_3':
        daysToAdd = 90;
        break;
      case 'six_months_subscription_6':
        daysToAdd = 180;
        break;
      default:
        daysToAdd = 30;
    }
    
    final endDate = now.add(Duration(days: daysToAdd));
    return (endDate.millisecondsSinceEpoch ~/ 1000).toString();
  }

  Future<void> _restorePurchases() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final nativePayments = NativePaymentsService();
      final success = await nativePayments.restorePurchases();

      if (success) {
        // Verificar si se restauró alguna suscripción
        await _checkMembershipStatus();
        _showSuccessDialog("Compras restauradas exitosamente");
      } else {
        _showErrorDialog("No se encontraron compras para restaurar");
      }
    } catch (e) {
      _showErrorDialog("Error al restaurar compras: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _checkMembershipStatus() async {
    try {
      final userId = localStorage!.getInt("id");
      if (userId != null) {
        await AuthConnections().getMembership(userId);
      }
    } catch (e) {
      debugPrint('Error checking membership status: $e');
    }
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Éxito"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Error"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _refreshMembershipAndShowSuccess() async {
    try {
      setState(() {
        _isLoading = true;
      });
      
      final userId = localStorage?.getInt("id");
      if (userId != null) {
        await AuthConnections().getMembership(userId);
      }
      
      setState(() {
        _isLoading = false;
      });
      
      Navigator.of(context).pop();
      
      QuickAlert.show(
        context: context,
        type: QuickAlertType.success,
        title: "¡Suscripción Activada!",
        text: "Tu suscripción premium está ahora activa. Ya puedes acceder a todo el contenido premium de DopAxis.",
        confirmBtnText: "¡Perfecto!",
        onConfirmBtnTap: () {
          Navigator.of(context).pop();
        },
      );
    } catch (e) {
      debugPrint('Error refreshing membership: $e');
      setState(() {
        _isLoading = false;
      });
      
      Navigator.of(context).pop();
      QuickAlert.show(
        context: context,
        type: QuickAlertType.success,
        title: "¡Suscripción Activada!",
        text: "Tu pago fue procesado exitosamente. Si no ves el contenido premium inmediatamente, cierra y vuelve a abrir la aplicación.",
        confirmBtnText: "Entendido",
        onConfirmBtnTap: () {
          Navigator.of(context).pop();
        },
      );
    }
  }

  void _showPurchaseError(PurchaseDetails? purchase) {
    setState(() {
      _isLoading = false;
    });
    
    String errorMessage = "Error en la Compra";
    String errorDetails = "Hubo un problema al procesar tu compra.";
    
    if (purchase?.error != null) {
      final error = purchase!.error!;
      debugPrint('Purchase error details: ${error.code}, ${error.message}, ${error.details}');
      
      switch (error.code) {
        case 'purchase_error':
          errorMessage = "Error al Procesar el Pago";
          errorDetails = "Hubo un problema con el procesamiento del pago. Por favor, intenta nuevamente.";
          break;
        case 'storekit_product_not_available':
          errorMessage = "Producto No Disponible";
          errorDetails = "El producto no está disponible en este momento. Intenta más tarde.";
          break;
        case 'storekit_invalid_payment_object':
          errorMessage = "Error de Configuración";
          errorDetails = "Hay un problema con la configuración del producto. Contacta soporte.";
          break;
        default:
          errorDetails = "Error: ${error.message ?? error.code}";
      }
    }
    
    QuickAlert.show(
      context: context,
      type: QuickAlertType.error,
      title: errorMessage,
      text: "$errorDetails\n\nSi el problema persiste, contacta soporte con el código de error: ${purchase?.error?.code ?? 'UNKNOWN'}",
      confirmBtnText: "Entendido",
    );
  }
}
