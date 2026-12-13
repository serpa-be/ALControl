package pt.alcontrol.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import pt.alcontrol.data.Reserva
import pt.alcontrol.data.entradaData
import pt.alcontrol.data.noites
import pt.alcontrol.data.saidaData
import pt.alcontrol.logic.PT
import pt.alcontrol.logic.eur
import pt.alcontrol.logic.titulo
import java.time.DayOfWeek
import java.time.LocalDate
import java.time.YearMonth
import java.time.format.DateTimeFormatter
import java.time.format.TextStyle
import java.time.temporal.WeekFields

private val CalVerde = Color(0xFF34C759)
private val CalLaranja = Color(0xFFFF9500)

private enum class TipoSegmento { ENTRADA, NOITE_CHEIA, SAIDA }
private data class Segmento(val tipo: TipoSegmento, val pago: Boolean)

/**
 * Tab "Calendário": grelha do mês com a ocupação (verde = pago, laranja = por pagar),
 * entradas/saídas em meia célula, e o detalhe do dia selecionado.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CalendarioScreen(reservas: List<Reserva>, modifier: Modifier = Modifier) {
    var mes by remember { mutableStateOf(YearMonth.now()) }
    var diaSel by remember { mutableStateOf(LocalDate.now()) }
    val primeiroDia = remember { WeekFields.of(PT).firstDayOfWeek }

    Scaffold(
        modifier = modifier,
        topBar = {
            TopAppBar(
                title = { Text("Calendário", fontWeight = FontWeight.Bold) },
                actions = {
                    TextButton(onClick = { mes = YearMonth.now(); diaSel = LocalDate.now() }) { Text("Hoje") }
                }
            )
        }
    ) { padding ->
        Column(
            Modifier.padding(padding).verticalScroll(rememberScrollState()).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(18.dp)
        ) {
            CabecalhoMes(mes, aoAnterior = { mes = mes.minusMonths(1) }, aoSeguinte = { mes = mes.plusMonths(1) })
            DiasDaSemana(primeiroDia)
            GrelhaMes(
                mes = mes, primeiroDia = primeiroDia, reservas = reservas, diaSel = diaSel,
                aoEscolher = { diaSel = it },
                aoDeslizar = { delta -> mes = mes.plusMonths(delta.toLong()) }
            )
            DetalheDia(diaSel, reservas)
        }
    }
}

// ---------- Cabeçalho e dias da semana ----------

@Composable
private fun CabecalhoMes(mes: YearMonth, aoAnterior: () -> Unit, aoSeguinte: () -> Unit) {
    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        TextButton(onClick = aoAnterior) { Text("‹", style = MaterialTheme.typography.headlineMedium) }
        Text(
            mes.titulo(),
            modifier = Modifier.weight(1f),
            textAlign = TextAlign.Center,
            style = MaterialTheme.typography.titleLarge,
            fontWeight = FontWeight.SemiBold
        )
        TextButton(onClick = aoSeguinte) { Text("›", style = MaterialTheme.typography.headlineMedium) }
    }
}

@Composable
private fun DiasDaSemana(primeiroDia: DayOfWeek) {
    Row(Modifier.fillMaxWidth()) {
        for (i in 0 until 7) {
            Text(
                primeiroDia.plus(i.toLong()).getDisplayName(TextStyle.NARROW, PT).uppercase(),
                modifier = Modifier.weight(1f),
                textAlign = TextAlign.Center,
                style = MaterialTheme.typography.labelMedium,
                fontWeight = FontWeight.SemiBold,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}

// ---------- Grelha do mês ----------

/** Dias do mês alinhados por semana; `null` = célula vazia. */
private fun diasDoMes(mes: YearMonth, primeiroDia: DayOfWeek): List<LocalDate?> {
    val offset = (mes.atDay(1).dayOfWeek.value - primeiroDia.value + 7) % 7
    val lista = MutableList<LocalDate?>(offset) { null }
    for (d in 1..mes.lengthOfMonth()) lista.add(mes.atDay(d))
    while (lista.size % 7 != 0) lista.add(null)
    return lista
}

