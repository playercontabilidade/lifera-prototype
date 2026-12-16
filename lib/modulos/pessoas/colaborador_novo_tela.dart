import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/modelos.dart';
import '../../dados/ponto/cadastros_ponto.dart';
import '../../dados/ponto/enums_ponto.dart';
import 'interruptor_linha.dart';
import 'trilha_colaboradores.dart';

const _selecione = 'Selecione';

class ColaboradorNovoTela extends StatefulWidget {
  const ColaboradorNovoTela({super.key});

  /// Próxima matrícula do sistema: prefixo da empresa + maior número + 1.
  static String sugestaoSistema(List<Pessoa> ps) {
    var maior = 0;
    var prefixo = '';
    for (final p in ps) {
      final m = RegExp(r'^([A-Za-z]*)(\d+)$').firstMatch(p.matricula);
      if (m == null) continue;
      prefixo = m[1]!;
      final n = int.parse(m[2]!);
      if (n > maior) maior = n;
    }
    return '$prefixo${(maior + 1).toString().padLeft(5, '0')}';
  }

  /// Próximo número de matrícula externa; sem nenhuma, 1001.
  static String sugestaoExterna(List<Pessoa> ps) {
    var maior = 1000;
    for (final p in ps) {
      final n = int.tryParse(p.matriculaExterna ?? '');
      if (n != null && n > maior) maior = n;
    }
    return '${maior + 1}';
  }

  @override
  State<ColaboradorNovoTela> createState() => _ColaboradorNovoTelaState();
}

class _ColaboradorNovoTelaState extends State<ColaboradorNovoTela> {
  int _passo = 0;
  final _cpf = TextEditingController();
  final _nome = TextEditingController();
  final _nasc = TextEditingController();
  final _tel = TextEditingController();
  final _salario = TextEditingController();
  final _email = TextEditingController();
  final _login = TextEditingController();
  final _admissao = TextEditingController();
  final _inicio = TextEditingController();
  final _matExt = TextEditingController();
  final _matSis = TextEditingController();
  final _compl = TextEditingController();
  bool _matIniciada = false;
  String _cargo = _selecione;
  String _local = _selecione;
  String _escala = _selecione;
  String _modalidade = _selecione;
  Regime _regime = Regime.clt;
  bool _controle = true;
  bool _alerta = true;
  final Set<CanalPonto> _canais = {};
  final Map<String, String> _extras = {};
  final Map<String, TextEditingController> _extraCtrls = {};
  final Map<String, String> _erros = {};

  static const _titulos = ['Dados pessoais', 'Vínculo e ponto', 'Contrato e canais', 'Campos adicionais'];

