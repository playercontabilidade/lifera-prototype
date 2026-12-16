import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/ponto/cadastros_ponto.dart';
import '../../dados/ponto/enums_ponto.dart';
import 'colaboradores_tela.dart';
import 'interruptor_linha.dart';
import 'trilha_colaboradores.dart';

class ColaboradorPerfilTela extends StatefulWidget {
  const ColaboradorPerfilTela({super.key, required this.id});

  final String id;

  @override
  State<ColaboradorPerfilTela> createState() => _ColaboradorPerfilTelaState();
}

class _ColaboradorPerfilTelaState extends State<ColaboradorPerfilTela> {
  String _aba = 'perfil';
  bool _edita = false;
  String _histFiltro = 'cadastro';
  String _histBusca = '';

  Widget _grade(List<Widget> itens) => LayoutBuilder(builder: (context, c) {
        final colunas = c.maxWidth >= 620 ? 2 : 1;
        final largura = (c.maxWidth - 24 * (colunas - 1)) / colunas;
        return Wrap(spacing: 24, runSpacing: 2, children: [for (final i in itens) SizedBox(width: largura, child: i)]);
      });

  Widget _dado(IconData icone, String rotulo, String valor, {bool editavel = true, List<String>? opcoes, bool data = false}) {
    if (!_edita || !editavel) {
      return LfLinhaDado(icone: icone, rotulo: rotulo, valor: valor.isEmpty ? '—' : valor);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: data
          ? LfCampoData(rotulo: rotulo, controlador: TextEditingController(text: valor))
          : opcoes != null
              ? LfSelecao<String>(
                  largura: double.infinity,
                  rotulo: rotulo,
                  valor: opcoes.contains(valor) ? valor : opcoes.first,
                  opcoes: opcoes,
                  rotuloDe: (x) => x,
                  aoMudar: (_) {},
                )
              : LfCampo(rotulo: rotulo, controlador: TextEditingController(text: valor)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final p = s.pessoa(widget.id);
    if (p == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/pessoas/colaboradores');
      });
      return const SizedBox.shrink();
    }

    final escala = s.escalas.where((e) => e.id == p.escalaId).firstOrNull;
    final local = s.locais.where((e) => e.id == p.localId).firstOrNull;
    final alteracoes = s.alteracoesDe(p.id)..sort((a, b) => b.quando.compareTo(a.quando));
    final campos = [for (final c in s.camposPersonalizados) if (c.ativo) c];
    final aniversario = p.nascimento.month == DateTime.now().month;
    final desligamento = p.dataDesligamento == null
        ? null
        : s.motivosDesligamento.where((m) => m.id == p.motivoDesligamentoId).firstOrNull;

    final pessoais = LfCartao(
      titulo: 'Informações pessoais',
      icone: Icons.person_outline,
      filho: _grade([
        _dado(Icons.person_outline, 'Nome completo', p.nome),
        _dado(Icons.cake_outlined, 'Data de nascimento', Fmt.data(p.nascimento), data: true),
        _dado(Icons.toggle_on_outlined, 'Situação', p.cadastro.rotulo, editavel: false),
        _dado(Icons.mail_outline, 'E-mail', p.email),
        _dado(Icons.phone_outlined, 'Telefone', p.telefone ?? ''),
        _dado(Icons.alternate_email, 'Login', p.login ?? ''),
        _dado(
          Icons.my_location_outlined,
          'Alerta fora do raio',
          p.alertaForaDoRaio ? 'Emitir alerta' : 'Colaborador externo',
          opcoes: const ['Emitir alerta', 'Colaborador externo'],
        ),
        _dado(Icons.notes_outlined, 'Dados complementares', p.dadosComplementares ?? ''),
        for (final c in campos) _dado(Icons.dynamic_form_outlined, c.nome, p.campos[c.id] ?? c.valorPadrao ?? ''),
      ]),
    );

    final contratuais = LfCartao(
      titulo: 'Informações contratuais',
      icone: Icons.work_outline,
      filho: _grade([
        _dado(Icons.tag, 'Matrícula externa', p.matriculaExterna ?? ''),
        _dado(Icons.gavel_outlined, 'Regime trabalhista', p.regime.rotulo, opcoes: [for (final r in Regime.values) r.rotulo]),
        _dado(Icons.pin_outlined, 'Matrícula no sistema', p.matricula, editavel: false),
        _dado(Icons.apartment_outlined, 'Empresa', s.empresa.nome, editavel: false),
        _dado(
          Icons.home_work_outlined,
          'Modalidade de trabalho',
          p.modalidade?.rotulo ?? '',
          opcoes: [for (final m in Modalidade.values) m.rotulo],
        ),
        _dado(Icons.event_available_outlined, 'Data de admissão', Fmt.data(p.ingresso), data: true),
        _dado(Icons.play_circle_outline, 'Data de início', p.dataInicio == null ? '' : Fmt.data(p.dataInicio!), data: true),
        _dado(Icons.account_tree_outlined, 'Departamento', p.departamento),
        _dado(Icons.badge_outlined, 'Cargo', p.cargo),
        _dado(Icons.place_outlined, 'Local de trabalho', local?.apelido ?? ''),
        _dado(Icons.view_week_outlined, 'Escala', escala?.nome ?? ''),
        if (p.dataDesligamento != null)
          _dado(
            Icons.logout_outlined,
            'Data de desligamento',
            '${Fmt.data(p.dataDesligamento!)} · ${desligamento?.descricao ?? ''}',
            editavel: false,
          ),
      ]),
    );

    final ponto = LfCartao(
      titulo: 'Registro de ponto',
      icone: Icons.fingerprint,
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InterruptorLinha(
          rotulo: 'Realiza controle de ponto?',
          ajuda: 'Participa de jornada, registro e rotinas de ponto',
          valor: p.controlePonto,
          aoMudar: (_) {},
        ),
        const SizedBox(height: 14),
        Text('Canais permitidos', style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600, color: LfCores.texto)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in CanalPonto.values)
            _edita
                ? LfFiltroChip(rotulo: c.rotulo, ativo: p.canais.contains(c), aoTocar: () {})
                : LfSelo(
                    icone: p.canais.contains(c) ? Icons.check : Icons.close,
                    texto: c.rotulo,
                    cor: p.canais.contains(c) ? LfCores.okTexto : LfCores.textoFraco,
                    fundo: p.canais.contains(c) ? LfCores.secundaria50 : LfCores.superficie2,
                  ),
        ]),
        const SizedBox(height: 14),
        const LfRegra(),
        const SizedBox(height: 10),
        const LfLinhaDado(
          icone: Icons.face_retouching_natural,
          rotulo: 'Biometria facial (quiosque)',
          valor: 'Sem biometria facial cadastrada',
        ),
      ]),
    );

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Ações do RH',
        descricao: 'Mudanças rápidas no cadastro',
        icone: Icons.bolt_outlined,
        filho: Wrap(spacing: 8, runSpacing: 8, children: [
          LfBotao.contorno(
            rotulo: 'Resetar senha',
            icone: Icons.lock_reset,
            pequeno: true,
            aoTocar: () => lfAviso(context, 'Protótipo: a senha não foi alterada'),
          ),
          LfBotao.contorno(
            rotulo: 'Alterar departamento',
            icone: Icons.account_tree_outlined,
            pequeno: true,
            aoTocar: () => lfAviso(context, 'Protótipo: nada foi alterado'),
          ),
          LfBotao.contorno(
            rotulo: 'Alterar cargo',
            icone: Icons.badge_outlined,
            pequeno: true,
            aoTocar: () => lfAviso(context, 'Protótipo: nada foi alterado'),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Só para a gestão',
        descricao: 'O colaborador não vê estes dados',
        icone: Icons.shield_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _dado(Icons.badge_outlined, 'CPF', p.cpf ?? ''),
          _dado(
            Icons.payments_outlined,
            'Salário',
            p.salario == null ? '' : 'R\$ ${p.salario!.toStringAsFixed(2).replaceAll('.', ',')}',
          ),
        ]),
      ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Escala',
        descricao: escala?.nome ?? 'Sem escala',
        icone: Icons.view_week_outlined,
        filho: escala == null
            ? Text('Sem escala: o ponto não tem horário previsto.', style: LfTexto.corpo2)
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                LfLinhaDado(icone: Icons.schedule, rotulo: 'Carga prevista', valor: '${Fmt.horasMin(escala.previstoSemana)} por semana'),
                LfLinhaDado(icone: Icons.timer_outlined, rotulo: 'Tolerância', valor: '${escala.toleranciaMin} minutos'),
                const SizedBox(height: 6),
                Row(children: [
                  for (var d = 1; d <= 7; d++)
                    Container(
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(right: 3),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: escala.previstoDia(d) > 0 ? LfCores.primaria : LfCores.regra,
                        borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
                      ),
                      child: Text(
                        'STQQSSD'[d - 1],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: escala.previstoDia(d) > 0 ? Colors.white : LfCores.texto2,
                        ),
                      ),
                    ),
                ]),
              ]),
      ),
    ]);

    Widget perfil() => LfLayoutLateral(
          principal: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            pessoais,
            const SizedBox(height: 16),
            contratuais,
            const SizedBox(height: 16),
            ponto,
          ]),
          lateral: lateral,
          larguraLateral: 380,
        );

    Widget historico() {
      final lista = _histFiltro == 'cadastro'
          ? [
              for (final a in alteracoes)
                if (_histBusca.trim().isEmpty ||
                    Fmt.casa(_histBusca, [
                      Fmt.data(a.quando),
                      a.tipo,
                      s.pessoa(a.quemId)?.email ?? a.quemId,
                      a.descricao,
                    ]))
                  a
            ]
          : <AlteracaoCadastro>[];
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              LfFiltroChip(
                rotulo: 'Cadastro do colaborador',
                ativo: _histFiltro == 'cadastro',
                contagem: alteracoes.length,
                aoTocar: () => setState(() => _histFiltro = 'cadastro'),
              ),
              LfFiltroChip(
                rotulo: 'Configurações de acesso',
                ativo: _histFiltro == 'acesso',
                contagem: 0,
                aoTocar: () => setState(() => _histFiltro = 'acesso'),
              ),
            ]),
          ),
          SizedBox(
            width: 360,
            child: LfBusca(dica: 'Buscar por usuário, tipo ou data', compacta: true, aoMudar: (v) => setState(() => _histBusca = v)),
          ),
        ]),
        const SizedBox(height: 14),
        if (lista.isEmpty)
          LfCartao(
            filho: LfVazio(
              icone: Icons.history,
              titulo: _histBusca.isEmpty ? 'Nenhuma modificação registrada' : 'Nenhuma modificação encontrada',
              texto: _histBusca.isEmpty
                  ? 'Quando alguém mudar o cadastro, aparece aqui com data, autor e campos alterados.'
                  : 'Nada combina com "$_histBusca".',
            ),
          )
        else
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: lfCaixa,
            child: Column(children: [
              Container(
                color: LfCores.superficie2,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(children: [
                  for (final (t, f) in const [('DATA', 2), ('TIPO DE ALTERAÇÃO', 2), ('QUEM ALTEROU', 3), ('O QUE FOI MODIFICADO', 4)])
                    Expanded(flex: f, child: Text(t, style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.6))),
                ]),
              ),
              for (final a in lista) ...[
                const LfRegra(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    Expanded(flex: 2, child: Text(Fmt.data(a.quando), style: LfTexto.corpo)),
                    Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: LfSelo(texto: a.tipo))),
                    Expanded(
                      flex: 3,
                      child: Text(
                        s.pessoa(a.quemId)?.email ?? a.quemId,
                        style: LfTexto.corpo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(flex: 4, child: Text(a.descricao, style: LfTexto.corpo2)),
                  ]),
                ),
              ],
            ]),
          ),
      ]);
    }

    Widget vazio(IconData i, String t, String d) => LfCartao(filho: LfVazio(icone: i, titulo: t, texto: d));

    final corpo = switch (_aba) {
      'perfil' => perfil(),
      'historico' => vazio(
          Icons.access_time,
          'Nenhum registro de ponto encontrado',
          'As marcações deste colaborador aparecem aqui, vindas do Espelho de ponto.',
        ),
      'ferias' => vazio(
          Icons.beach_access_outlined,
          'Nenhum período concessivo encontrado',
          'Os períodos de férias vêm do módulo Férias.',
        ),
      'solic' => vazio(
          Icons.description_outlined,
          'Nenhuma solicitação encontrada',
          'Ajustes, atestados e férias pedidos por este colaborador.',
        ),
      _ => historico(),
    };

    return LfPagina(filhos: [
      TrilhaColaboradores(p.nome),
      const SizedBox(height: 10),
      LfHeroi(
        cor: LfCores.primaria,
        icone: Icons.person_outline,
        inicio: LfAvatar(nome: p.nome, id: p.id, tamanho: 64, anel: true),
        etiqueta: 'Pessoas · Perfil',
        titulo: p.nome,
        texto: '${p.cargo} · ${p.departamento} · matrícula ${p.matricula}',
        rodape: Wrap(spacing: 8, runSpacing: 6, children: [
          SeloSituacao(cadastro: p.cadastro),
          if (aniversario)
            const LfSelo(
              icone: Icons.cake_outlined,
              texto: 'Aniversariante do mês',
              cor: LfCores.avisoTexto,
              fundo: LfCores.nota,
            ),
        ]),
        acao: Row(mainAxisSize: MainAxisSize.min, children: [
          if (_edita) ...[
            LfBotao.claro(rotulo: 'Cancelar', aoTocar: () => setState(() => _edita = false)),
            const SizedBox(width: 8),
          ],
          LfBotao.claro(
            rotulo: _edita ? 'Salvar' : 'Editar',
            icone: _edita ? Icons.check : Icons.edit_outlined,
            aoTocar: () {
              if (_edita) lfAviso(context, 'Protótipo: nada foi salvo');
              setState(() => _edita = !_edita);
            },
          ),
        ]),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfAbas<String>(
        abas: [
          const LfAba('perfil', 'Perfil'),
          const LfAba('historico', 'Histórico'),
          const LfAba('ferias', 'Férias'),
          const LfAba('solic', 'Solicitações'),
          LfAba('mod', 'Hist. modificações', contagem: alteracoes.length),
        ],
        selecionada: _aba,
        aoTrocar: (v) => setState(() => _aba = v),
      ),
      const SizedBox(height: LfMedidas.e16),
      corpo,
    ]);
  }
}
