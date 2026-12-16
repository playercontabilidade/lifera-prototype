import 'enums_ponto.dart';

class Departamento {
  const Departamento({required this.id, required this.nome, this.descricao = '', this.coordenadorId, this.ativo = true});

  final String id;
  final String nome;
  final String descricao;
  final String? coordenadorId;
  final bool ativo;
}

class Cargo {
  const Cargo({required this.id, required this.nome, required this.departamentoId, this.descricao = ''});

  final String id;
  final String nome;
  final String departamentoId;
  final String descricao;
}

class LocalTrabalho {
  const LocalTrabalho({
    required this.id,
    required this.apelido,
    required this.cep,
    required this.uf,
    required this.cidade,
    required this.bairro,
    required this.logradouro,
    required this.latitude,
    required this.longitude,
    this.fuso = FusoHorario.brasilia,
    this.raioMetros = 50,
  });

  final String id;
  final String apelido;
  final FusoHorario fuso;
  final int raioMetros;
  final String cep;
  final String uf;
  final String cidade;
  final String bairro;
  final String logradouro;
  final double latitude;
  final double longitude;
}

class CampoPersonalizado {
  const CampoPersonalizado({
    required this.id,
    required this.nome,
    required this.tipo,
    this.valorPadrao,
    this.opcoes = const [],
    this.obrigatorio = false,
    this.ativo = true,
  });

  final String id;
  final String nome;
  final TipoCampo tipo;
  final String? valorPadrao;
  final List<String> opcoes;
  final bool obrigatorio;
  final bool ativo;
}

class MotivoDesligamento {
  const MotivoDesligamento({required this.id, required this.descricao, required this.tipo, this.ativo = true});

  final String id;
  final String descricao;
  final TipoDesligamento tipo;
  final bool ativo;
}

/// Aba "Hist. Modificações" do perfil.
class AlteracaoCadastro {
  const AlteracaoCadastro({
    required this.id,
    required this.pessoaId,
    required this.quando,
    required this.tipo,
    required this.quemId,
    required this.descricao,
  });

  final String id;
  final String pessoaId;
  final DateTime quando;
  final String tipo;
  final String quemId;
  final String descricao;
}
