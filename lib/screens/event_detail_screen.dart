import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../models/modelos.dart';
import '../routes/app_routes.dart';
import '../services/compromisso_service.dart';
import '../services/erros.dart';
import '../services/notificacao_service.dart';
import '../theme/agenda_theme.dart';
import '../widgets/agenda_widgets.dart';
import '../widgets/lembretes_editor.dart';
import '../widgets/loading_dialog.dart';

const _diasSemana = [
  'Domingo', 'Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado',
];
const _meses = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
  'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
];

String _hm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String _duracao(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return '$m min';
  if (m == 0) return h == 1 ? '1 hora' : '$h horas';
  return '$h h $m min';
}

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  Compromisso? _c;
  List<int> _lembretes = List.of(NotificacaoService.padrao);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c != null) return;
    final c = ModalRoute.of(context)?.settings.arguments as Compromisso?;
    _c = c;
    if (c != null) {
      NotificacaoService.lembretes(c.id).then((v) {
        if (mounted) setState(() => _lembretes = v);
      });
    }
  }

  Future<void> _confirmarExclusao() async {
    final t = context.tokens;

    final excluir = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Fechar',
      barrierColor: t.scrim,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Material(
            color: Colors.transparent,
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: GlassCard(
                    forte: true,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: t.estadoErroSuave,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '!',
                            style: TextStyle(
                              color: t.estadoErro,
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Excluir compromisso?',
                          textAlign: TextAlign.center,
                          style: AgendaText.titulo2(t),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'O lembrete e a ocupação nos grupos também serão removidos.',
                          textAlign: TextAlign.center,
                          style: AgendaText.corpoSuave(t),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: GlassButton(
                                label: 'Cancelar',
                                onPressed: () => Navigator.pop(
                                  dialogContext,
                                  false,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: PrimaryButton(
                                label: 'Excluir',
                                perigo: true,
                                onPressed: () => Navigator.pop(
                                  dialogContext,
                                  true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (excluir == true && mounted) {
      try {
        final c = _c!;
        final lembretes = await NotificacaoService.lembretes(c.id);
        if (!mounted) return;
        await comLoading(
          context,
          () async {
            await CompromissoService.excluir(c.id);
            await NotificacaoService.remover(c.id);
          },
          texto: 'Excluindo...',
        );
        if (mounted) {
          Navigator.pop(
            context,
            ResultadoCompromisso('Compromisso excluído.', () async {
              await CompromissoService.restaurar(c);
              await NotificacaoService.aplicar(c, minutos: lembretes);
            }),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(traduzirErro(e))));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = _c;

    if (c == null) {
      return ScreenScaffold(
        children: [
          Row(
            children: [
              RoundIconButton(
                icone: Icons.chevron_left_rounded,
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 40),
          const EmptyState(
            icone: Icons.event_busy_outlined,
            titulo: 'Compromisso não encontrado',
            texto: 'Volte e abra o compromisso de novo.',
          ),
        ],
      );
    }

    final dataTexto =
        '${_diasSemana[c.inicio.weekday % 7]}, ${c.inicio.day} de ${_meses[c.inicio.month - 1]}';

    return ScreenScaffold(
      children: [
        Row(
          children: [
            RoundIconButton(
              icone: Icons.chevron_left_rounded,
              onTap: () => Navigator.pop(context),
            ),
            Expanded(
              child: Text(
                'Detalhes',
                textAlign: TextAlign.center,
                style: AgendaText.titulo2(t),
              ),
            ),
            const SizedBox(width: 40),
          ],
        ),
        const SizedBox(height: 24),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 64,
                    decoration: BoxDecoration(
                      color: t.minhaCor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.titulo,
                          style: TextStyle(
                            color: t.textoPrincipal,
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(dataTexto, style: AgendaText.corpoSuave(t)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Divider(color: t.linha),
              const SizedBox(height: 16),
              Text('HORÁRIO', style: AgendaText.rotulo(t)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_hm(c.inicio)} – ${_hm(c.fim)}',
                      style: AgendaText.titulo3(t),
                    ),
                  ),
                  Text(
                    _duracao(c.fim.difference(c.inicio)),
                    style: AgendaText.corpoSuave(t),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('LEMBRETES', style: AgendaText.rotulo(t)),
              const SizedBox(height: 4),
              LembretesEditor(
                minutos: _lembretes,
                onChanged: (v) {
                  setState(() => _lembretes = v);
                  NotificacaoService.aplicar(c, minutos: v);
                },
              ),
              const SizedBox(height: 24),
              Text('VISIBILIDADE', style: AgendaText.rotulo(t)),
              const SizedBox(height: 4),
              Text(
                'Outros membros veem só o horário ocupado',
                style: AgendaText.corpo(t),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        PrimaryButton(
          label: 'Editar compromisso',
          onPressed: () async {
            final mudou = await Navigator.pushNamed(
              context,
              AppRoutes.eventForm,
              arguments: c,
            );
            if ((mudou == true || mudou is ResultadoCompromisso) &&
                context.mounted) {
              Navigator.pop(context, mudou);
            }
          },
        ),
        const SizedBox(height: 16),
        GlassButton(
          label: 'Excluir compromisso',
          cor: t.estadoErro,
          onPressed: _confirmarExclusao,
        ),
      ],
    );
  }
}