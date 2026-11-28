import 'package:flutter/foundation.dart';

import '../models/modelos.dart';
import 'auth_service.dart';
import 'supabase_service.dart';

class PerfilService {
  /// Índice da cor de avatar escolhida. O app.dart aplica esse valor ao tema,
  /// então todas as telas passam a usar a cor do perfil.
  static final ValueNotifier<int> cor = ValueNotifier<int>(0);

  /// Busca a cor no servidor (ao abrir o app logado e ao entrar na conta).
  static Future<void> carregarCor() async {
    try {
      cor.value = (await meu()).corIndice;
    } catch (e) {
      debugPrint('Erro ao carregar a cor do perfil: $e');
    }
  }

  /// Volta ao padrão ao sair da conta.
  static void limparCor() => cor.value = 0;

  static Future<Perfil> meu() async {
    final row = await SupabaseService.client
        .from('perfis')
        .select('nome, pronome, cor_indice')
        .eq('id', AuthService.uid)
        .single()
        .timeout(limiteRede);
    return Perfil.fromMap(Map<String, dynamic>.from(row as Map));
  }

  static Future<void> salvar(Perfil p) async {
    await SupabaseService.client
        .from('perfis')
        .update({
          'nome': p.nome.trim(),
          'pronome': p.pronome.valor,
          'cor_indice': p.corIndice,
        })
        .eq('id', AuthService.uid)
        .timeout(limiteRede);
    // Mantém o nome dos metadados da conta igual ao do perfil.
    cor.value = p.corIndice;
    await AuthService.salvarNome(p.nome);
  }
}
