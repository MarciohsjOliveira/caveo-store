# Caveo Store (Flutter)

Aplicativo Flutter **produção-ready** que consome a **Fake Store API**, exibe uma **Splash Screen** enquanto prepara o primeiro lote de produtos e mostra uma lista com **paginação infinita**. O projeto usa **Riverpod**, **Dio**, **GoRouter** e um **Command Pattern** leve para organizar as ações de UI.

---

## Sumário
- [Stack](#stack)
- [Arquitetura](#arquitetura)
- [Estrutura de pastas](#estrutura-de-pastas)
- [Primeiros passos](#primeiros-passos)
- [Executar](#executar)
- [Build](#build)
- [Testes e cobertura](#testes-e-cobertura)
- [CI (GitHub Actions)](#ci-github-actions)
- [Design / UX](#design--ux)
- [Resolução de problemas (FAQ)](#resolução-de-problemas-faq)
- [Padrões e convenções](#padrões-e-convenções)
- [Licença](#licença)

---

## Stack
- **Flutter** (null-safety)
- **Riverpod** – injeção e estado
- **Dio** – HTTP
- **GoRouter** – navegação
- **Command Pattern** – organização das ações
- **SharedPreferences** – cache do primeiro lote
- **cached_network_image** – imagens resilientes
- **very_good_analysis** – lints e boas práticas

---

## Arquitetura

### Visão geral
- **domain/**: entidades puras (`Product`).
- **application/**: DTOs, contratos de repositório, estado (`ProductsState`) e **Commands**.
- **infrastructure/**: cliente HTTP (Dio) e repositórios concretos (mapeamentos DTO ↔ entidade, paginação e cache).
- **presentation/**: páginas (`SplashPage`, `ProductsPage`) e widgets (`ProductCard`).
- **shared/**: grafo de **providers** (Riverpod) e utilitários (tema, cores).

### Fluxo
1. **SplashPage** exibe a marca (cor `#0B2C4A`) e dispara `LoadInitialProductsCommand`.
2. **ProductsNotifier.loadInitial()**:
   - tenta **cache** do 1º lote; se vazio, busca página 1;
   - quando `isLoading=false` e `items.isNotEmpty`, a **Splash** navega para `/products`.
3. **ProductsPage**:
   - `ScrollController` observa proximidade do fim e chama `loadNext()`;
   - mostra **loader de rodapé** apenas durante o carregamento incremental (evita “duplo loader” no refresh).
4. **Repository**:
   - estratégia simples: solicita `limit = page * pageSize` e **faz slice** local (reduz API surface).
5. **Erros**:
   - exceções mapeadas para `ProductsState.error`; UI permanece estável.

---

## Estrutura de pastas

```
lib/
├─ app/
│  └─ app_widget.dart
├─ application/
│  ├─ dtos/
│  ├─ repositories/
│  ├─ state/
│  └─ use_cases/              # Commands
├─ domain/
│  └─ entities/
├─ infrastructure/
│  ├─ api/                    # Dio clients
│  └─ repositories/
├─ presentation/
│  ├─ pages/
│  └─ widgets/
└─ shared/
   ├─ providers/
   └─ utils/                  # theme, colors, etc.
```

---

## Primeiros passos

### Requisitos
```bash
flutter --version
flutter doctor
```

### Dependências
```bash
flutter pub get
```

### Assets
Garanta que os assets existam e estejam no `pubspec.yaml`:
```yaml
flutter:
  assets:
    - assets/images/caveo_splash.png
```

### Splash e Ícone (opcional, porém recomendado)
Adicione às **dev_dependencies**:
```yaml
dev_dependencies:
  flutter_native_splash: ^2.4.0
  flutter_launcher_icons: ^0.13.1
```

Gere:
```bash
dart run flutter_native_splash:create
dart run flutter_launcher_icons
```

Se aparecer “Could not find package …”, rode `flutter pub get` e repita os comandos acima.

---

## Executar

```bash
# Web
flutter run -d chrome

# iOS (simulador)
flutter run -d ios

# Android (emulador/dispositivo)
flutter run -d android
```

---

## Build

```bash
# Android
flutter build apk --release

# iOS (exige ambiente de assinatura configurado)
flutter build ios --release

# Web
flutter build web
```

---

## Testes e cobertura

O projeto inclui **unit**, **widget** e **integration tests** estáveis (sem rede real; fakes e interceptors; sem uso de `pumpAndSettle` que possa travar).

```bash
# Executa tudo com cobertura
flutter test --coverage

# (opcional) relatório HTML
genhtml coverage/lcov.info -o coverage/html
# macOS: open coverage/html/index.html
# Linux: xdg-open coverage/html/index.html
```

**Meta de cobertura**: ≥ **90%**.

Abrangência chave:
- DTOs (parse e mapeamento)
- Repositório (paginação, cache, erros)
- Notifier (loadInitial / loadNext / refresh, guards de estado)
- Splash (escuta e navegação)
- ProductsPage (scroll infinito, pull-to-refresh, loader de rodapé)
- ProductCard (placeholder e `errorWidget`)
- API (200 OK, status != 200, payload inesperado)

**Integração** (em device/simulador/Chrome):
```bash
flutter test integration_test/app_test.dart
# ou
flutter test -d chrome integration_test/app_test.dart
```

---

## CI (GitHub Actions)

Crie `.github/workflows/ci.yaml`:

```yaml
name: CI

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  flutter-ci:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          channel: stable

      - run: flutter pub get

      # Formatação e lints
      - run: dart format --set-exit-if-changed .
      - run: flutter analyze

      # Testes + cobertura
      - run: flutter test --coverage

      # Artefato de cobertura
      - uses: actions/upload-artifact@v4
        with:
          name: coverage-lcov
          path: coverage/lcov.info
```

> Opcional: integrar Codecov/Sonar para badge de cobertura.

---

## Design / UX
- **Branding**: usa a cor da Caveo `#0B2C4A` (ver `AppColors.brand`) em superfícies primárias e AppBar.
- **Imagens**: `cached_network_image` com placeholder leve e `errorWidget` explícito.
- **Performance**: `ListView.builder` + cache de imagens; chamadas de rede limitadas.
- **Acessibilidade**: textos com `maxLines` e `TextOverflow.ellipsis`; contraste baseado no tema.
- **Animações** (opcional): pode-se adicionar toques sutis em interações (ex.: hero/scale/fade) sem comprometer 60fps.

---

## Resolução de problemas (FAQ)

**VS Code exibiu “Você não tem uma extensão para depuração YAML”?**  
É apenas sugestão do editor. Instalar a extensão YAML ajuda em `pubspec.yaml`, mas não é obrigatório.

**`flutter_native_splash` / `flutter_launcher_icons` não encontrados**  
Adicione às `dev_dependencies` e rode `flutter pub get` antes de:
```bash
dart run flutter_native_splash:create
dart run flutter_launcher_icons
```

**Testes travando com `pumpAndSettle`**  
Os testes foram escritos com **pumps limitados** justamente para evitar travas causadas por carregadores/streams/imagens.

**Warning “At least one test creates an HttpClient”**  
Não há chamadas reais de rede; usamos fakes/interceptadores. O aviso é padrão do binding de testes.

---

## Padrões e convenções
- **Imports** via `package:` para arquivos de `lib/`.
- **Lints**: `very_good_analysis`; manter `dart format` limpo.
- **Estado imutável** (`copyWith`) e providers para injeção.
- **Erros** com mensagens amigáveis no `ProductsState.error`.
- **Testes determinísticos**: sem rede real; fakes e overrides no Riverpod.

---

## Licença
Este projeto segue a licença do repositório original (se aplicável). Atualize este bloco conforme a política da sua organização.
