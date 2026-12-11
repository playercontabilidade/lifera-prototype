import 'package:flutter/material.dart';

import 'app/lifera_app.dart';
import 'core/acesso/modulo.dart';
import 'core/sessao/sessao.dart';
import 'dados/exemplos.dart';

/// `?perfil=rh|gestor|colaborador|admin` e `?empresa=redevida` abrem a demonstração já no perfil
/// (usado nos prints das fases). Sem parâmetros, abre como antes.
void main() {
  final q = Uri.base.queryParameters;
  final perfil = Perfil.values.where((p) => p.name == q['perfil']).firstOrNull;
  final empresa = q['empresa'] == 'redevida' ? Exemplos.redeVida : null;
  runApp(LiferaApp(
    sessao: perfil == null && empresa == null ? null : SessaoDemo(empresa: empresa, perfil: perfil ?? Perfil.admin),
  ));
}
