# ALControl

Controlo de reservas de Alojamento Local, em duas apps nativas.
Sem taxas, impostos ou comissões: todos os valores são o `pagamento` inteiro de cada reserva.

## Estrutura do repositório

```
ALControl/
├── ios/                    App iOS (SwiftUI + SwiftData + Charts)
│   ├── project.yml         Definição do projeto Xcode (XcodeGen)
│   └── ALControl/
│       ├── ALControlApp.swift      Entrada da app, TabView, seed inicial
│       ├── Models/                 Reserva (@Model) e filtro por mês
│       ├── ViewModels/             Filtragem, ordenação e estatísticas
│       ├── Views/                  Ecrãs: Reservas, formulário, Estatísticas
│       ├── Services/               Dados de exemplo
│       └── Utilities/              Formatação de euros e datas (pt-PT)
├── android/                App Android (Kotlin + Jetpack Compose + Room)
│   └── app/src/main/java/pt/alcontrol/
│       ├── MainActivity.kt, ReservasViewModel.kt
│       ├── data/                   Entidade, base de dados (Room), seed
│       ├── logic/                  Filtros, ordenação, estatísticas, formatação
│       └── ui/                     Ecrãs e componentes Compose
└── .github/workflows/
    ├── ios.yml             Compila e gera o .ipa (sem assinatura)
    └── android.yml         Compila e gera o .apk (debug)
```

## iOS
Requer Xcode e iOS 17 ou superior.

    cd ios
    brew install xcodegen
    xcodegen generate
    open ALControl.xcodeproj

Escolhe um simulador iPhone e corre ▶︎ (⌘R).

## Android
Abre a pasta `android/` no Android Studio e corre ▶︎.

## Dados de exemplo
Inseridos no primeiro arranque. Para desligar:
- iOS: `ALControlConfig.carregarExemplosNoPrimeiroArranque = false` em `ALControlApp.swift`
- Android: `CARREGAR_NO_PRIMEIRO_ARRANQUE = false` em `data/SeedData.kt`

## CI (GitHub Actions)
Cada workflow só corre quando mudam os ficheiros da sua plataforma (ou manualmente, no separador Actions).

| Workflow | Artifact |
|---|---|
| `ios.yml` | `ALControl-unsigned-ipa` (não instalável sem assinatura) e `build-log` |
| `android.yml` | `ALControl-debug-apk` (instalável diretamente) |
