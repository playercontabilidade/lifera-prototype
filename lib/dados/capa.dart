import 'package:flutter/material.dart';

import '../core/design_system/lf.dart';
import 'modelos.dart';

/// Capa chapada por categoria (sem degradê). Texto branco ≥ 4,5:1 em todas.
LfCapa lfCapaDe(CategoriaComunicado c) => switch (c) {
      CategoriaComunicado.ponto => (LfCores.primaria, Icons.schedule_outlined),
      CategoriaComunicado.rh => (LfCores.secundariaTexto, Icons.diversity_3_outlined),
      CategoriaComunicado.evento => (LfCores.moldura2, Icons.celebration_outlined),
      CategoriaComunicado.aviso => (LfCores.avisoTexto, Icons.campaign_outlined),
      CategoriaComunicado.noticia => (LfCores.primariaForte, Icons.newspaper_outlined),
    };
