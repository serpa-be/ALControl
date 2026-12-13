package pt.alcontrol

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.viewModels
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import pt.alcontrol.ui.CalendarioScreen
import pt.alcontrol.ui.EstatisticasScreen
import pt.alcontrol.ui.ReservasScreen

class MainActivity : ComponentActivity() {
    private val vm: ReservasViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            // Dark Mode automático (segue o sistema).
            MaterialTheme(colorScheme = if (isSystemInDarkTheme()) darkColorScheme() else lightColorScheme()) {
                Surface { Raiz(vm) }
            }
        }
    }
}

/** Navegação principal: Reservas | Calendário | Estatísticas. */
@Composable
private fun Raiz(vm: ReservasViewModel) {
    val reservas by vm.reservas.collectAsStateWithLifecycle()
    var tab by remember { mutableIntStateOf(0) }

    Scaffold(
        bottomBar = {
            NavigationBar {
                NavigationBarItem(selected = tab == 0, onClick = { tab = 0 },
                    icon = { Text("📋") }, label = { Text("Reservas") })
                NavigationBarItem(selected = tab == 1, onClick = { tab = 1 },
                    icon = { Text("🗓️") }, label = { Text("Calendário") })
                NavigationBarItem(selected = tab == 2, onClick = { tab = 2 },
                    icon = { Text("📊") }, label = { Text("Estatísticas") })
            }
        }
    ) { padding ->
        val m = Modifier.padding(padding)
        when (tab) {
            0 -> ReservasScreen(reservas, vm, m)
            1 -> CalendarioScreen(reservas, m)
            else -> EstatisticasScreen(reservas, m)
        }
    }
}
