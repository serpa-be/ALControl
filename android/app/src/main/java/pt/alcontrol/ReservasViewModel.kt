package pt.alcontrol

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import pt.alcontrol.data.AppDatabase
import pt.alcontrol.data.Reserva
import pt.alcontrol.data.SeedData

/** Liga a base de dados (Room) à UI. A lista atualiza-se sozinha via Flow. */
class ReservasViewModel(app: Application) : AndroidViewModel(app) {
    private val dao = AppDatabase.obter(app).dao()

    val reservas = dao.todas().stateIn(viewModelScope, SharingStarted.WhileSubscribed(5000), emptyList())

    init {
        // Seed só no primeiro arranque (base de dados vazia).
        viewModelScope.launch {
            val prefs = app.getSharedPreferences("alcontrol", 0)
            if (SeedData.CARREGAR_NO_PRIMEIRO_ARRANQUE && !prefs.getBoolean("seed_feito", false)) {
                if (dao.contar() == 0) dao.inserirVarias(SeedData.amostras())
                prefs.edit().putBoolean("seed_feito", true).apply()
            }
        }
    }

    fun guardar(r: Reserva) = viewModelScope.launch { if (r.id == 0L) dao.inserir(r) else dao.atualizar(r) }
    fun eliminar(r: Reserva) = viewModelScope.launch { dao.eliminar(r) }
    fun alternarPago(r: Reserva) = viewModelScope.launch { dao.definirPago(r.id, !r.pago) }
    fun carregarExemplos() = viewModelScope.launch { dao.inserirVarias(SeedData.amostras()) }
}
