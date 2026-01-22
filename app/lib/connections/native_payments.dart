import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:dopaxis_app/connections/auth.dart';
import 'package:dopaxis_app/main.dart';

class NativePaymentsService {
  static const String _monthlySubscriptionId = 'monthly_subscription_1';
  static const String _threeMonthsSubscriptionId = 'three_months_subscription_3';
  static const String _sixMonthsSubscriptionId = 'six_months_subscription_6';

  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  final AuthConnections _authConnections = AuthConnections();
  
  static const Set<String> _productIds = {
    _monthlySubscriptionId,
    _threeMonthsSubscriptionId,
    _sixMonthsSubscriptionId,
  };

  Future<bool> isAvailable() async {
    try {
      final bool available = await _inAppPurchase.isAvailable();
      debugPrint('In-App Purchase available: $available');
      return available;
    } catch (e) {
      debugPrint('Error checking In-App Purchase availability: $e');
      return false;
    }
  }

  Future<bool> restorePurchases() async {
    try {
      debugPrint('Restoring purchases...');
      await _inAppPurchase.restorePurchases();
      debugPrint('Restore completed successfully');
      return true;
    } catch (e) {
      debugPrint('Error restoring purchases: $e');
      return false;
    }
  }

  Future<List<ProductDetails>> getProducts() async {
    try {
      debugPrint('Querying product details for: $_productIds');
      final ProductDetailsResponse response = 
          await _inAppPurchase.queryProductDetails(_productIds);
      
      if (response.error != null) {
        debugPrint('Error querying products: ${response.error}');
        return [];
      }
      
      debugPrint('Found ${response.productDetails.length} products');
      return response.productDetails;
    } catch (e) {
      debugPrint('Exception querying products: $e');
      return [];
    }
  }

