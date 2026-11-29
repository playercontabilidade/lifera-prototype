import 'package:flutter/material.dart';

import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../dados/modelos.dart';

/// Usuários e perfis (spec §8.9). A troca vale só na sessão de demonstração.
class AdminUsuariosTela extends StatefulWidget {
  const AdminUsuariosTela({super.key});

  @override
  State<AdminUsuariosTela> createState() => _AdminUsuariosTelaState();
}

class _AdminUsuariosTelaState extends State<AdminUsuariosTela> {
  String _busca = '';
  Perfil? _perfil;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final t = _busca.trim().toLowerCase();
    final lista = [
      for (final p in s.pessoas)
        if ((t.isEmpty || '${p.nome} ${p.departamento} ${p.email}'.toLowerCase().contains(t)) && (_perfil == null || p.perfil == _perfil)) p,
    ]..sort((a, b) => a.nome.compareTo(b.nome));
    int conta(Perfil p) => s.pessoas.where((x) => x.perfil == p).length;

    return LfPagina(filhos: [
      LfCabecalhoTela(titulo: 'Usuários e perfis', descricao: '${s.pessoas.length} pessoas · o perfil define o que cada uma vê no Lifera'),
      const SizedBox(height: LfMedidas.e14),
      LfAbas<Perfil?>(
        abas: [
          LfAba(null, 'Todos', contagem: s.pessoas.length),
          for (final p in Perfil.values) LfAba(p, p.rotulo, contagem: conta(p)),
        ],
        selecionada: _perfil,
        aoTrocar: (v) => setState(() => _perfil = v),
        direita: LfBusca(dica: 'Nome, departamento ou e-mail', largura: 300, compacta: true, aoMudar: (v) => setState(() => _busca = v)),
      ),
      const SizedBox(height: LfMedidas.e14),
      if (lista.isEmpty)
        const LfCartao(filho: LfVazio(icone: Icons.person_search_outlined, titulo: 'Ninguém encontrado'))
      else
        LfCartao(
          semPadding: true,
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < lista.length; i++) ...[
              if (i > 0) const LfRegra(),
              _Linha(p: lista[i]),
            ],
          ]),
        ),
    ]);
  }
}

class _Linha extends StatelessWidget {
  const _Linha({required this.p});
  final Pessoa p;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final souEu = p.id == s.eu.id;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(children: [
        LfAvatar(id: p.id, nome: p.nome),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.nome, style: LfTexto.forte),
            Text(p.departamento, style: LfTexto.rotulo, overflow: TextOverflow.ellipsis),
          ]),
        ),
        const SizedBox(width: 8),
        // O seletor já mostra o perfil atual; a etiqueta repetia a mesma informação.
        Tooltip(
          message: souEu ? 'Você não pode tirar o seu próprio acesso de Administrador' : '',
          child: LfSelecao<Perfil>(
            valor: p.perfil,
            opcoes: Perfil.values,
            rotuloDe: (x) => x.rotulo,
            compacto: true,
            largura: 150,
            habilitado: !souEu,
            aoMudar: (novo) {
              if (novo == p.perfil) return;
              lfAbrirModal<void>(
                context,
                titulo: 'Trocar perfil',
                corpo: Text('${p.nome} passa a ser ${novo.rotulo}.', style: LfTexto.corpo),
                rotuloAcao: 'Trocar',
                aoConfirmar: () => s.alterarPerfil(p.id, novo),
              );
            },
          ),
        ),
      ]),
    );
  }
}
