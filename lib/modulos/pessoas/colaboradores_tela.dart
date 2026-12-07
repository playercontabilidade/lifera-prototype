import 'package:flutter/material.dart';

import 'pessoas_moldura.dart';

/// Placeholder da P3a — lista chega na P3b. Mantém a moldura para as abas (teste 2).
class ColaboradoresTela extends StatelessWidget {
  const ColaboradoresTela({super.key});

  @override
  Widget build(BuildContext context) {
    return PessoasMoldura(
      aba: 'colab',
      busca: 'Buscar colaborador',
      hero: const SizedBox.shrink(),
      principal: const SizedBox.shrink(),
      lateral: const SizedBox.shrink(),
    );
  }
}