  @override
  void dispose() {
    for (final c in [_cpf, _nome, _nasc, _tel, _salario, _email, _login, _admissao, _inicio, _matExt, _matSis, _compl]) {
      c.dispose();
    }
    for (final c in _extraCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, String> _faltas(int passo) {
    final f = <String, String>{};
    bool vazio(TextEditingController c) => c.text.trim().isEmpty;
    if (passo == 0) {
      if (vazio(_cpf)) f['cpf'] = 'CPF é obrigatório';
      if (vazio(_nome)) f['nome'] = 'Nome é obrigatório';
      if (vazio(_nasc)) f['nasc'] = 'Data de nascimento é obrigatória';
    } else if (passo == 1) {
      if (_cargo == _selecione) f['cargo'] = 'Cargo é obrigatório';
      if (vazio(_salario)) f['salario'] = 'Salário é obrigatório';
      if (_controle && _local == _selecione) f['local'] = 'Local de trabalho é obrigatório';
      if (_controle && _escala == _selecione) f['escala'] = 'Escala é obrigatória';
      if (vazio(_email)) f['email'] = 'Email é obrigatório';
      if (vazio(_login)) f['login'] = 'Login é obrigatório';
    } else if (passo == 2) {
      if (vazio(_admissao)) f['admissao'] = 'Data de admissão é obrigatória';
      if (vazio(_inicio)) f['inicio'] = 'Data de início é obrigatória';
    }
    return f;
  }

  int get _totalFaltas => [for (var i = 0; i < 3; i++) _faltas(i).length].fold(0, (a, b) => a + b);

  void _proximo(BuildContext context) {
    final f = _faltas(_passo);
    if (f.isNotEmpty) {
      setState(() => _erros
        ..clear()
        ..addAll(f));
      return;
    }
    if (_passo == 3) {
      final s = context.sessao;
      final nova = s.gerarChecklist(
        nome: _nome.text.trim(),
        cargo: _cargo,
        entrada: LfCampoData.ler(_inicio.text) ?? DateTime.now(),
        gestorId: s.perfil == Perfil.gestor ? s.eu.id : null,
      );
      lfAviso(
        context,
        'Protótipo: o colaborador não foi criado. Checklist de integração gerado com ${Fmt.plural(s.tarefasIntegracao(nova.id).length, 'tarefa', 'tarefas')}',
      );
      context.go('/pessoas/colaboradores');
      return;
    }
    setState(() {
      _erros.clear();
      _passo++;
    });
  }

  Widget _erro(String? texto) => texto == null
      ? const SizedBox.shrink()
      : Padding(padding: const EdgeInsets.only(top: 4), child: Text(texto, style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)));

  Widget _campo(String rotulo, TextEditingController c, String chave, {String? dica, bool obrigatorio = true, double? largura}) {
    final w = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      LfCampo(rotulo: rotulo, controlador: c, dica: dica, obrigatorio: obrigatorio, aoMudar: (_) => setState(() => _erros.remove(chave))),
      _erro(_erros[chave]),
    ]);
    return largura == null ? w : SizedBox(width: largura, child: w);
  }

  Widget _data(String rotulo, TextEditingController c, String chave, {double largura = 200}) => SizedBox(
        width: largura,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LfCampoData(rotulo: rotulo, controlador: c, obrigatorio: true, aoMudar: (_) => setState(() => _erros.remove(chave))),
          _erro(_erros[chave]),
        ]),
      );

  Widget _selecao(String rotulo, String valor, List<String> opcoes, ValueChanged<String> aoMudar, {String? chave, bool obrigatorio = true}) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LfSelecao<String>(
          largura: double.infinity,
          rotulo: obrigatorio ? '$rotulo *' : rotulo,
          valor: valor,
          opcoes: [_selecione, ...opcoes],
          rotuloDe: (x) => x,
          aoMudar: (v) => setState(() {
            aoMudar(v);
            if (chave != null) _erros.remove(chave);
          }),
        ),
        if (chave != null) _erro(_erros[chave]),
      ]);

  TextEditingController _ctrlExtra(CampoPersonalizado c) =>
      _extraCtrls.putIfAbsent(c.id, () => TextEditingController(text: c.valorPadrao ?? ''));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_matIniciada) {
      _matIniciada = true;
      _matSis.text = ColaboradorNovoTela.sugestaoSistema(context.sessao.pessoas);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final cargos = [for (final c in s.cargos) '${c.nome} (${s.departamentos.firstWhere((d) => d.id == c.departamentoId).nome})'];
    final locais = [for (final l in s.locais) l.apelido];
    final escalas = [for (final e in s.escalas) if (e.ativa) e.nome];
    final campos = [for (final c in s.camposPersonalizados) if (c.ativo) c];
    final sugExt = ColaboradorNovoTela.sugestaoExterna(s.pessoas);

    Widget passo1() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _campo('CPF', _cpf, 'cpf', dica: '000.000.000-00', largura: 200),
            const SizedBox(width: 12),
            Expanded(child: _campo('Nome completo', _nome, 'nome')),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _data('Data de nascimento', _nasc, 'nasc'),
            const SizedBox(width: 12),
            _campo('Telefone', _tel, 'tel', dica: '(00) 00000-0000', obrigatorio: false, largura: 220),
          ]),
        ]);

    Widget passo2() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _selecao('Cargo', _cargo, cargos, (v) => _cargo = v, chave: 'cargo')),
            const SizedBox(width: 12),
            _campo('Salário', _salario, 'salario', dica: 'R\$ 0,00', largura: 200),
          ]),
          const SizedBox(height: 16),
          const LfRegra(),
          const SizedBox(height: 12),
          InterruptorLinha(
            rotulo: 'Realiza controle de ponto?',
            ajuda: _controle ? 'Exige escala e local de trabalho' : 'Escala e local de trabalho ficam opcionais',
            valor: _controle,
            aoMudar: (v) => setState(() {
              _controle = v;
              _erros.remove('local');
              _erros.remove('escala');
            }),
          ),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _selecao('Local de trabalho', _local, locais, (v) => _local = v, chave: 'local', obrigatorio: _controle)),
            const SizedBox(width: 12),
            Expanded(
              child: _selecao(_controle ? 'Escala' : 'Escala (opcional)', _escala, escalas, (v) => _escala = v, chave: 'escala', obrigatorio: _controle),
            ),
          ]),
          const SizedBox(height: 14),
          Text('Emitir alerta quando o ponto for registrado fora do raio? *', style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600, color: LfCores.texto)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: [
            LfFiltroChip(rotulo: 'Sim, emitir alerta', ativo: _alerta, aoTocar: () => setState(() => _alerta = true)),
            LfFiltroChip(rotulo: 'Não, colaborador externo', ativo: !_alerta, aoTocar: () => setState(() => _alerta = false)),
          ]),
          const SizedBox(height: 4),
          Text(
            'Escolha "Não" para vendedores, trabalhadores externos ou quem pode registrar o ponto fora do local de trabalho.',
            style: LfTexto.rotulo,
          ),
          const SizedBox(height: 16),
          const LfRegra(),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _campo('E-mail', _email, 'email')),
            const SizedBox(width: 12),
            Expanded(child: _campo('Login', _login, 'login')),
          ]),
        ]);

    Widget passo3() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _data('Data de admissão', _admissao, 'admissao'),
            const SizedBox(width: 12),
            _data('Data de início', _inicio, 'inicio'),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                LfCampo(rotulo: 'Matrícula no sistema', controlador: _matSis),
                const SizedBox(height: 4),
                Text('Próximo número livre; pode trocar.', style: LfTexto.rotulo),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                LfCampo(rotulo: 'Matrícula externa', controlador: _matExt, dica: 'Número da folha ou de outro sistema'),
                const SizedBox(height: 6),
                LfBotao.fantasma(
                  rotulo: 'Sugerir $sugExt',
                  icone: Icons.auto_fix_high,
                  pequeno: true,
                  aoTocar: () => setState(() => _matExt.text = sugExt),
                ),
              ]),
            ),
            const SizedBox(width: 12),
            const Expanded(child: SizedBox.shrink()),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: _selecao(
                'Modalidade de trabalho',
                _modalidade,
                [for (final m in Modalidade.values) m.rotulo],
                (v) => _modalidade = v,
                obrigatorio: false,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LfSelecao<Regime>(
                largura: double.infinity,
                rotulo: 'Regime trabalhista',
                valor: _regime,
                opcoes: Regime.values,
                rotuloDe: (r) => r.rotulo,
                aoMudar: (v) => setState(() => _regime = v),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          LfCampo(rotulo: 'Dados complementares', controlador: _compl, dica: 'Até 50 caracteres'),
          const SizedBox(height: 16),
          const LfRegra(),
          const SizedBox(height: 14),
          Text('Canais permitidos para registro de ponto', style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600, color: LfCores.texto)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in CanalPonto.values)
              LfFiltroChip(
                rotulo: c.rotulo,
                ativo: _canais.contains(c),
                aoTocar: () => setState(() => _canais.contains(c) ? _canais.remove(c) : _canais.add(c)),
              ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Icon(_canais.isEmpty ? Icons.block : Icons.check_circle_outline, size: 16, color: _canais.isEmpty ? LfCores.erroTexto : LfCores.okTexto),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                _canais.isEmpty
                    ? 'Selecione ao menos um canal. Sem seleção, o registro de ponto fica bloqueado.'
                    : 'O colaborador pode bater o ponto por ${Fmt.plural(_canais.length, 'canal', 'canais')}.',
                style: LfTexto.rotulo.copyWith(color: _canais.isEmpty ? LfCores.erroTexto : LfCores.okTexto),
              ),
            ),
          ]),
        ]);

    Widget passo4() => campos.isEmpty
        ? const LfVazio(
            icone: Icons.dynamic_form_outlined,
            titulo: 'Nenhum campo adicional ativo',
            texto: 'O RH cria campos em Pessoas › Campos personalizados.',
          )
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final (i, c) in campos.indexed) ...[
              if (i > 0) const SizedBox(height: 14),
              switch (c.tipo) {
                TipoCampo.texto => LfCampo(rotulo: c.nome, obrigatorio: c.obrigatorio, controlador: _ctrlExtra(c)),
                TipoCampo.data => LfCampoData(rotulo: c.nome, controlador: _ctrlExtra(c), obrigatorio: c.obrigatorio),
                TipoCampo.simNao => LfSelecao<String>(
                    largura: double.infinity,
                    rotulo: c.nome,
                    valor: _extras[c.id] ?? 'Não informado',
                    opcoes: const ['Não informado', 'Sim', 'Não'],
                    rotuloDe: (x) => x,
                    aoMudar: (v) => setState(() => _extras[c.id] = v),
                  ),
                TipoCampo.selecao => LfSelecao<String>(
                    largura: double.infinity,
                    rotulo: c.obrigatorio ? '${c.nome} *' : c.nome,
                    valor: _extras[c.id] ?? c.opcoes.first,
                    opcoes: c.opcoes,
                    rotuloDe: (x) => x,
                    aoMudar: (v) => setState(() => _extras[c.id] = v),
                  ),
              },
            ],
          ]);

    final corpo = [passo1, passo2, passo3, passo4][_passo]();

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Resumo do cadastro',
        descricao: 'Muda enquanto você preenche',
        icone: Icons.visibility_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            LfAvatar(nome: _nome.text.trim().isEmpty ? '?' : _nome.text.trim(), tamanho: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  _nome.text.trim().isEmpty ? 'Sem nome' : _nome.text.trim(),
                  style: LfTexto.forte.copyWith(fontSize: 15),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  _cargo == _selecione ? 'Cargo não escolhido' : _cargo,
                  style: LfTexto.rotulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          const LfRegra(),
          const SizedBox(height: 8),
          LfLinhaDado(icone: Icons.badge_outlined, rotulo: 'CPF', valor: _cpf.text.isEmpty ? '—' : _cpf.text),
          LfLinhaDado(icone: Icons.pin_outlined, rotulo: 'Matrícula', valor: _matSis.text.isEmpty ? '—' : _matSis.text),
          LfLinhaDado(icone: Icons.mail_outline, rotulo: 'E-mail', valor: _email.text.isEmpty ? '—' : _email.text),
          LfLinhaDado(icone: Icons.view_week_outlined, rotulo: 'Escala', valor: _escala == _selecione ? '—' : _escala),
          LfLinhaDado(icone: Icons.place_outlined, rotulo: 'Local de trabalho', valor: _local == _selecione ? '—' : _local),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            LfSelo(
              icone: Icons.fingerprint,
              texto: _controle ? 'Controle de ponto: exige escala e local' : 'Sem controle de ponto',
              cor: _controle ? LfCores.primaria : LfCores.texto2,
              fundo: _controle ? LfCores.primaria50 : LfCores.superficie2,
            ),
            if (_controle && _canais.isEmpty)
              const LfSelo(
                icone: Icons.block,
                texto: 'Sem canal: ponto bloqueado',
                cor: LfCores.erroTexto,
                fundo: LfCores.humorRuimFundo,
              ),
          ]),
          const SizedBox(height: 12),
          LfSelo(
            icone: _totalFaltas == 0 ? Icons.check : Icons.edit_note,
            texto: _totalFaltas == 0
                ? 'Todos os obrigatórios preenchidos'
                : Fmt.plural(_totalFaltas, 'campo obrigatório falta', 'campos obrigatórios faltam'),
            cor: _totalFaltas == 0 ? LfCores.okTexto : LfCores.avisoTexto,
            fundo: _totalFaltas == 0 ? LfCores.secundaria50 : LfCores.nota,
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: lfCaixa,
        child: Row(children: [
          Expanded(
            child: LfBotao.contorno(
              rotulo: _passo == 0 ? 'Cancelar' : 'Voltar',
              expandir: true,
              aoTocar: () => _passo == 0 ? context.go('/pessoas/colaboradores') : setState(() => _passo--),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LfBotao(
              rotulo: _passo == 3 ? 'Finalizar' : 'Próximo',
              icone: _passo == 3 ? Icons.check : Icons.arrow_forward,
              iconeDireita: _passo != 3,
              expandir: true,
              aoTocar: () => _proximo(context),
            ),
          ),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      const TrilhaColaboradores('Novo colaborador'),
      const SizedBox(height: 10),
      const LfCabecalhoTela(titulo: 'Novo colaborador', descricao: 'Quatro passos: dados pessoais, vínculo, contrato e campos extras'),
      const SizedBox(height: LfMedidas.e14),
      _Passos(atual: _passo, titulos: _titulos, aoTocar: (i) => setState(() => _passo = i)),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(
        principal: LfBlocoNumerado(numero: _passo + 1, titulo: _titulos[_passo], filho: corpo),
        lateral: lateral,
        larguraLateral: 400,
      ),
    ]);
  }
}

class _Passos extends StatelessWidget {
  const _Passos({required this.atual, required this.titulos, required this.aoTocar});

  final int atual;
  final List<String> titulos;
  final ValueChanged<int> aoTocar;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: lfCaixa,
        child: Row(children: [
          for (final (i, t) in titulos.indexed) ...[
            if (i > 0)
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  color: i <= atual ? LfCores.primaria : LfCores.regra,
                ),
              ),
            InkWell(
              onTap: i <= atual ? () => aoTocar(i) : null,
              borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= atual ? LfCores.primaria : LfCores.superficie,
                    border: Border.all(color: i <= atual ? LfCores.primaria : LfCores.borda),
                  ),
                  child: i < atual
                      ? const Icon(Icons.check, size: 15, color: Colors.white)
                      : Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: i == atual ? Colors.white : LfCores.texto2,
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                Text(
                  t,
                  style: LfTexto.forte.copyWith(
                    fontSize: 13,
                    color: i <= atual ? LfCores.texto : LfCores.texto2,
                    fontWeight: i == atual ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ]),
            ),
          ],
        ]),
      );
}
