import 'package:flutter/material.dart';
import 'package:dopaxis_app/ui/helpers/colors.dart';

class DopAxisLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color? color;
  final String? variant; // 'color', 'blanco', 'negro', 'horizontal'

  const DopAxisLogo({
    Key? key,
    this.size = 120,
    this.showText = true,
    this.color,
    this.variant = 'color',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final logoColor = color ?? primaryColor;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo como imagen
        Container(
          width: size,
          height: size,
          child: Image.asset(
            _getLogoAsset(),
            fit: BoxFit.contain,
          ),
        ),
        if (showText) ...[
          SizedBox(height: size * 0.15),
          // Texto DopAxis
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: size * 0.25,
                fontFamily: 'Arial',
                fontWeight: FontWeight.bold,
                color: logoColor,
              ),
              children: [
                TextSpan(
                  text: 'Dop',
                  style: TextStyle(fontWeight: FontWeight.w400),
                ),
                TextSpan(
                  text: 'Axis',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _getLogoAsset() {
    // Usar siempre el logo principal de DopAxis
    return 'assets/logos/dopaxis/logo_512.png';
  }
}

class DopAxisLogoSymbolPainter extends CustomPainter {
  final Color color;

  DopAxisLogoSymbolPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.width * 0.02
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final whitePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = size.width * 0.005
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;

    // Nodo central
    canvas.drawCircle(center, size.width * 0.04, fillPaint);
    canvas.drawCircle(center, size.width * 0.04, whitePaint);

    // Brazos principales
    final armLength = radius * 0.7;
    
    // Brazo superior
    canvas.drawLine(
      center,
      Offset(center.dx, center.dy - armLength),
      paint,
    );
    canvas.drawCircle(
      Offset(center.dx, center.dy - armLength),
      size.width * 0.03,
      fillPaint,
    );
    canvas.drawCircle(
      Offset(center.dx, center.dy - armLength),
      size.width * 0.03,
      whitePaint,
    );

    // Brazo inferior
    canvas.drawLine(
      center,
      Offset(center.dx, center.dy + armLength),
      paint,
    );
    canvas.drawCircle(
      Offset(center.dx, center.dy + armLength),
      size.width * 0.03,
      fillPaint,
    );
    canvas.drawCircle(
      Offset(center.dx, center.dy + armLength),
      size.width * 0.03,
      whitePaint,
    );

    // Brazo izquierdo
    canvas.drawLine(
      center,
      Offset(center.dx - armLength, center.dy),
      paint,
    );
    canvas.drawCircle(
      Offset(center.dx - armLength, center.dy),
      size.width * 0.03,
      fillPaint,
    );
    canvas.drawCircle(
      Offset(center.dx - armLength, center.dy),
      size.width * 0.03,
      whitePaint,
    );

    // Brazo derecho
    canvas.drawLine(
      center,
      Offset(center.dx + armLength, center.dy),
      paint,
    );
    canvas.drawCircle(
      Offset(center.dx + armLength, center.dy),
      size.width * 0.03,
      fillPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + armLength, center.dy),
      size.width * 0.03,
      whitePaint,
    );

    // Conexiones secundarias
    final secondaryPaint = Paint()
      ..color = color
      ..strokeWidth = size.width * 0.01
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final secondaryRadius = size.width * 0.015;

    // Diagonal superior izquierda
    canvas.drawLine(
      Offset(center.dx - radius * 0.2, center.dy - radius * 0.2),
      Offset(center.dx - radius * 0.5, center.dy - radius * 0.5),
      secondaryPaint,
    );
    canvas.drawCircle(
      Offset(center.dx - radius * 0.5, center.dy - radius * 0.5),
      secondaryRadius,
      fillPaint,
    );
    canvas.drawCircle(
      Offset(center.dx - radius * 0.5, center.dy - radius * 0.5),
      secondaryRadius,
      whitePaint,
    );

    // Diagonal superior derecha
    canvas.drawLine(
      Offset(center.dx + radius * 0.2, center.dy - radius * 0.2),
      Offset(center.dx + radius * 0.5, center.dy - radius * 0.5),
      secondaryPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + radius * 0.5, center.dy - radius * 0.5),
      secondaryRadius,
      fillPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + radius * 0.5, center.dy - radius * 0.5),
      secondaryRadius,
      whitePaint,
    );

    // Diagonal inferior izquierda
    canvas.drawLine(
      Offset(center.dx - radius * 0.2, center.dy + radius * 0.2),
      Offset(center.dx - radius * 0.5, center.dy + radius * 0.5),
      secondaryPaint,
    );
    canvas.drawCircle(
      Offset(center.dx - radius * 0.5, center.dy + radius * 0.5),
      secondaryRadius,
      fillPaint,
    );
    canvas.drawCircle(
      Offset(center.dx - radius * 0.5, center.dy + radius * 0.5),
      secondaryRadius,
      whitePaint,
    );

    // Diagonal inferior derecha
    canvas.drawLine(
      Offset(center.dx + radius * 0.2, center.dy + radius * 0.2),
      Offset(center.dx + radius * 0.5, center.dy + radius * 0.5),
      secondaryPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + radius * 0.5, center.dy + radius * 0.5),
      secondaryRadius,
      fillPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + radius * 0.5, center.dy + radius * 0.5),
      secondaryRadius,
      whitePaint,
    );

    // Conexiones horizontales
    final thinPaint = Paint()
      ..color = color
      ..strokeWidth = size.width * 0.005
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(center.dx - radius * 0.5, center.dy - radius * 0.5),
      Offset(center.dx - radius * 0.5, center.dy + radius * 0.5),
      thinPaint,
    );
    canvas.drawLine(
      Offset(center.dx + radius * 0.5, center.dy - radius * 0.5),
      Offset(center.dx + radius * 0.5, center.dy + radius * 0.5),
      thinPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
} 