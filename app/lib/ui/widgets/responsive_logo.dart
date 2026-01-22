import 'package:flutter/material.dart';

class ResponsiveLogo extends StatelessWidget {
  final String imagePath;
  final double? maxWidth;
  final double? maxHeight;
  final double? minWidth;
  final double? minHeight;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final EdgeInsets? padding;

  const ResponsiveLogo({
    Key? key,
    required this.imagePath,
    this.maxWidth,
    this.maxHeight,
    this.minWidth,
    this.minHeight,
    this.fit = BoxFit.contain,
    this.borderRadius,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calcular el tamaño responsivo del logo
        final availableWidth = constraints.maxWidth;
        final availableHeight = constraints.maxHeight;
        final isTablet = availableWidth > 600;
        
        // Determinar el tamaño base según el dispositivo
        double baseSize;
        if (isTablet) {
          // En tablet, usar el 60% del ancho disponible
          baseSize = availableWidth * 0.6;
        } else {
          // En teléfono, usar el 80% del ancho disponible
          baseSize = availableWidth * 0.8;
        }
        
        // Aplicar límites mínimos y máximos
        if (minWidth != null && baseSize < minWidth!) {
          baseSize = minWidth!;
        }
        if (maxWidth != null && baseSize > maxWidth!) {
          baseSize = maxWidth!;
        }
        
        // Asegurar que no exceda el alto disponible
        if (maxHeight != null && baseSize > maxHeight!) {
          baseSize = maxHeight!;
        }
        if (baseSize > availableHeight * 0.7) {
          baseSize = availableHeight * 0.7;
        }
        
        // Aplicar límite mínimo de altura
        if (minHeight != null && baseSize < minHeight!) {
          baseSize = minHeight!;
        }
        
        Widget logoWidget = Container(
          width: baseSize,
          height: baseSize,
          child: Image(
            image: AssetImage(imagePath),
            fit: fit,
          ),
        );
        
        // Aplicar border radius si se especifica
        if (borderRadius != null) {
          logoWidget = ClipRRect(
            borderRadius: borderRadius!,
            child: logoWidget,
          );
        }
        
        // Aplicar padding si se especifica
        if (padding != null) {
          logoWidget = Padding(
            padding: padding!,
            child: logoWidget,
          );
        }
        
        return Center(child: logoWidget);
      },
    );
  }
}

// Widget específico para el logo de DopAxis en la página de bienvenida
class WelcomeLogo extends StatelessWidget {
  const WelcomeLogo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ResponsiveLogo(
      imagePath: "assets/logos/dopaxis/logo_512.png",
      maxWidth: 300,
      maxHeight: 300,
      minWidth: 150,
      minHeight: 150,
      fit: BoxFit.cover,
      borderRadius: BorderRadius.circular(25.0),
    );
  }
}

// Widget específico para el logo de DopAxis en el drawer
class DrawerLogo extends StatelessWidget {
  const DrawerLogo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ResponsiveLogo(
      imagePath: "assets/logos/dopaxis/logo_512.png",
      maxWidth: 200,
      maxHeight: 120,
      minWidth: 120,
      minHeight: 70,
      fit: BoxFit.contain,
      padding: EdgeInsets.symmetric(vertical: 10),
    );
  }
} 