  Future<bool> purchaseProduct(ProductDetails product) async {
    try {
      debugPrint('Attempting to purchase: ${product.id}');
      
      if (product.price.isEmpty || !_productIds.contains(product.id)) {
        debugPrint('Invalid product: ${product.id}');
        return false;
      }
      
      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: product,
      );
      
      bool success = await _inAppPurchase.buyNonConsumable(
        purchaseParam: purchaseParam,
      );
      debugPrint('Purchase initiated: $success');
      return success;
    } catch (e) {
      debugPrint('Error initiating purchase: $e');
      return false;
    }
  }

  Future<bool> handlePurchaseComplete(PurchaseDetails purchaseDetails) async {
    try {
      debugPrint('🔄 Processing purchase: ${purchaseDetails.productID} - Status: ${purchaseDetails.status}');
      
      if (purchaseDetails.status == PurchaseStatus.purchased) {
        final userId = await _getUserId();
        if (userId == null) {
          debugPrint('❌ No user ID found - cannot process purchase');
          return false;
        }

        final planType = _getPlanType(purchaseDetails.productID);
        final now = DateTime.now();
        final startDate = now.millisecondsSinceEpoch ~/ 1000;
        final endDate = _calculateEndDate(planType, now);
        final transactionId = purchaseDetails.purchaseID ?? purchaseDetails.productID;
        if (transactionId.isEmpty) {
          debugPrint('❌ No valid transaction ID');
          return false;
        }

        debugPrint('📝 Creating membership for user: $userId, plan: $planType, endDate: $endDate');

        final result = await _authConnections.createMembershipFromNativePayment(
          userId: userId,
          planType: planType,
          transactionId: transactionId,
          platform: Platform.isIOS ? 'ios' : 'android',
          amount: 0.0,
          startDate: startDate,
          endDate: endDate,
        );

        if (result[0]) {
          debugPrint('✅ Membership created successfully in backend');
          
          debugPrint('💾 Updating local membership status immediately...');
          localStorage?.setString("membresia", "activa");
          localStorage?.setString("membership", "true");
          localStorage?.setString("membershipType", planType);
          localStorage?.setString("membershipEndDate", endDate.toString());
          localStorage?.setString("endDate", endDate.toString());
          localStorage?.setString("type", planType);
          
          debugPrint('✅ Local state updated immediately - membership: true, endDate: $endDate');
          
          final verified = await _verifyMembershipStatusWithRetry(userId, maxRetries: 3);
          
          if (verified) {
            debugPrint('✅ Membership verified in backend - completing purchase');
            await _inAppPurchase.completePurchase(purchaseDetails);
            return true;
          } else {
            debugPrint('⚠️ Membership created but verification failed - still completing purchase');
            await _inAppPurchase.completePurchase(purchaseDetails);
            return true;
          }
        } else {
          debugPrint('❌ Failed to create membership in backend: ${result[1]}');
          return false;
        }
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        debugPrint('❌ Purchase error: ${purchaseDetails.error}');
        return false;
      } else if (purchaseDetails.status == PurchaseStatus.canceled) {
        debugPrint('⚠️ Purchase canceled by user');
        return false;
      } else if (purchaseDetails.status == PurchaseStatus.pending) {
        debugPrint('⏳ Purchase pending');
        return false;
      }
      
      return false;
    } catch (e) {
      debugPrint('❌ Exception handling purchase: $e');
      return false;
    }
  }

  Future<bool> cancelSubscription() async {
    try {
      debugPrint('Attempting to cancel subscription');
      final userId = await _getUserId();
      if (userId == null) return false;

      final result = await _authConnections.cancelMembership(userId: userId);
      
      if (result[0]) {
        debugPrint('Subscription canceled successfully');
        await _updateLocalMembershipStatus();
      } else {
        debugPrint('Failed to cancel subscription');
      }
      
      return result[0];
    } catch (e) {
      debugPrint('Error canceling subscription: $e');
      return false;
    }
  }



  Future<Map<String, dynamic>?> getUserMembership() async {
    try {
      final userId = await _getUserId();
      if (userId == null) return null;

      final result = await _authConnections.getMembership(userId);
      return result;
    } catch (e) {
      debugPrint('Error getting user membership: $e');
      return null;
    }
  }

  Future<bool> hasActiveSubscription() async {
    try {
      final membership = await getUserMembership();
      if (membership == null) return false;
      
      // Verificar si hay una suscripción activa
      final data = membership['data'] as List?;
      if (data == null || data.isEmpty) return false;
      
      // Buscar suscripción activa
      for (var item in data) {
        final status = item['attributes']['Status']?.toString();
        final endDate = item['attributes']['EndDate']?.toString();
        
        if (status == 'active' && endDate != null) {
          // Manejar timestamp correctamente
          final ts = int.parse(endDate);
          final endDateTime = ts < 9999999999 
              ? DateTime.fromMillisecondsSinceEpoch(ts * 1000) 
              : DateTime.fromMillisecondsSinceEpoch(ts);
          
          if (endDateTime.isAfter(DateTime.now())) {
            return true;
          }
        }
      }
      
      return false;
    } catch (e) {
      debugPrint('Error checking active subscription: $e');
      return false;
    }
  }

  String _getPlanType(String productId) {
    switch (productId) {
      case _monthlySubscriptionId:
        return '0';
      case _threeMonthsSubscriptionId:
        return '1';
      case _sixMonthsSubscriptionId:
        return '2';
      default:
        return '0';
    }
  }

  double _getProductPrice(String productId) {
    switch (productId) {
      case _monthlySubscriptionId:
        return 99.00;
      case _threeMonthsSubscriptionId:
        return 249.00;
      case _sixMonthsSubscriptionId:
        return 499.00;
      default:
        return 99.00;
    }
  }

  int _calculateEndDate(String planType, DateTime startDate) {
    switch (planType) {
      case '0': // Mensual
        return startDate.add(const Duration(days: 30)).millisecondsSinceEpoch ~/ 1000;
      case '1': // 3 meses
        return startDate.add(const Duration(days: 90)).millisecondsSinceEpoch ~/ 1000;
      case '2': // 6 meses
        return startDate.add(const Duration(days: 180)).millisecondsSinceEpoch ~/ 1000;
      default:
        return startDate.add(const Duration(days: 30)).millisecondsSinceEpoch ~/ 1000;
    }
  }

  Future<int?> _getUserId() async {
    try {
      final userId = localStorage?.getInt("id");
      
      // Validar que el usuario esté autenticado
      if (userId == null) {
        debugPrint('No user ID found - user not authenticated');
        return null;
      }
      
      // Validar que el JWT esté presente
      final jwt = localStorage?.getString("jwt");
      if (jwt == null || jwt.isEmpty) {
        debugPrint('No JWT found - user not authenticated');
        return null;
      }
      
      return userId;
    } catch (e) {
      debugPrint('Error getting user ID: $e');
      return null;
    }
  }

  Future<bool> _verifyMembershipStatusWithRetry(int userId, {int maxRetries = 3}) async {
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        debugPrint('🔍 Verifying membership status (attempt $attempt/$maxRetries)...');
        
        final membershipData = await _authConnections.getMembership(userId);
        
        // getMembership actualiza localStorage internamente, solo necesitamos verificar
        final currentMembership = localStorage?.getString("membership");
        final currentMembresia = localStorage?.getString("membresia");
        
        if (currentMembership == "true" || currentMembresia == "activa") {
          debugPrint('✅ Membership verified successfully');
          return true;
        }
        
        if (attempt < maxRetries) {
          await Future.delayed(Duration(milliseconds: 500 * attempt));
        }
      } catch (e) {
        debugPrint('⚠️ Error verifying membership (attempt $attempt): $e');
        if (attempt < maxRetries) {
          await Future.delayed(Duration(milliseconds: 500 * attempt));
        }
      }
    }
    
    debugPrint('⚠️ Membership verification failed after $maxRetries attempts');
    return false;
  }

  Future<void> _updateLocalMembershipStatus() async {
    try {
      debugPrint('🔄 Updating local membership status...');
      final userId = await _getUserId();
      if (userId != null) {
        final membershipData = await _authConnections.getMembership(userId);
        final currentMembership = localStorage?.getString("membership");
        final currentMembresia = localStorage?.getString("membresia");
        final currentEndDate = localStorage?.getString("endDate");
        
        debugPrint('✅ Membership status updated - membership: $currentMembership, membresia: $currentMembresia, endDate: $currentEndDate');
      }
    } catch (e) {
      debugPrint('❌ Error updating local membership status: $e');
    }
  }

  Stream<List<PurchaseDetails>> get purchaseUpdates {
    return _inAppPurchase.purchaseStream;
  }

  String getProductName(String productId) {
    switch (productId) {
      case _monthlySubscriptionId:
        return 'Suscripción Mensual';
      case _threeMonthsSubscriptionId:
        return 'Suscripción 3 Meses';
      case _sixMonthsSubscriptionId:
        return 'Suscripción 6 Meses';
      default:
        return 'Plan';
    }
  }

  String getProductDescription(String productId) {
    switch (productId) {
      case _monthlySubscriptionId:
        return 'Acceso completo por 1 mes con renovación automática';
      case _threeMonthsSubscriptionId:
        return 'Acceso completo por 3 meses';
      case _sixMonthsSubscriptionId:
        return 'Acceso completo por 6 meses';
      default:
        return 'Plan de suscripción';
    }
  }

  List<String> getProductFeatures(String productId) {
    switch (productId) {
      case _monthlySubscriptionId:
        return [
          'Simulador completo de 280 preguntas',
          'Examen personalizado',
          'Retroalimentación detallada',
          'Estadísticas de progreso',
          'Flashcards por especialidad',
          'Escalas y criterios diagnósticos',
          'Guías de Práctica Clínica'
        ];
      case _threeMonthsSubscriptionId:
        return [
          'Simulador completo de 280 preguntas',
          'Examen personalizado',
          'Retroalimentación detallada',
          'Estadísticas de progreso',
          'Flashcards por especialidad',
          'Escalas y criterios diagnósticos',
          'Guías de Práctica Clínica',
          'Examen visual personalizado'
        ];
      case _sixMonthsSubscriptionId:
        return [
          'Simulador completo de 280 preguntas',
          'Examen personalizado',
          'Retroalimentación detallada',
          'Estadísticas de progreso',
          'Flashcards por especialidad',
          'Escalas y criterios diagnósticos',
          'Guías de Práctica Clínica',
          'Examen visual personalizado',
          'Contenido premium exclusivo'
        ];
      default:
        return [];
    }
  }
} 