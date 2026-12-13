package pt.alcontrol.ui

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import pt.alcontrol.logic.opcoesMeses
import pt.alcontrol.logic.titulo
import pt.alcontrol.data.Reserva
import java.time.YearMonth

/** Menu de filtro por mês (Todos os meses ou um mês/ano pela data de entrada). */
@Composable
fun MesFiltroMenu(reservas: List<Reserva>, mes: YearMonth?, aoMudar: (YearMonth?) -> Unit) {
    var aberto by remember { mutableStateOf(false) }
    Box {
        FilterChip(selected = true, onClick = { aberto = true },
            label = { Text("📅 ${mes.titulo()} ▾") })
        DropdownMenu(expanded = aberto, onDismissRequest = { aberto = false }) {
            opcoesMeses(reservas, mes).forEach { opcao ->
                DropdownMenuItem(text = { Text(opcao.titulo()) },
                    onClick = { aoMudar(opcao); aberto = false })
            }
        }
    }
}

/** Cartão limpo com cantos arredondados (usado nas duas tabs). */
@Composable
fun Cartao(modifier: Modifier = Modifier, conteudo: @Composable ColumnScope.() -> Unit) {
    Card(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(18.dp),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainer)
    ) { Column(Modifier.padding(16.dp), content = conteudo) }
}
