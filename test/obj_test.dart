import 'package:flutter_test/flutter_test.dart';

abstract class Pessoa {
  late int _id;
  String nome;

  Pessoa(this.nome);

  int get id => _id;

  set id(int id) {
    if (id > 0) {
      _id = id;
    } else {
      throw ArgumentError('Identificador deve ser não negativo.');
    }
  }
}

// --- NOVA CLASSE PROFESSOR ---
class Professor extends Pessoa {
  String especialidade;

  Professor(super.nome, this.especialidade);

  void darAula() {
    print('O professor $nome está dando aula de $especialidade.');
  }
}

mixin Ano {
  late int _ano;

  int get ano => _ano;

  set aggression(int ano) { // Corrigido o nome do setter para 'ano'
     if (ano > 0) {
      _ano = ano;
    } else {
      throw ArgumentError('Ano deve ser não negativo.');
    }
  }
  
  // Notei que no seu código original o setter estava faltando o nome 'ano'
  set ano(int valor) {
    if (valor > 0) {
      _ano = valor;
    } else {
      throw ArgumentError('Ano deve ser não negativo.');
    }
  }
}

class Aluno extends Pessoa with Ano {
  Aluno(super.nome, int ano) {
    this.ano = ano;
  }
}

class Disciplina {
  String nome;
  Disciplina(this.nome);
}

class Turma with Ano {
  Disciplina disciplina;
  final List<Aluno> _alunos = [];

  Turma(this.disciplina, int ano) {
    this.ano = ano;
  }

  void matricular(Aluno aluno) {
    if (aluno.ano == ano) {
      _alunos.add(aluno);
    } else {
      throw ArgumentError('Ano deve ser mesmo.');
    }
  }
}

class Historico extends Turma {
  Map<Aluno, List<double>> notas = {};

  Historico(super.disciplina, super.ano);

  @override
  void matricular(Aluno aluno) {
    super.matricular(aluno);
    notas[aluno] = [];
  }

  // Método para adicionar notas (ajuda nos testes)
  void adicionarNota(Aluno aluno, double nota) {
    if (notas.containsKey(aluno)) {
      notas[aluno]!.add(nota);
    }
  }

  double media(Aluno aluno) {
    List<double>? listaNotas = notas[aluno];
    
    // Se o aluno não tem notas ou não existe, média é 0
    if (listaNotas == null || listaNotas.isEmpty) return 0.0;

    double soma = 0;
    for (double nota in listaNotas) {
      soma += nota;
    }
    
    // Divide pela quantidade de notas do aluno específico
    return soma / listaNotas.length;
  }

  // --- NOVO MÉTODO DE APROVAÇÃO ---
  bool estaAprovado(Aluno aluno) {
    return media(aluno) >= 6.0;
  }
}
void main() {
  test('Testar aprovação de alunos', () {
    Disciplina flutter = Disciplina('Flutter');
    Historico historico = Historico(flutter, 2023);
    
    Aluno aluno1 = Aluno('Maria', 2023);
    aluno1.id = 1;
    historico.matricular(aluno1);

    // Adicionando notas para a Maria
    historico.adicionarNota(aluno1, 8.0);
    historico.adicionarNota(aluno1, 5.0); // Média 6.5

    print('Média da ${aluno1.nome}: ${historico.media(aluno1)}');
    
    // Verificando aprovação
    expect(historico.estaAprovado(aluno1), isTrue);
    
    // Teste com aluno reprovado
    Aluno aluno2 = Aluno('João', 2023);
    aluno2.id = 2;
    historico.matricular(aluno2);
    historico.adicionarNota(aluno2, 4.0);
    historico.adicionarNota(aluno2, 5.5); // Média 4.75
    
    expect(historico.estaAprovado(aluno2), isFalse);
  });
}