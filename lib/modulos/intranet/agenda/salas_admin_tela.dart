import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/modelos.dart';

/// Cadastro de salas (Admin/RH) — V5.
class SalasAdminTela extends StatefulWidget {
  const SalasAdminTela({super.key});

  @override
  State<SalasAdminTela> createState() => _SalasAdminTelaState();
}

class _SalasAdminTelaState extends State<SalasAdminTela> {
  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    if (s.perfil != Perfil.admin && s.perfil != Perfil.rh) {
      return LfPagina(filhos: [
        LfVazio(
          titulo: 'Só Admin e RH entram aqui',
          icone: Icons.lock_outline,
          acao: LfBotao.contorno(rotulo: 'Voltar à Agenda', aoTocar: () => context.go('/agenda')),
        ),
      ]);
    }

    final salas = s.salas();

    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: 'Salas',
        descricao: 'Cadastre as salas e as regras de reserva',
        acoes: [
          LfBotao.contorno(rotulo: 'Voltar', aoTocar: () => context.go('/agenda')),
          LfBotao(rotulo: 'Nova sala', icone: Icons.add, aoTocar: () => _modal(context)),
        ],
      ),
      const SizedBox(height: LfMedidas.e14),
      Row(children: [
        const Icon(Icons.shield_outlined, size: 14, color: LfCores.avisoTexto),
        const SizedBox(width: 6),
        Text('Só para a gestão · Administração', style: LfTexto.legenda.copyWith(color: LfCores.avisoTexto)),
      ]),
      const SizedBox(height: LfMedidas.e14),
      LayoutBuilder(builder: (context, c) {
        final col = (c.maxWidth / 420).floor().clamp(1, 4);
        final largura = (c.maxWidth - 16 * (col - 1)) / col;
        return Wrap(spacing: 16, runSpacing: 16, children: [
          for (var i = 0; i < salas.length; i++)
            SizedBox(
              width: largura,
              child: LfCartao(
                titulo: salas[i].nome,
                descricao: '${salas[i].capacidade} lugares · ${salas[i].recursos}',
                icone: Icons.meeting_room_outlined,
                destaque: salas[i].ativa ? LfCores.ok : LfCores.bordaForte,
                acao: Switch(
                  value: salas[i].ativa,
                  onChanged: (v) {
                    s.alternarSalaAtiva(i, v);
                    setState(() {});
                  },
                ),
                filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  LfLinhaDado(icone: Icons.lock_open_outlined, rotulo: 'Quem pode reservar', valor: salas[i].quemPodeReservar),
                  const LfRegra(),
                  LfLinhaDado(icone: Icons.timer_outlined, rotulo: 'Limite por reserva', valor: '${salas[i].limiteHoras} horas'),
                  const SizedBox(height: 8),
                  Row(children: [
                    LfStatus(
                      rotulo: salas[i].ativa ? 'Reservável' : 'Desativada',
                      tom: salas[i].ativa ? LfTom.ok : LfTom.neutro,
                    ),
                    const Spacer(),
                    LfBotao.contorno(rotulo: 'Editar regras', pequeno: true, aoTocar: () => _modal(context, indice: i, editar: salas[i])),
                  ]),
                ]),
              ),
            ),
        ]);
      }),
    ]);
  }

  void _modal(BuildContext context, {int? indice, Sala? editar}) {
    final nome = TextEditingController(text: editar?.nome ?? '');
    final cap = TextEditingController(text: editar == null ? '' : '${editar.capacidade}');
    final recursos = TextEditingController(text: editar?.recursos ?? '');
    var quem = editar?.quemPodeReservar ?? 'Todos';
    var limite = editar?.limiteHoras ?? 2;

    lfAbrirModal<void>(
      context,
      titulo: editar == null ? 'Nova sala' : 'Regras de ${editar.nome}',
      rotuloAcao: 'Salvar sala',
      formulario: true,
      validar: () => nome.text.trim().isNotEmpty && int.tryParse(cap.text.trim()) != null,
      corpo: StatefulBuilder(builder: (context, setModal) {
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LfCampo(rotulo: 'Nome da sala', obrigatorio: true, controlador: nome),
          const SizedBox(height: 12),
          Row(children: [
            SizedBox(width: 140, child: LfCampo(rotulo: 'Lugares', obrigatorio: true, controlador: cap)),
            const SizedBox(width: 12),
            Expanded(child: LfCampo(rotulo: 'Recursos', controlador: recursos)),
          ]),
          const SizedBox(height: 12),
          LfSelecao<String>(
            rotulo: 'Quem pode reservar',
            valor: quem,
            opcoes: const ['Todos', 'RH e gestores', 'Só RH'],
            rotuloDe: (x) => x,
            aoMudar: (v) => setModal(() => quem = v),
          ),
          const SizedBox(height: 12),
          LfSelecao<int>(
            rotulo: 'Limite por reserva',
            valor: limite,
            largura: 200,
            opcoes: const [1, 2, 4, 8],
            rotuloDe: (h) => '$h horas',
            aoMudar: (v) => setModal(() => limite = v),
          ),
        ]);
      }),
      aoConfirmar: () {
        final sala = Sala(
          nome: nome.text.trim(),
          capacidade: int.parse(cap.text.trim()),
          recursos: recursos.text.trim(),
          quemPodeReservar: quem,
          limiteHoras: limite,
          ativa: editar?.ativa ?? true,
        );
        context.sessao.salvarSala(sala, indice: indice);
        setState(() {});
        lfAviso(context, 'Sala salva');
      },
    );
  }
}
