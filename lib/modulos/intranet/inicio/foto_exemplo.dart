import 'package:flutter/material.dart';

import '../../../dados/modelos.dart';

/// Foto de exemplo desenhada (degradê + ícone + selo).
class FotoExemploImagem extends StatelessWidget {
  const FotoExemploImagem({super.key, required this.foto, this.grande = false});
  final FotoExemplo foto;
  final bool grande;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [foto.corDe, foto.corAte],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(fit: StackFit.expand, children: [
          Positioned(
            right: -30,
            bottom: -40,
            child: Icon(foto.icone, size: grande ? 380 : 220, color: Colors.white.withValues(alpha: 0.12)),
          ),
          Center(child: Icon(foto.icone, size: grande ? 96 : 56, color: Colors.white.withValues(alpha: 0.9))),
          Positioned(
            left: 10,
            top: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('foto de exemplo', style: TextStyle(fontSize: 10, color: Colors.white)),
            ),
          ),
        ]),
      );
}
