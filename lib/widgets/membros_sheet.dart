import 'package:flutter/material.dart';

import '../models/modelos.dart';
import '../services/erros.dart';
import '../services/grupo_service.dart';
import '../theme/agenda_theme.dart';
import 'agenda_widgets.dart';

/// Bottom sheet com os membros do grupo (nome, avatar e pronome).
Future<void> mostrarMembros(BuildContext context, Grupo g) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.tokens.scrim,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _MembrosSheet(grupo: g),
  );
}

class _MembrosSheet extends StatefulWidget {
  const _MembrosSheet({required this.grupo});

  final Grupo grupo;

  @override
  State<_MembrosSheet> createState() => _MembrosSheetState();
}

class _MembrosSheetState extends State<_MembrosSheet> {
  late Future<List<Membro>> _futuro = GrupoService.membros(widget.grupo.id);

  void _tentarDeNovo() =>
      setState(() => _futuro = GrupoService.membros(widget.grupo.id));

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final altura = MediaQuery.sizeOf(context).height * 0.7;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AgendaDims.espaco12),
        child: GlassCard(
          forte: true,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: altura),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: t.textoFraco,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AgendaDims.espaco16),
                Text('Membros', style: AgendaText.titulo2(t)),
                const SizedBox(height: 4),
                Text(widget.grupo.nome, style: AgendaText.subtitulo(t)),
                const SizedBox(height: AgendaDims.espaco16),
                Flexible(
                  child: FutureBuilder<List<Membro>>(
                    future: _futuro,
                    builder: (context, snap) {
                      if (snap.connectionState != ConnectionState.done) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (snap.hasError) {
                        return StatusBanner(
                          texto: traduzirErro(snap.error!),
                          tipo: BannerTipo.erro,
                          acao: 'Tentar de novo',
                          onAcao: _tentarDeNovo,
                        );
                      }
                      final lista = snap.data ?? const <Membro>[];
                      if (lista.isEmpty) {
                        return Text(
                          'Nenhum membro encontrado neste grupo.',
                          style: AgendaText.corpoSuave(t),
                        );
                      }
                      return ListView.separated(
                        shrinkWrap: true,
                        itemCount: lista.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AgendaDims.espaco8),
                        itemBuilder: (_, i) => _MembroTile(m: lista[i]),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AgendaDims.espaco16),
                GlassButton(
                  label: 'Fechar',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MembroTile extends StatelessWidget {
  const _MembroTile({required this.m});

  final Membro m;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final detalhe = m.pronome == Pronome.naoInformar
        ? null
        : m.pronome.rotulo;
    return Semantics(
      label: '${m.nome}${m.voce ? ', você' : ''}'
          '${detalhe != null ? ', $detalhe' : ''}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            MemberAvatar(nome: m.nome, cor: t.membro(m.corIndice), tamanho: 44),
            const SizedBox(width: AgendaDims.espaco12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.voce ? '${m.nome} (você)' : m.nome,
                    style: AgendaText.corpo(t),
                  ),
                  if (detalhe != null)
                    Text(detalhe, style: AgendaText.corpoSuave(t)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
