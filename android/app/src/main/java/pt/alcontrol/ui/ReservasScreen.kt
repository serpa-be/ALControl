package pt.alcontrol.ui

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import pt.alcontrol.ReservasViewModel
import pt.alcontrol.data.*
import pt.alcontrol.logic.*
import java.time.YearMonth

/** Tab "Reservas": filtro por mês, ordenação, lista, adicionar/editar/eliminar. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ReservasScreen(reservas: List<Reserva>, vm: ReservasViewModel, modifier: Modifier = Modifier) {
    var mes by remember { mutableStateOf<YearMonth?>(null) }
    var ord by remember { mutableStateOf(Ordenacao()) }
    var emEdicao by remember { mutableStateOf<Reserva?>(null) }
    var aCriar by remember { mutableStateOf(false) }
    var paraApagar by remember { mutableStateOf<Reserva?>(null) }

    val lista = remember(reservas, mes, ord) { aplicarFiltro(reservas, mes, ord) }

    Scaffold(
        modifier = modifier,
        topBar = { TopAppBar(title = { Text("Reservas", fontWeight = FontWeight.Bold) }) },
        floatingActionButton = {
            FloatingActionButton(onClick = { aCriar = true }) { Text("+", style = MaterialTheme.typography.headlineMedium) }
        }
    ) { padding ->
        Column(Modifier.padding(padding)) {
            Row(Modifier.padding(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                MesFiltroMenu(reservas, mes) { mes = it }
                OrdenacaoMenu(ord) { ord = it }
            }
            Row(Modifier.fillMaxWidth().padding(horizontal = 20.dp, vertical = 8.dp),
                horizontalArrangement = Arrangement.SpaceBetween) {
                Text("${lista.size} ${if (lista.size == 1) "reserva" else "reservas"}",
                    style = MaterialTheme.typography.labelLarge)
                Text(lista.sumOf { it.pagamento }.eur(), style = MaterialTheme.typography.labelLarge)
            }

            if (lista.isEmpty()) {
                Column(Modifier.fillMaxSize().padding(32.dp), Arrangement.Center, Alignment.CenterHorizontally) {
                    Text(if (reservas.isEmpty()) "Sem reservas" else "Sem reservas neste mês",
                        style = MaterialTheme.typography.titleMedium)
                    Text(if (reservas.isEmpty()) "Toca em + para adicionar a primeira." else "Escolhe outro mês.",
                        style = MaterialTheme.typography.bodyMedium)
                    if (reservas.isEmpty()) {
                        Spacer(Modifier.height(12.dp))
                        OutlinedButton(onClick = { vm.carregarExemplos() }) { Text("Carregar dados de exemplo") }
                    }
                }
            } else {
                LazyColumn(
                    contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 4.dp, bottom = 96.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    items(lista, key = { it.id }) { r ->
                        ReservaCard(r, aoAlternar = { vm.alternarPago(r) }, aoEditar = { emEdicao = r })
                    }
                }
            }
        }
    }

    if (aCriar) ReservaFormDialog(null, { aCriar = false }, { vm.guardar(it); aCriar = false })
    emEdicao?.let { r ->
        ReservaFormDialog(r, { emEdicao = null },
            aoGuardar = { vm.guardar(it); emEdicao = null },
            aoEliminar = { paraApagar = r; emEdicao = null })
    }
    paraApagar?.let { r ->
        AlertDialog(
            onDismissRequest = { paraApagar = null },
            title = { Text("Eliminar esta reserva?") },
            text = { Text("Esta ação não pode ser revertida.") },
            confirmButton = { TextButton(onClick = { vm.eliminar(r); paraApagar = null }) { Text("Eliminar") } },
            dismissButton = { TextButton(onClick = { paraApagar = null }) { Text("Cancelar") } }
        )
    }
}

@Composable
private fun OrdenacaoMenu(ord: Ordenacao, aoMudar: (Ordenacao) -> Unit) {
    var aberto by remember { mutableStateOf(false) }
    Box {
        FilterChip(selected = true, onClick = { aberto = true },
            label = { Text("${ord.campo.rotulo} ${if (ord.crescente) "↑" else "↓"} ▾") })
        DropdownMenu(expanded = aberto, onDismissRequest = { aberto = false }) {
            CampoOrdenacao.entries.forEach { c ->
                DropdownMenuItem(text = { Text("Ordenar por ${c.rotulo}") },
                    onClick = { aoMudar(ord.copy(campo = c)); aberto = false })
            }
            HorizontalDivider()
            listOf(true, false).forEach { cresc ->
                DropdownMenuItem(text = { Text(ord.rotuloDirecao(cresc)) },
                    onClick = { aoMudar(ord.copy(crescente = cresc)); aberto = false })
            }
        }
    }
}

/** Cartão da reserva, com o botão "Pagamento recebido". */
@Composable
private fun ReservaCard(r: Reserva, aoAlternar: () -> Unit, aoEditar: () -> Unit) {
    val verde = MaterialTheme.colorScheme.tertiary
    Cartao(Modifier.clickable(onClick = aoEditar)) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            Text(r.nome, style = MaterialTheme.typography.titleMedium, modifier = Modifier.weight(1f))
            Text(r.pagamento.eur(), style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
        }
        Spacer(Modifier.height(6.dp))
        AssistChip(onClick = {}, label = { Text(if (r.pago) "Pago" else "Por receber") })
        Spacer(Modifier.height(6.dp))
        Text("👥 ${r.numPessoas} ${if (r.numPessoas == 1) "pessoa" else "pessoas"}   🌙 ${r.noites} ${if (r.noites == 1) "noite" else "noites"}",
            style = MaterialTheme.typography.bodyMedium)
        Text("📅 ${r.entradaData.curta()} → ${r.saidaData.curta()}", style = MaterialTheme.typography.bodyMedium)
        if (r.notas.isNotBlank()) {
            Spacer(Modifier.height(4.dp))
            Text("📝 ${r.notas}", style = MaterialTheme.typography.bodySmall, maxLines = 3)
        }
        Spacer(Modifier.height(12.dp))
        Button(
            onClick = aoAlternar,
            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp),
            colors = ButtonDefaults.buttonColors(
                containerColor = if (r.pago) verde else MaterialTheme.colorScheme.secondary)
        ) { Text(if (r.pago) "✓ Pagamento recebido" else "Marcar pagamento recebido") }
    }
}
