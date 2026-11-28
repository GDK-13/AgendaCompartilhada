import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tamanhos de texto do app. O fator multiplica o tamanho de texto que o
/// sistema já aplica (ou seja, soma com o ajuste do Android/iOS).
enum TamanhoTexto {
  normal('Normal', 1.0),
  grande('Grande', 1.2),
  maior('Maior', 1.4),
  maximo('Máximo', 1.7);

  const TamanhoTexto(this.rotulo, this.fator);

  final String rotulo;
  final double fator;
}

@immutable
class Acessibilidade {
  const Acessibilidade({
    this.tamanho = TamanhoTexto.normal,
    this.altoContraste = false,
    this.negrito = false,
  });

  final TamanhoTexto tamanho;
  final bool altoContraste;
  final bool negrito;

  Acessibilidade copyWith({
    TamanhoTexto? tamanho,
    bool? altoContraste,
    bool? negrito,
  }) =>
      Acessibilidade(
        tamanho: tamanho ?? this.tamanho,
        altoContraste: altoContraste ?? this.altoContraste,
        negrito: negrito ?? this.negrito,
      );

  @override
  bool operator ==(Object other) =>
      other is Acessibilidade &&
      other.tamanho == tamanho &&
      other.altoContraste == altoContraste &&
      other.negrito == negrito;

  @override
  int get hashCode => Object.hash(tamanho, altoContraste, negrito);
}

/// Preferências de acessibilidade. Ficam só neste aparelho (cada aparelho
/// pode precisar de um ajuste diferente) e valem já na tela de login.
class AcessibilidadeController extends ValueNotifier<Acessibilidade> {
  AcessibilidadeController() : super(const Acessibilidade());

  static const _kTamanho = 'acess_tamanho_texto';
  static const _kContraste = 'acess_alto_contraste';
  static const _kNegrito = 'acess_negrito';

  /// Chame uma vez no main(), antes do runApp.
  Future<void> carregar() async {
    try {
      final p = await SharedPreferences.getInstance();
      final nome = p.getString(_kTamanho);
      value = Acessibilidade(
        tamanho: TamanhoTexto.values.firstWhere(
          (t) => t.name == nome,
          orElse: () => TamanhoTexto.normal,
        ),
        altoContraste: p.getBool(_kContraste) ?? false,
        negrito: p.getBool(_kNegrito) ?? false,
      );
    } catch (e) {
      debugPrint('Erro ao carregar acessibilidade: $e');
    }
  }

  Future<void> atualizar(Acessibilidade novo) async {
    if (novo == value) return;
    value = novo;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kTamanho, novo.tamanho.name);
      await p.setBool(_kContraste, novo.altoContraste);
      await p.setBool(_kNegrito, novo.negrito);
    } catch (e) {
      debugPrint('Erro ao salvar acessibilidade: $e');
    }
  }
}
