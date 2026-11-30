import 'package:flutter/material.dart';

import '../theme/agenda_theme.dart';

/// SnackBar padrão do app (flutuante, com contraste calculado).
/// Com [acao] mostra um botão, ex.: "Desfazer" (fica 6 s na tela).
void mostrarSnack(
  BuildContext context,
  String texto, {
  String? acao,
  VoidCallback? onAcao,
  bool erro = false,
}) {
  final t = context.tokens;
  final fundo = t.textoPrincipal;
  final sobre = AgendaContraste.sobre(fundo);
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  final duracao = Duration(seconds: acao == null ? 4 : 6);
  final controle = messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(
        AgendaDims.espaco24,
        0,
        AgendaDims.espaco24,
        100, // acima da tab bar
      ),
      backgroundColor: fundo,
      duration: duracao,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AgendaDims.raioCampo),
      ),
      content: Row(
        children: [
          Icon(
            erro ? Icons.error_outline : Icons.check_circle_outline,
            size: 20,
            color: sobre,
          ),
          const SizedBox(width: AgendaDims.espaco12),
          Expanded(
            child: Text(texto, style: TextStyle(color: sobre, fontSize: 14)),
          ),
        ],
      ),
      action: acao == null
          ? null
          : SnackBarAction(
              label: acao,
              textColor: sobre,
              onPressed: onAcao ?? () {},
            ),
    ),
  );
  // Em versões novas do Flutter, SnackBar com ação não some sozinho (e no
  // celular com leitor de tela também não). Fecha por tempo, sempre.
  Future.delayed(duracao, () {
    try {
      controle.close();
    } catch (_) {}
  });
}
