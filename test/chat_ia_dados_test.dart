import 'package:flutter_test/flutter_test.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/modulos/chat_ia/chat_ia_dados.dart';
import 'package:lifera/modulos/inicio/kpi_inicio.dart';

List<String> _ids(SessaoDemo s) => [for (final p in perguntasChat(s)) p.id];

RespostaChat _resposta(SessaoDemo s, String id) => perguntasChat(s).firstWhere((p) => p.id == id).resposta;

void main() {
  test('1. escopoChat devolve os três textos', () {
    expect(escopoChat(Perfil.colaborador), 'Só os seus dados');
    expect(escopoChat(Perfil.gestor), 'Seus dados e os do seu time');
    expect(escopoChat(Perfil.admin), 'Dados de toda a empresa');
    expect(escopoChat(Perfil.rh), 'Dados de toda a empresa');
  });

  test('2. Perguntas por perfil, na ordem', () {
    expect(_ids(SessaoDemo(perfil: Perfil.admin)), ['ind', 'pend', 'banco', 'escala', 'ferias', 'ajuste', 'conduta']);
    expect(_ids(SessaoDemo(perfil: Perfil.colaborador)), ['banco', 'escala', 'ferias', 'ajuste', 'conduta']);
  });

  test('3. ind usa os valores de kpisGestao, com o que piorou primeiro', () {
    final gestor = SessaoDemo(perfil: Perfil.gestor);
    final admin = SessaoDemo(perfil: Perfil.admin);

    final linhasGestor = _resposta(gestor, 'ind').linhas;
    expect(linhasGestor.first.rotulo, 'Atrasos no mês');
    expect(linhasGestor.first.valor, '5,0%');
    expect(linhasGestor.map((l) => l.valor), contains('2,8%'));
    expect(_resposta(admin, 'ind').linhas.map((l) => l.valor), contains('3,1%'));

    for (final s in [gestor, admin]) {
      final linhas = _resposta(s, 'ind').linhas;
      expect(
        {for (final l in linhas) l.rotulo: l.valor},
        {for (final k in kpisGestao(s)) k.rotulo: k.valor},
      );
      expect(linhas.length, kpisGestao(s).length);
    }
  });

  test('4. pend soma as pendências do Início', () {
    expect(
      _resposta(SessaoDemo(perfil: Perfil.gestor), 'pend').texto,
      'Há 10 pendências do seu time. 1 espera há mais de 7 dias.',
    );
    expect(
      _resposta(SessaoDemo(perfil: Perfil.admin), 'pend').texto,
      'Há 31 pendências da empresa. 10 esperam há mais de 7 dias.',
    );
  });

  test('5. responderChat para o colaborador', () {
    final s = SessaoDemo(perfil: Perfil.colaborador);
    expect(
      responderChat(s, 'resumo do time').texto,
      'Indicadores e pendências da equipe são só para a gestão. Posso responder sobre os seus dados.',
    );
    expect(responderChat(s, 'qual o prazo de ajuste do ponto?').assunto, AssuntoChat.empresa);
    expect(responderChat(s, 'previsão do tempo').fonte, isNull);
  });

  test('6. Rede Vida, Admin: nenhuma pergunta de empresa', () {
    final s = SessaoDemo(empresa: Exemplos.redeVida, perfil: Perfil.admin);
    expect(perguntasChat(s).where((p) => p.assunto == AssuntoChat.empresa), isEmpty);
  });

  test('7. Admin arquiva c2 e ajuste some', () {
    final s = SessaoDemo(perfil: Perfil.admin);
    expect(_ids(s), contains('ajuste'));
    s.arquivarComunicado('c2');
    expect(_ids(s), isNot(contains('ajuste')));
  });
}
