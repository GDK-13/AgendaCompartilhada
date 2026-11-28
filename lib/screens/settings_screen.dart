import 'package:flutter/material.dart';

import '../controllers/acessibilidade_controller.dart';
import '../controllers/theme_controller.dart';
import '../models/modelos.dart';
import '../services/auth_service.dart';
import '../services/erros.dart';
import '../services/notificacao_service.dart';
import '../services/perfil_service.dart';
import '../theme/agenda_theme.dart';
import '../widgets/agenda_snackbar.dart';
import '../widgets/agenda_widgets.dart';
import '../widgets/settings_widgets.dart';

/// Configurações: perfil, aparência, notificações e conta.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.themeController,
    required this.acessibilidade,
  });

  final ThemeController themeController;
  final AcessibilidadeController acessibilidade;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nome = TextEditingController();

  Perfil? _salvo; // último estado gravado no servidor
  Pronome _pronome = Pronome.naoInformar;
  int _cor = 0;
  bool _carregando = true;
  bool _salvando = false;
  String? _erro; // falha de rede (banner)
  String? _erroNome; // validação (no campo)

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final p = await PerfilService.meu();
      if (!mounted) return;
      _aplicar(p);
    } catch (e) {
      if (mounted) setState(() => _erro = traduzirErro(e));
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _aplicar(Perfil p) {
    setState(() {
      _salvo = p;
      _nome.text = p.nome;
      _pronome = p.pronome;
      _cor = p.corIndice;
      _erroNome = null;
    });
    // O app inteiro usa a cor do perfil (avatar, seus compromissos).
    PerfilService.cor.value = p.corIndice;
  }

  bool get _alterado {
    final s = _salvo;
    if (s == null) return false;
    return _nome.text.trim() != s.nome ||
        _pronome != s.pronome ||
        _cor != s.corIndice;
  }

  Future<void> _salvarPerfil() async {
    final antigo = _salvo;
    if (antigo == null) return;
    if (_nome.text.trim().isEmpty) {
      setState(() => _erroNome = 'Informe seu nome.');
      return;
    }
    final novo = Perfil(
      nome: _nome.text.trim(),
      pronome: _pronome,
      corIndice: _cor,
    );
    setState(() {
      _salvando = true;
      _erroNome = null;
    });
    try {
      await PerfilService.salvar(novo);
      if (!mounted) return;
      _aplicar(novo);
      mostrarSnack(
        context,
        'Perfil salvo.',
        acao: 'Desfazer',
        onAcao: () async {
          try {
            await PerfilService.salvar(antigo);
            if (mounted) _aplicar(antigo);
          } catch (e) {
            if (mounted) mostrarSnack(context, traduzirErro(e), erro: true);
          }
        },
      );
    } catch (e) {
      if (mounted) mostrarSnack(context, traduzirErro(e), erro: true);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _permitirNotificacoes() async {
    await NotificacaoService.pedirPermissao();
    if (mounted) {
      mostrarSnack(context, 'Pedido de permissão enviado ao sistema.');
    }
  }

  Future<void> _sair() async {
    final ok = await confirmarAcao(
      context,
      titulo: 'Sair da conta?',
      texto: 'Os lembretes deste aparelho serão desligados até você entrar '
          'de novo.',
      confirmar: 'Sair',
      perigo: true,
    );
    if (!ok || !mounted) return;
    try {
      await NotificacaoService.cancelarTodas();
      await AuthService.sair(); // o app volta sozinho para o login
    } catch (e) {
      if (mounted) mostrarSnack(context, traduzirErro(e), erro: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return ScreenScaffold(
      header: ScreenHeader(
        titulo: 'Configurações',
        subtitulo: 'Perfil, aparência e notificações.',
        leading: RoundIconButton(
          icone: Icons.arrow_back_rounded,
          onTap: () => Navigator.pop(context),
        ),
      ),
      children: [
        const SectionHeader('PERFIL'),
        GlassCard(child: _perfil(t)),
        const SectionHeader('APARÊNCIA'),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tema', style: AgendaText.corpo(t)),
              const SizedBox(height: AgendaDims.espaco12),
              Wrap(
                spacing: AgendaDims.espaco12,
                runSpacing: AgendaDims.espaco12,
                children: [
                  for (var i = 0; i < AppThemes.todos.length; i++)
                    _ThemeTile(
                      theme: AppThemes.todos[i],
                      selected: AppThemes.todos[i].id == t.id,
                      onTap: () => widget.themeController
                          .setTheme(AppThemeId.values[i]),
                    ),
                ],
              ),
              const SizedBox(height: AgendaDims.espaco12),
              Text(
                'Sua escolha de tema fica salva na sua conta e neste aparelho.',
                style: AgendaText.corpoSuave(t),
              ),
            ],
          ),
        ),
        const SectionHeader('ACESSIBILIDADE'),
        ValueListenableBuilder<Acessibilidade>(
          valueListenable: widget.acessibilidade,
          builder: (context, a, _) => GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Tamanho do texto', style: AgendaText.corpo(t)),
                const SizedBox(height: AgendaDims.espaco8),
                Wrap(
                  spacing: AgendaDims.espaco8,
                  runSpacing: AgendaDims.espaco8,
                  children: [
                    for (final x in TamanhoTexto.values)
                      OptionPill(
                        rotulo: x.rotulo,
                        selecionado: x == a.tamanho,
                        onTap: () => widget.acessibilidade
                            .atualizar(a.copyWith(tamanho: x)),
                      ),
                  ],
                ),
                const SizedBox(height: AgendaDims.espaco12),
                Text(
                  'Exemplo: é assim que os textos do app aparecem. O app também '
                  'segue o tamanho de texto configurado no seu aparelho.',
                  style: AgendaText.corpoSuave(t),
                ),
                const SizedBox(height: AgendaDims.espaco12),
                Divider(color: t.linha, height: 1),
                SettingsRow(
                  icone: Icons.contrast_rounded,
                  titulo: 'Alto contraste',
                  subtitulo:
                      'Texto preto ou branco, fundos lisos e bordas fortes.',
                  onTap: () => widget.acessibilidade
                      .atualizar(a.copyWith(altoContraste: !a.altoContraste)),
                  trailing: PhysicalToggle(
                    valor: a.altoContraste,
                    rotulo: 'Alto contraste',
                    onChanged: (v) => widget.acessibilidade
                        .atualizar(a.copyWith(altoContraste: v)),
                  ),
                ),
                Divider(color: t.linha, height: 1),
                SettingsRow(
                  icone: Icons.format_bold_rounded,
                  titulo: 'Texto em negrito',
                  subtitulo: 'Deixa todas as letras mais grossas.',
                  onTap: () => widget.acessibilidade
                      .atualizar(a.copyWith(negrito: !a.negrito)),
                  trailing: PhysicalToggle(
                    valor: a.negrito,
                    rotulo: 'Texto em negrito',
                    onChanged: (v) =>
                        widget.acessibilidade.atualizar(a.copyWith(negrito: v)),
                  ),
                ),
                const SizedBox(height: AgendaDims.espaco8),
                Text(
                  'Estas opções valem só neste aparelho.',
                  style: AgendaText.corpoSuave(t),
                ),
              ],
            ),
          ),
        ),
        const SectionHeader('NOTIFICAÇÕES'),
        GlassCard(
          padding: const EdgeInsets.all(AgendaDims.espaco8),
          child: SettingsRow(
            icone: Icons.notifications_outlined,
            titulo: 'Permitir notificações',
            subtitulo: 'Necessário para os lembretes dos compromissos.',
            onTap: _permitirNotificacoes,
          ),
        ),
        const SectionHeader('CONTA'),
        GlassCard(
          padding: const EdgeInsets.all(AgendaDims.espaco8),
          child: Column(
            children: [
              SettingsRow(
                icone: Icons.mail_outline_rounded,
                titulo: 'E-mail',
                subtitulo: AuthService.email,
              ),
              Divider(color: t.linha, height: 1),
              SettingsRow(
                icone: Icons.logout_rounded,
                titulo: 'Sair da conta',
                perigo: true,
                onTap: _sair,
              ),
            ],
          ),
        ),
        const SizedBox(height: AgendaDims.espaco16),
        const InfoNote(
          icone: Icons.lock_outline,
          texto: 'Seu nome e pronome aparecem para quem está nos seus grupos. '
              'Os títulos dos seus compromissos continuam privados.',
        ),
      ],
    );
  }

  Widget _perfil(AgendaTokens t) {
    if (_carregando) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonLine(largura: 64, altura: 64),
              SizedBox(width: AgendaDims.espaco16),
              Expanded(child: SkeletonLine(altura: 20)),
            ],
          ),
          SizedBox(height: AgendaDims.espaco16),
          SkeletonLine(altura: 48),
          SizedBox(height: AgendaDims.espaco12),
          SkeletonLine(largura: 180),
        ],
      );
    }
    if (_erro != null) {
      return StatusBanner(
        texto: _erro!,
        tipo: BannerTipo.erro,
        acao: 'Tentar de novo',
        onAcao: _carregar,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            MemberAvatar(
              nome: _nome.text,
              cor: t.membro(_cor),
              tamanho: 64,
            ),
            const SizedBox(width: AgendaDims.espaco16),
            Expanded(
              child: InsetField(
                label: 'Nome',
                controller: _nome,
                erro: _erroNome,
                onChanged: (_) => setState(() => _erroNome = null),
              ),
            ),
          ],
        ),
        const SizedBox(height: AgendaDims.espaco16),
        Text('Pronome', style: AgendaText.rotulo(t)),
        const SizedBox(height: AgendaDims.espaco8),
        PronomeSelector(
          valor: _pronome,
          onChanged: (p) => setState(() => _pronome = p),
        ),
        const SizedBox(height: AgendaDims.espaco16),
        Text('Cor do avatar', style: AgendaText.rotulo(t)),
        const SizedBox(height: AgendaDims.espaco4),
        CorAvatarSelector(
          indice: _cor,
          onChanged: (i) => setState(() => _cor = i),
        ),
        const SizedBox(height: AgendaDims.espaco16),
        PrimaryButton(
          label: _salvando ? 'Salvando...' : 'Salvar perfil',
          onPressed: (_salvando || !_alterado) ? null : _salvarPerfil,
        ),
      ],
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.theme,
    required this.selected,
    required this.onTap,
  });

  final AgendaTokens theme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = [
      theme.acentoBase,
      theme.membroB,
      theme.membroC,
      theme.estadoLivre,
    ];

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: 'Tema ${theme.nome}',
      excludeSemantics: true,
      child: FocusRing(
        raio: 18,
        child: Material(
          color: theme.fundoBase,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: selected ? theme.acentoBase : theme.linha,
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Container(
              width: 144,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      for (final color in colors)
                        Container(
                          width: 16,
                          height: 16,
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      const Spacer(),
                      if (selected)
                        Icon(
                          Icons.check_circle,
                          size: 18,
                          color: theme.textoPrincipal,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    theme.nome,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: theme.textoPrincipal,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
