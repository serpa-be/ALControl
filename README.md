# ALControl

Controlo de reservas de Alojamento Local. SwiftUI + SwiftData + Charts.
Sem taxas, impostos ou comissões: todos os valores são o `pagamento` inteiro de cada reserva.

## Como correr no Xcode
1. Xcode → **File ▸ New ▸ Project ▸ iOS ▸ App**. Nome: `ALControl`, Interface: **SwiftUI**,
   Language: **Swift**, Storage: **None** (o SwiftData é configurado no código).
2. Apaga os ficheiros `ALControlApp.swift` e `ContentView.swift` gerados.
3. Arrasta as pastas `Models`, `ViewModels`, `Views`, `Utilities`, `Services` e o ficheiro
   `ALControlApp.swift` para o projeto (marca *Copy items if needed* e o target `ALControl`).
4. **Deployment Target**: iOS 17.0 ou superior (necessário para SwiftData e `SectorMark`).
5. Escolhe o simulador **iPhone 14** e carrega em ▶︎ (⌘R).

Os dados de exemplo são inseridos no primeiro arranque. Para desligar: `ALControlConfig.carregarExemplosNoPrimeiroArranque = false`
em `ALControlApp.swift`. Para repor: apaga a app do simulador.

## Estrutura
| Ficheiro | Função |
|---|---|
| `ALControlApp.swift` | Entrada da app, `ModelContainer`, `TabView`, seed inicial |
| `Models/Reserva.swift` | Modelo SwiftData (`@Model`) |
| `Models/MesFiltro.swift` | Filtro "Todos / mês-ano" por data de entrada |
| `ViewModels/ReservasQuery.swift` | Filtragem, ordenação e cálculo de `Estatisticas` |
| `Views/ReservasView.swift` | Tab Reservas (filtro, ordenação, lista, FAB) |
| `Views/ReservaRow.swift` | Cartão da reserva + botão "Pagamento recebido" |
| `Views/ReservaFormView.swift` | Formulário criar/editar/eliminar com validação |
| `Views/EstatisticasView.swift` | Dashboard com cartões e gráficos (Charts) |
| `Views/FiltrosViews.swift` | Menus de mês e de ordenação reutilizáveis |
| `Services/SeedData.swift` | Dados de exemplo e container para Previews |
| `Utilities/Formatters.swift` | Formatação de euros e datas (pt-PT) |

## GitHub Actions (CI)
O workflow `.github/workflows/ios.yml` compila a app num runner macOS em cada push para `main`
e em cada pull request. O projeto Xcode é gerado a partir de `project.yml` com o XcodeGen.

Localmente, em alternativa ao passo manual descrito acima:

    brew install xcodegen
    xcodegen generate
    open ALControl.xcodeproj

## Versão Android
Pasta `android/` (Kotlin + Jetpack Compose + Room). O workflow `.github/workflows/android.yml`
compila um APK debug e publica-o como artifact (`ALControl-debug-apk`).
Localmente: abre a pasta `android/` no Android Studio e corre ▶︎.