private fun segmentosNo(reservas: List<Reserva>, dia: LocalDate): List<Segmento> =
    reservas.mapNotNull { r ->
        val e = r.entradaData
        val s = r.saidaData
        if (!e.isBefore(s)) return@mapNotNull null
        when {
            dia == e -> Segmento(TipoSegmento.ENTRADA, r.pago)
            dia == s -> Segmento(TipoSegmento.SAIDA, r.pago)
            dia.isAfter(e) && dia.isBefore(s) -> Segmento(TipoSegmento.NOITE_CHEIA, r.pago)
            else -> null
        }
    }

@Composable
private fun GrelhaMes(
    mes: YearMonth,
    primeiroDia: DayOfWeek,
    reservas: List<Reserva>,
    diaSel: LocalDate,
    aoEscolher: (LocalDate) -> Unit,
    aoDeslizar: (Int) -> Unit
) {
    val dias = remember(mes, primeiroDia) { diasDoMes(mes, primeiroDia) }
    val hoje = LocalDate.now()

    Surface(
        color = MaterialTheme.colorScheme.surfaceContainer,
        shape = RoundedCornerShape(16.dp),
        modifier = Modifier.fillMaxWidth()
    ) {
        Column(
            Modifier
                .padding(vertical = 6.dp)
                // Deslizar para os lados muda de mês.
                .pointerInput(mes) {
                    var total = 0f
                    detectHorizontalDragGestures(
                        onDragStart = { total = 0f },
                        onDragEnd = {
                            if (total < -100f) aoDeslizar(1) else if (total > 100f) aoDeslizar(-1)
                        },
                        onHorizontalDrag = { _, dx -> total += dx }
                    )
                },
            verticalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            dias.chunked(7).forEach { semana ->
                Row(Modifier.fillMaxWidth()) {
                    semana.forEach { dia ->
                        Box(Modifier.weight(1f).height(50.dp)) {
                            if (dia != null) {
                                CelulaDia(
                                    dia = dia,
                                    selecionado = dia == diaSel,
                                    ehHoje = dia == hoje,
                                    segmentos = segmentosNo(reservas, dia),
                                    aoClicar = { aoEscolher(dia) }
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun CelulaDia(
    dia: LocalDate,
    selecionado: Boolean,
    ehHoje: Boolean,
    segmentos: List<Segmento>,
    aoClicar: () -> Unit
) {
    val corNumero = when {
        segmentos.isEmpty() -> MaterialTheme.colorScheme.onSurface
        segmentos.first().pago -> CalVerde
        else -> CalLaranja
    }
    Box(Modifier.fillMaxSize().clickable(onClick = aoClicar)) {
        // Barras de ocupação (até 2 reservas no mesmo dia, ex.: saída + entrada)
        Column(
            Modifier.align(Alignment.Center).padding(horizontal = 1.dp),
            verticalArrangement = Arrangement.spacedBy(3.dp)
        ) {
            segmentos.take(2).forEach { seg ->
                BarraSegmento(seg, Modifier.fillMaxWidth().height(if (segmentos.size > 1) 14.dp else 28.dp))
            }
        }

        if (selecionado) {
            Box(
                Modifier.fillMaxSize().padding(2.dp)
                    .border(2.dp, MaterialTheme.colorScheme.onSurface, RoundedCornerShape(10.dp))
            )
        }

        Column(Modifier.align(Alignment.Center), horizontalAlignment = Alignment.CenterHorizontally) {
            Text(
                dia.dayOfMonth.toString(),
                style = MaterialTheme.typography.titleSmall,
                fontWeight = if (selecionado || ehHoje) FontWeight.Bold else FontWeight.Medium,
                color = corNumero
            )
            if (ehHoje) {
                Box(Modifier.padding(top = 1.dp).size(4.dp).clip(CircleShape)
                    .background(MaterialTheme.colorScheme.onSurface))
            }
        }
    }
}

/** Entrada = metade direita; saída = metade esquerda; noite cheia = célula toda. */
@Composable
private fun BarraSegmento(seg: Segmento, modifier: Modifier) {
    val base = if (seg.pago) CalVerde else CalLaranja
    val forma = RoundedCornerShape(6.dp)
    Row(modifier) {
        if (seg.tipo == TipoSegmento.ENTRADA) Spacer(Modifier.weight(0.45f))
        Box(
            Modifier
                .weight(if (seg.tipo == TipoSegmento.NOITE_CHEIA) 1f else 0.55f)
                .fillMaxHeight()
                .clip(forma)
                .background(base.copy(alpha = 0.28f))
                .border(0.75.dp, base.copy(alpha = 0.5f), forma)
        )
        if (seg.tipo == TipoSegmento.SAIDA) Spacer(Modifier.weight(0.45f))
    }
}

// ---------- Detalhe do dia ----------

@Composable
private fun DetalheDia(dia: LocalDate, reservas: List<Reserva>) {
    val doDia = remember(dia, reservas) {
        reservas
            .filter { !dia.isBefore(it.entradaData) && !dia.isAfter(it.saidaData) }
            .sortedBy { it.entrada }
    }
    val totalDia = doDia.sumOf { it.pagamento }
    val titulo = dia.format(DateTimeFormatter.ofPattern("EEEE, d 'de' MMMM", PT))
        .replaceFirstChar { it.uppercase() }

    Cartao {
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.Top) {
            Column(Modifier.weight(1f)) {
                Text(titulo, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                Text(
                    if (doDia.isEmpty()) "Dia disponível"
                    else "${doDia.size} ${if (doDia.size == 1) "reserva" else "reservas"}",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
            if (doDia.isNotEmpty()) {
                Text(totalDia.eur(), style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
            }
        }
        Spacer(Modifier.height(12.dp))

        if (doDia.isEmpty()) {
            Column(Modifier.fillMaxWidth().padding(vertical = 12.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                Text("Dia livre", style = MaterialTheme.typography.titleMedium)
                Text(
                    "Não existem entradas, estadias ou saídas neste dia.",
                    style = MaterialTheme.typography.bodySmall,
                    textAlign = TextAlign.Center,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        } else {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                doDia.forEach { LinhaReservaCalendario(it, dia) }
            }
        }
    }
}

/** Linha de reserva (só visualização). */
@Composable
private fun LinhaReservaCalendario(r: Reserva, dia: LocalDate) {
    val movimento = when {
        r.entradaData == dia -> "Check-in"
        r.saidaData == dia -> "Check-out"
        else -> null
    }
    Surface(
        color = MaterialTheme.colorScheme.surfaceContainerHighest,
        shape = RoundedCornerShape(12.dp),
        modifier = Modifier.fillMaxWidth()
    ) {
        Column(Modifier.padding(12.dp)) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.Top) {
                Column(Modifier.weight(1f)) {
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text(r.nome, style = MaterialTheme.typography.bodyLarge, fontWeight = FontWeight.SemiBold,
                            modifier = Modifier.weight(1f, fill = false))
                        if (movimento != null) {
                            val cor = if (movimento == "Check-in") CalVerde else CalLaranja
                            Surface(color = cor.copy(alpha = 0.15f), shape = CircleShape) {
                                Text(movimento, color = cor, style = MaterialTheme.typography.labelSmall,
                                    fontWeight = FontWeight.SemiBold,
                                    modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp))
                            }
                        }
                    }
                    Text(
                        "${r.numPessoas} ${if (r.numPessoas == 1) "pessoa" else "pessoas"} • " +
                            "${r.noites} ${if (r.noites == 1) "noite" else "noites"}",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
                Column(horizontalAlignment = Alignment.End) {
                    Text(r.pagamento.eur(), style = MaterialTheme.typography.bodyLarge, fontWeight = FontWeight.SemiBold)
                    Text(
                        if (r.pago) "✓ Pago" else "⏳ Por pagar",
                        style = MaterialTheme.typography.labelMedium,
                        color = if (r.pago) CalVerde else CalLaranja
                    )
                }
            }
            if (r.notas.isNotBlank()) {
                Spacer(Modifier.height(6.dp))
                Text(r.notas, style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
    }
}
