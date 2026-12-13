package pt.alcontrol.ui

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import pt.alcontrol.data.Reserva
import pt.alcontrol.logic.*
import java.time.YearMonth
import java.time.format.DateTimeFormatter

private val Verde = Color(0xFF34C759)
private val Laranja = Color(0xFFFF9500)

/** Tab "Estatísticas": cartões + gráfico, calculados a partir da base de dados. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun EstatisticasScreen(reservas: List<Reserva>, modifier: Modifier = Modifier) {
    var mes by remember { mutableStateOf<YearMonth?>(null) }
    val filtradas = remember(reservas, mes) { if (mes == null) reservas else reservas.filter { it.mes() == mes } }
    val s = remember(filtradas) { Estatisticas.de(filtradas) }

    Scaffold(modifier = modifier,
        topBar = { TopAppBar(title = { Text("Estatísticas", fontWeight = FontWeight.Bold) }) }) { padding ->
        Column(Modifier.padding(padding).verticalScroll(rememberScrollState()).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)) {
            MesFiltroMenu(reservas, mes) { mes = it }

            if (filtradas.isEmpty()) {
                Text("Não há reservas para este período.", style = MaterialTheme.typography.bodyLarge)
            } else {
                Cartao {
                    Text("Total de pagamentos", style = MaterialTheme.typography.labelLarge)
                    Text(s.total.eur(), style = MaterialTheme.typography.displaySmall, fontWeight = FontWeight.Bold)
                    Spacer(Modifier.height(8.dp))
                    LinearProgressIndicator(
                        progress = { s.recebido.toFloat() / maxOf(s.total, 1) },
                        modifier = Modifier.fillMaxWidth(), color = Verde)
                    Spacer(Modifier.height(4.dp))
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                        Text("Recebido ${s.recebido.eur()}", style = MaterialTheme.typography.bodySmall)
                        Text("Pendente ${s.pendente.eur()}", style = MaterialTheme.typography.bodySmall)
                    }
                }
                Linha(Stat("Recebido", s.recebido.eur()), Stat("Por receber", s.pendente.eur()))
                Linha(Stat("Reservas", "${s.numReservas}"), Stat("Valor médio / reserva", s.media.eur2()))
                Linha(Stat("Total de pessoas", "${s.totalPessoas}"), Stat("Total de noites", "${s.totalNoites}"))

                Cartao {
                    Text(if (mes == null) "Pagamentos por mês" else "Recebido vs. por receber",
                        style = MaterialTheme.typography.titleMedium)
                    Spacer(Modifier.height(12.dp))
                    GraficoBarras(s.pontosMensais)
                    Spacer(Modifier.height(8.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(16.dp)) {
                        Text("● Recebido", color = Verde, style = MaterialTheme.typography.labelMedium)
                        Text("● Por receber", color = Laranja, style = MaterialTheme.typography.labelMedium)
                    }
                }
            }
        }
    }
}

private data class Stat(val titulo: String, val valor: String)

@Composable
private fun Linha(a: Stat, b: Stat) {
    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        listOf(a, b).forEach { st ->
            Cartao(Modifier.weight(1f)) {
                Text(st.valor, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold, maxLines = 1)
                Text(st.titulo, style = MaterialTheme.typography.bodySmall)
            }
        }
    }
}

/** Barras empilhadas (recebido + pendente) por mês, desenhadas em Canvas. */
@Composable
private fun GraficoBarras(pontos: List<PontoMensal>) {
    val max = (pontos.maxOfOrNull { it.recebido + it.pendente } ?: 1).coerceAtLeast(1)
    val texto = MaterialTheme.colorScheme.onSurface
    Column {
        Canvas(Modifier.fillMaxWidth().height(180.dp)) {
            val n = pontos.size
            val larguraSlot = size.width / n
            val larguraBarra = (larguraSlot * 0.6f).coerceAtMost(64.dp.toPx())
            pontos.forEachIndexed { i, p ->
                val x = i * larguraSlot + (larguraSlot - larguraBarra) / 2
                val hRec = size.height * p.recebido / max
                val hPen = size.height * p.pendente / max
                drawRect(Verde, Offset(x, size.height - hRec), Size(larguraBarra, hRec))
                drawRect(Laranja, Offset(x, size.height - hRec - hPen), Size(larguraBarra, hPen))
            }
        }
        Row(Modifier.fillMaxWidth()) {
            pontos.forEach { p ->
                Text(p.mes.format(DateTimeFormatter.ofPattern("MMM", PT)),
                    Modifier.weight(1f), color = texto,
                    style = MaterialTheme.typography.labelSmall,
                    textAlign = androidx.compose.ui.text.style.TextAlign.Center)
            }
        }
    }
}
