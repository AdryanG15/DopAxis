import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dopaxis_app/connections/auth.dart';
import 'package:dopaxis_app/ui/helpers/colors.dart';
import 'package:quickalert/quickalert.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({super.key});

  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  final AuthConnections _authConnections = AuthConnections();
  bool _isLoading = false;
  bool _confirmDeletion = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eliminar Cuenta'),
        backgroundColor: Colors.red[50],
        foregroundColor: Colors.red[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Advertencia importante
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: Colors.red[700], size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Advertencia Importante',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'La eliminación de tu cuenta es permanente e irreversible. Esta acción:',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.red[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildWarningItem('Eliminará todos tus datos personales'),
                  _buildWarningItem('Cancelará cualquier suscripción activa'),
                  _buildWarningItem('Perderás acceso a todo el contenido'),
                  _buildWarningItem('No podrás recuperar tu cuenta'),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Información sobre datos
            Text(
              'Datos que se eliminarán:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            _buildDataItem('Perfil de usuario y información personal'),
            _buildDataItem('Historial de exámenes y resultados'),
            _buildDataItem('Progreso de aprendizaje'),
            _buildDataItem('Preferencias y configuraciones'),
            _buildDataItem('Suscripciones y datos de pago'),
            
            const SizedBox(height: 24),
            
            // Checkbox de confirmación
            Row(
              children: [
                Checkbox(
                  value: _confirmDeletion,
                  onChanged: (value) {
                    setState(() {
                      _confirmDeletion = value ?? false;
                    });
                  },
                  activeColor: Colors.red[600],
                ),
                Expanded(
                  child: Text(
                    'Entiendo que esta acción es permanente y no se puede deshacer',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                ),
              ],
            ),
            
            const Spacer(),
            
            // Botones de acción
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _confirmDeletion && !_isLoading ? _deleteAccount : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Eliminar Mi Cuenta',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey[600],
                      side: BorderSide(color: Colors.grey[400]!),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', style: TextStyle(color: Colors.red[700], fontSize: 16)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Colors.red[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.delete_outline, color: Colors.grey[600], size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount() async {
    // Confirmación final
    final confirmed = await QuickAlert.show(
      context: context,
      type: QuickAlertType.warning,
      title: '¿Estás seguro?',
      text: 'Esta acción no se puede deshacer. ¿Realmente quieres eliminar tu cuenta?',
      confirmBtnText: 'Sí, eliminar',
      cancelBtnText: 'Cancelar',
      confirmBtnColor: Colors.red[600]!,
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt("id");
      if (userId == null) {
        throw Exception('No se pudo obtener el ID del usuario');
      }

      final result = await _authConnections.deleteAccount(userId: userId);
      
      if (result[0]) {
        await QuickAlert.show(
          context: context,
          type: QuickAlertType.success,
          title: 'Cuenta Eliminada',
          text: 'Tu cuenta ha sido eliminada exitosamente.',
          confirmBtnText: 'Entendido',
          onConfirmBtnTap: () {
            Get.offAllNamed('/welcome');
          },
        );
      } else {
        throw Exception(result[1]);
      }
    } catch (e) {
      await QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: 'Error',
        text: 'No se pudo eliminar la cuenta: ${e.toString()}',
        confirmBtnText: 'Entendido',
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
} 