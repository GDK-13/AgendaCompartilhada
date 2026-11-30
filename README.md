<div align="center">

# Agenda Compartilhada

**Encontre o horário livre do grupo.**

Aplicativo Flutter de agenda em grupo: cada pessoa registra seus compromissos, forma grupos e o app calcula os intervalos em que **todos** estão livres.

![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.6-0175C2?logo=dart&logoColor=white)
![Versão](https://img.shields.io/badge/vers%C3%A3o-0.1.0-orange)
![Supabase](https://img.shields.io/badge/Supabase-backend-3ECF8E?logo=supabase&logoColor=white)
![Plataformas](https://img.shields.io/badge/plataformas-Android%20%7C%20Windows-555)
![Acessibilidade](https://img.shields.io/badge/acessibilidade-WCAG%202.2%20AA-6F50CB)

</div>

---

## Sumário

- [Sobre o projeto](#sobre-o-projeto)
- [Funcionalidades](#funcionalidades)
- [Regras de negócio](#regras-de-negócio)
- [Acessibilidade](#acessibilidade)
- [Temas](#temas)
- [Tecnologias](#tecnologias)
- [Arquitetura](#arquitetura)
- [Primeiros passos](#primeiros-passos)
- [Backend (Supabase)](#backend-supabase)
- [Convites e deep links](#convites-e-deep-links)
- [Builds e releases (CI/CD)](#builds-e-releases-cicd)
- [Contribuindo](#contribuindo)
- [Licença](#licença)

## Sobre o projeto

Marcar um horário em que todo mundo pode é trabalhoso: cada pessoa tem sua agenda e a comparação costuma ser feita à mão, em conversas de grupo. A **Agenda Compartilhada** resolve isso. Cada membro mantém a própria agenda, os grupos reúnem pessoas por código ou link de convite, e o app mostra os **horários livres em comum** para uma data e uma janela de tempo escolhidas.

O projeto foi desenvolvido como trabalho acadêmico (UESPI) com foco em duas qualidades: **privacidade** (os membros veem apenas quando os outros estão ocupados, nunca o que estão fazendo) e **acessibilidade** (critérios WCAG 2.2 AA medidos e documentados).

## Funcionalidades

### Conta e perfil
- Cadastro, login e logout com Supabase Auth.
- Perfil com nome e cor de identificação, usada na linha do tempo do grupo.
- Tema salvo na conta: ao entrar em outro aparelho, a aparência é a mesma.

### Minha agenda
- Visão **semanal** com linha do tempo e visão **mensal** com calendário.
- Lista de próximos compromissos.
- Criar, editar e excluir compromissos, com **Desfazer** após cada ação.
- **Lembretes** por notificação local, com antecedência personalizável por compromisso (na hora, 5 min, 1 h, 1 dia, 1 semana ou valor personalizado), com limite por compromisso.

### Grupos
- Criar grupo, entrar por **código** ou **link de convite** e compartilhar o convite pelo sistema.
- Lista de membros com nome e cor.
- Linha do tempo de ocupação por membro, com **filtro de membros** (busca, Todos, Limpar, Inverter, Só eu).
- Sair do grupo, com confirmação.
- **Exclusão automática** de grupos que ficam com um único membro por 7 dias, com aviso na tela e notificação antes da exclusão.

### Horários livres
- Escolha o grupo, a **data**, o **horário de início** e o **horário final**.
- O resultado lista os intervalos em que todos os membros estão livres, com a duração de cada um.
- Compartilhamento do resultado como texto.
- Avisos claros: quando você é o único membro (o resultado mostra só a sua agenda) e quando o resultado depende de cada membro ter preenchido a agenda.

### Desktop
- Layout adaptado para telas largas: menu lateral (com rótulos acima de 1280 px, só ícones entre 900 e 1279 px), painel do dia ao lado do calendário e conteúdo com largura máxima.
- Atalhos de teclado na agenda: `N` novo compromisso, `T` ir para hoje, `←` e `→` semana ou mês anterior e seguinte.

## Regras de negócio

| Código | Regra |
|---|---|
| RN01 | O horário de início de um compromisso deve ser anterior ao final. |
| RN03 | Os outros membros veem apenas os intervalos ocupados, nunca o título do compromisso. |
| RN07 | O resultado dos horários livres depende da agenda preenchida por cada membro, e o app avisa isso. |
| RN09 | Se a pessoa é o único membro do grupo, o resultado mostra só a agenda dela. |
| RN12 | Avisos de privacidade e de prazo são exibidos em cartões de informação. |
| — | Grupo com um só membro é excluído após 7 dias; o prazo real é calculado no banco. |

## Acessibilidade

O projeto adota o **WCAG 2.2 nível AA** como meta e mede os contrastes em todos os temas.

| Critério | Meta | Situação |
|---|---|---|
| Contraste de texto | 4,5 : 1 | Atende nos 5 temas |
| Contraste de ícones e bordas | 3 : 1 | Atende nos 5 temas |
| Texto de erro | 4,5 : 1 | Atende (cores de erro dos temas claros ajustadas) |
| Alvos de toque | mín. 48 px | Atende |
| Foco visível | botões e campos | Atende |
| Escala de texto | até 170% | Atende, somada ao ajuste do sistema |

Recursos de acessibilidade do app:

- **Leitor de tela:** botões de ícone, campos de data e hora e seletores têm rótulo semântico (por exemplo, "Data: 29/11" e "Horário de início: 18:00") e tooltip.
- **Nome visível nos ícones:** na tela do grupo, voltar, membros, compartilhar e sair mostram o nome escrito. Em telas estreitas (menos de 400 px) o nome continua disponível ao leitor de tela e no tooltip.
- **Tamanho do texto:** Normal, Grande, Maior e Máximo.
- **Alto contraste** e **texto em negrito**, nas configurações.
- **A cor nunca é a única informação:** ocupado e livre também são indicados por texto ou ícone.
- Avisos temporários (como "Desfazer") fecham sozinhos, inclusive no celular.

## Temas

Cinco paletas, em `lib/theme/app_theme.dart`. As chaves de cada paleta têm o mesmo nome das variáveis do Figma, o que mantém o mapeamento 1:1 com o design. O arquivo `agenda_theme.dart` adapta esses tokens para os widgets.

| # | Tema | Tipo |
|---|---|---|
| 1 | Aconchegante | Claro |
| 2 | Azul claro | Claro |
| 3 | Azul escuro | Escuro |
| 4 | Multicolor claro | Claro |
| 5 | Roxo e rosa escuro | Escuro |

## Tecnologias

| Área | Tecnologia |
|---|---|
| Framework | Flutter `>=3.27.0` (canal stable), Material 3 |
| Linguagem | Dart `^3.6.0` |
| Backend | Supabase (Auth, Postgres, funções RPC) via `supabase_flutter ^2.18.0` |
| Notificações | `flutter_local_notifications ^19.5.0` e `timezone ^0.10.1` |
| Calendário | `table_calendar ^3.1.3` |
| Compartilhamento | `share_plus ^13.3.1` |
| Deep links | `app_links ^7.2.2` |
| Preferências locais | `shared_preferences ^2.5.6` |
| Ícone do app | `flutter_launcher_icons ^0.14.4` (dev) |
| Análise estática | `flutter_lints ^6.0.0` (dev) |
| CI/CD | GitHub Actions |

## Arquitetura

```
lib/
├── main.dart            # Inicialização: Supabase, notificações, tema e acessibilidade
├── app.dart             # MaterialApp, temas e rotas
├── identidade.dart      # Nome, slogan e tom de voz do app
├── routes/              # Rotas nomeadas
├── screens/             # Telas: login, cadastro, home, evento, grupo, configurações
├── widgets/             # Componentes reutilizáveis (botões, cards, calendário, desktop, sheets)
├── services/            # Acesso ao Supabase e às notificações
│   ├── auth_service.dart
│   ├── compromisso_service.dart
│   ├── grupo_service.dart
│   ├── perfil_service.dart
│   ├── convite_service.dart
│   └── notificacao_service.dart
├── controllers/         # Estado global: tema e acessibilidade
├── models/              # Compromisso, Grupo, Membro, Intervalo...
└── theme/               # Paletas e tokens de design
```

Princípios adotados:

- **Camada de serviços** estática e sem estado de interface, para isolar o acesso ao backend das telas.
- **Tokens de design** em vez de cores soltas: todo widget lê as cores do tema atual (`context.tokens`).
- **Texto de interface em um só lugar de estilo**, definido em `identidade.dart`: frases curtas, verbos no imperativo e sem presumir gênero.
- **Responsivo por breakpoints**, com um único código para celular e desktop.

## Primeiros passos

### Pré-requisitos

- [Flutter](https://docs.flutter.dev/get-started/install) `>=3.27.0` (canal stable), com Dart `^3.6.0`
- Para Android: JDK 17 e Android SDK
- Para Windows: Visual Studio com a carga de trabalho "Desenvolvimento para desktop com C++"
- Um projeto no [Supabase](https://supabase.com) (veja [Backend](#backend-supabase))

### Instalação

```bash
git clone https://github.com/GDK-13/AgendaCompartilhada.git
cd AgendaCompartilhada
flutter pub get
```

### Configuração

O app **não inicia** sem a URL e a chave pública do Supabase, passadas com `--dart-define`.

Crie `config/dev.json` (adicione `config/` ao `.gitignore` e **nunca** faça commit de chaves):

```json
{
  "SUPABASE_URL": "https://SEU-PROJETO.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "SUA_CHAVE_PUBLICA"
}
```

### Execução

```bash
# Android ou Windows
flutter run --dart-define-from-file=config/dev.json

# ou informando as variáveis na linha de comando
flutter run \
  --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLICA
```

### Build local

```bash
flutter build apk --release --dart-define-from-file=config/dev.json
flutter build windows --release --dart-define-from-file=config/dev.json
```

## Notificações e permissões (Android)

Os lembretes são notificações locais, agendadas no aparelho, e funcionam com o app fechado. Permissões declaradas no `AndroidManifest.xml`:

| Permissão | Motivo |
|---|---|
| `INTERNET` | Comunicação com o Supabase |
| `POST_NOTIFICATIONS` | Exibir notificações (pedida em tempo de execução no Android 13+) |
| `RECEIVE_BOOT_COMPLETED` | Reagendar os lembretes depois de reiniciar o aparelho |
| `USE_EXACT_ALARM` | Disparar o lembrete na hora certa (concedida automaticamente a apps de agenda no Android 13+) |
| `SCHEDULE_EXACT_ALARM` (até a API 32) | Mesmo objetivo, no Android 12 |

O Android mínimo suportado pelo ícone adaptativo é a API 21 (`min_sdk_android: 21`).

## Ícone do app

Os arquivos ficam em `assets/icon/` (`icon.png` e `icon_foreground.png`; o ícone monocromático do Android 13+ é opcional). Para regenerar:

```bash
flutter pub get
dart run flutter_launcher_icons
```

## Backend (Supabase)

O app usa as tabelas `perfis`, `compromissos`, `grupos`, `participacoes` e `avisos`, além de funções RPC para as operações que dependem de regras no servidor:

| Função | Uso |
|---|---|
| `entrar_grupo` | Entrar em um grupo por código |
| `sair_grupo` | Sair do grupo (e acionar a exclusão de grupo vazio) |
| `membros_do_grupo` | Listar membros de um grupo |
| `ocupacoes_do_grupo` | Intervalos ocupados de cada membro, sem títulos (RN03) |
| `horarios_livres_do_grupo` | Intervalos livres em comum para uma janela de tempo |
| `dias_para_excluir_grupo` | Prazo, em dias, para excluir grupo com um só membro |

Recomenda-se habilitar **Row Level Security** em todas as tabelas, de modo que cada pessoa acesse apenas os próprios compromissos e os dados dos grupos de que participa.

## Convites e deep links

Cada grupo tem um código. O app gera e interpreta dois formatos de link:

- **Link web:** `https://gdk-13.github.io/agenda-convite/?codigo=CODIGO`, clicável em qualquer aplicativo de mensagens (página hospedada no GitHub Pages).
- **Link do app:** `agenda://convite?codigo=CODIGO`, aberto diretamente pelo aplicativo instalado.

Ao colar um link ou um código na tela de entrada, o app extrai o código automaticamente. A mensagem de convite inclui o código como alternativa caso o link não abra.

No Android, o app registra o esquema `agenda://convite` no `intent-filter` de `android/app/src/main/AndroidManifest.xml` (`VIEW`, `DEFAULT` e `BROWSABLE`). O link `https` não é um App Link verificado: ele abre a página de convite no navegador, e o código sempre pode ser digitado à mão.

## Builds e releases (CI/CD)

O workflow [`build.yml`](.github/workflows/build.yml) roda a cada push na `main`, em tags `v*` e manualmente:

```
push / tag ──► android  (APK)  ─┐
           └─► windows  (ZIP)  ─┴─► release (publica na aba Releases)
```

1. Os jobs `android` e `windows` compilam em paralelo.
2. Se **os dois** passarem, o job `release` publica uma única release com os dois arquivos.

| Gatilho | Resultado |
|---|---|
| Push na `main` | Release **"Última versão (main)"** (pré-lançamento, tag `latest`, arquivos substituídos a cada build) |
| Tag `v*` | Release com o nome da tag |

Para lançar uma versão:

```bash
git tag v0.1.0
git push --tags
```

**Secrets necessários** no repositório (Settings → Secrets and variables → Actions):

| Secret | Descrição |
|---|---|
| `SUPABASE_URL` | URL do projeto Supabase |
| `SUPABASE_PUBLISHABLE_KEY` | Chave pública (publishable) do projeto |

O projeto está na versão `0.1.0` (`pubspec.yaml`, com `publish_to: none`). Observações do pipeline: a pasta `android/` precisa estar versionada; o build Android tenta até 3 vezes por causa de limites (HTTP 429) do Maven Central em IPs de runners; minify/shrink (R8) é desligado no Gradle.

## Contribuindo

1. Crie um branch a partir da `main`: `git checkout -b feat/minha-mudanca`.
2. Faça commits no padrão **Conventional Commits**, em português: `feat(agenda): ...`, `fix(tema): ...`, `chore(ci): ...`.
3. Antes de abrir o Pull Request, rode:
   ```bash
   dart format .
   flutter analyze
   ```
4. Ao mexer na interface, mantenha os critérios de [acessibilidade](#acessibilidade): rótulos semânticos, alvos de 48 px, contraste mínimo e texto que escala.

## Licença

Defina a licença do projeto (por exemplo, MIT) adicionando um arquivo `LICENSE` na raiz.
