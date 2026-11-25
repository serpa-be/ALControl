import SwiftUI
import SwiftData

/// Ponto de entrada da aplicação ALControl.
/// Configura o contentor SwiftData (persistência local) e a navegação principal.
@main
struct ALControlApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        // Cria/abre a base de dados local com o modelo `Reserva`.
        .modelContainer(for: Reserva.self)
    }
}

/// Configuração simples da app.
enum ALControlConfig {
    /// Se `true`, no primeiro arranque (base de dados vazia) são inseridos dados de exemplo.
    /// Põe `false` para começar com a app vazia.
    static let carregarExemplosNoPrimeiroArranque = true
}

/// TabView principal: Reservas | Estatísticas.
struct RootView: View {
    @Environment(\.modelContext) private var context
    @Query private var reservas: [Reserva]
    @AppStorage("seedInicialFeito") private var seedFeito = false

    var body: some View {
        TabView {
            ReservasView()
                .tabItem { Label("Reservas", systemImage: "calendar.badge.clock") }

            EstatisticasView()
                .tabItem { Label("Estatísticas", systemImage: "chart.bar.xaxis") }
        }
        .task {
            // Seed apenas uma vez, e apenas se a base de dados estiver vazia.
            guard ALControlConfig.carregarExemplosNoPrimeiroArranque, !seedFeito else { return }
            if reservas.isEmpty { SeedData.inserir(em: context) }
            seedFeito = true
        }
    }
}

#Preview {
    RootView()
        .modelContainer(SeedData.previewContainer)
}
