import 'package:flutter/material.dart';
import 'package:dopaxis_app/main.dart';
import 'package:dopaxis_app/connections/native_payments.dart';
import 'package:dopaxis_app/ui/helpers/colors.dart';
import 'package:dopaxis_app/ui/widgets/pay_information.dart';
import 'package:quickalert/quickalert.dart';

class MembershipStatus extends StatefulWidget {
  final VoidCallback? onStatusChanged;
  
  const MembershipStatus({Key? key, this.onStatusChanged}) : super(key: key);

  @override
  State<MembershipStatus> createState() => _MembershipStatusState();
}

class _MembershipStatusState extends State<MembershipStatus> {
  final NativePaymentsService _paymentsService = NativePaymentsService();
  bool _isLoading = false;
  Map<String, dynamic>? _membershipData;
  
  // Definir primaryColor
  final Color primaryColor = Color(0xFF0F172A); // Azul elegante y oscuro de DopAxis

  @override
  void initState() {
    super.initState();
    _loadMembershipStatus();
  }

  Future<void> _loadMembershipStatus() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final membership = await _paymentsService.getUserMembership();
      setState(() {
        _membershipData = membership;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error cargando estado de membresía: $e');
    }
  }

  Future<void> _cancelMembership() async {
    final confirmed = await QuickAlert.show(
      context: context,
      type: QuickAlertType.warning,
      title: "Cancelar Membresía",
      text: "¿Estás seguro de que quieres cancelar tu membresía? No se te cobrará más, pero perderás acceso al contenido premium.",
      showCancelBtn: true,
      cancelBtnText: 'No, mantener',
      confirmBtnText: 'Sí, cancelar',
    );

    if (confirmed == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        final success = await _paymentsService.cancelSubscription();
        
        if (success) {
          await QuickAlert.show(
            context: context,
            type: QuickAlertType.success,
            title: "Membresía Cancelada",
            text: "Tu membresía ha sido cancelada exitosamente.",
            confirmBtnText: "Entendido",
          );
          await _loadMembershipStatus();
          widget.onStatusChanged?.call();
        } else {
          await QuickAlert.show(
            context: context,
            type: QuickAlertType.error,
            title: "Error",
            text: "No se pudo cancelar la membresía. Inténtalo de nuevo.",
            confirmBtnText: "Entendido",
          );
        }
      } catch (e) {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: "Error",
          text: "Ocurrió un error al cancelar la membresía: $e",
          confirmBtnText: "Entendido",
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _formatDate(String? timestamp) {
    if (timestamp == null) return 'No disponible';
    
    try {
      final date = DateTime.fromMillisecondsSinceEpoch(int.parse(timestamp) * 1000);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Fecha inválida';
    }
  }

  String _getPlanName(String? type) {
    switch (type) {
      case '0':
        return 'Mensual';
      case '1':
        return '3 Meses';
      case '2':
        return '6 Meses';
      default:
        return 'Desconocido';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'canceled':
        return Colors.red;
      case 'expired':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String? status) {
    switch (status) {
      case 'active':
        return 'Activa';
      case 'canceled':
        return 'Cancelada';
      case 'expired':
        return 'Expirada';
      default:
        return 'Desconocido';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingCard();
    }

    final isActive = _membershipData != null && 
                    _membershipData!['data'] != null && 
                    _membershipData!['data'].length > 0 &&
                    _membershipData!['data'][0]['attributes']['Status'] == 'active';

    if (isActive) {
      return _buildActiveMembershipCard();
    } else {
      return _buildInactiveMembershipCard();
    }
  }

  Widget _buildLoadingCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              ),
            ),
            SizedBox(width: 15),
            Text(
              "Cargando estado de membresía...",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveMembershipCard() {
    final membership = _membershipData!['data'][0]['attributes'];
    final endDate = membership['End_Date'];
    final planType = membership['type'];
    final status = membership['Status'];
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [primaryColor.withOpacity(0.1), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(isTablet ? 30 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.star,
                    color: primaryColor,
                    size: 30,
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Membresía Premium",
                          style: TextStyle(
                            fontSize: isTablet ? 24 : 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                        Text(
                          _getPlanName(planType),
                          style: TextStyle(
                            fontSize: isTablet ? 18 : 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(status),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getStatusText(status),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              _buildInfoRow("Válida hasta:", _formatDate(endDate)),
              _buildInfoRow("Plan:", _getPlanName(planType)),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _cancelMembership,
                      icon: Icon(Icons.cancel),
                      label: Text("Cancelar"),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => PayInformation(),
                        );
                      },
                      icon: Icon(Icons.upgrade),
                      label: Text("Cambiar Plan"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInactiveMembershipCard() {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey[50],
        ),
        child: Padding(
          padding: EdgeInsets.all(isTablet ? 30 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.lock,
                    color: Colors.grey[600],
                    size: 30,
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Sin Membresía Premium",
                          style: TextStyle(
                            fontSize: isTablet ? 24 : 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                        Text(
                          "Desbloquea todo el contenido",
                          style: TextStyle(
                            fontSize: isTablet ? 18 : 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Text(
                "Con una membresía premium tendrás acceso a:",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 10),
              _buildFeatureItem("Simulador completo de 280 preguntas"),
              _buildFeatureItem("Examen personalizado"),
              _buildFeatureItem("Retroalimentación detallada"),
              _buildFeatureItem("Estadísticas de progreso"),
              _buildFeatureItem("Flashcards por especialidad"),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => PayInformation(),
                    );
                  },
                  icon: Icon(Icons.star),
                  label: Text("Obtener Membresía Premium"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isTablet ? 6 : 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTablet ? 16 : 14,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 16 : 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String feature) {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isTablet ? 4 : 2),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: Colors.green,
            size: isTablet ? 20 : 16,
          ),
          SizedBox(width: isTablet ? 12 : 8),
          Expanded(
            child: Text(
              feature,
              style: TextStyle(
                fontSize: isTablet ? 16 : 14,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
} 