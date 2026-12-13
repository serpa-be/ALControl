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

/// TabView principal: Reservas | Calendário | Estatísticas.
struct RootView: View {
    var body: some View { 
        TabView {
            ReservasView()
                .tabItem { Label("Reservas", systemImage: "calendar.badge.clock") }

            CalendarioView()
                .tabItem { Label("Calendário", systemImage: "calendar") }

            EstatisticasView()
                .tabItem { Label("Estatísticas", systemImage: "chart.bar.xaxis") }
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: Reserva.self, inMemory: true)
}