import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';

/// Mapa ilustrativo: ruas desenhadas e o círculo do raio de tolerância.
class MapaRaio extends StatelessWidget {
  const MapaRaio({super.key, required this.raio});

  final int raio;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        child: SizedBox(
          height: 170,
          child: Stack(children: [
            Positioned.fill(child: CustomPaint(painter: _PintorMapa(raio))),
            Positioned(left: 8, bottom: 6, child: Text('Mapa ilustrativo', style: LfTexto.legenda)),
          ]),
        ),
      );
}

class _PintorMapa extends CustomPainter {
  _PintorMapa(this.raio);
  final int raio;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = LfCores.primaria50);
    final rua = Paint()
      ..color = LfCores.superficie
      ..strokeWidth = 9
      ..style = PaintingStyle.stroke;
    final fina = Paint()
      ..color = LfCores.primaria100
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, size.height * 0.3), Offset(size.width, size.height * 0.55), rua);
    canvas.drawLine(Offset(size.width * 0.35, 0), Offset(size.width * 0.5, size.height), rua);
    canvas.drawLine(Offset(0, size.height * 0.8), Offset(size.width, size.height * 0.75), fina);
    canvas.drawLine(Offset(size.width * 0.8, 0), Offset(size.width * 0.7, size.height), fina);
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final r = 26 + raio / 150 * 38;
    canvas.drawCircle(c, r, Paint()..color = LfCores.primaria.withValues(alpha: 0.16));
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = LfCores.primaria
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    canvas.drawCircle(c, 5, Paint()..color = LfCores.primaria);
  }

  @override
  bool shouldRepaint(covariant _PintorMapa old) => old.raio != raio;
}
