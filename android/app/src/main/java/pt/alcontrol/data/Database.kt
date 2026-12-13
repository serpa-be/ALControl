package pt.alcontrol.data

import android.content.Context
import androidx.room.Dao
import androidx.room.Database
import androidx.room.Delete
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Room
import androidx.room.RoomDatabase
import androidx.room.Update
import kotlinx.coroutines.flow.Flow

@Dao
interface ReservaDao {
    @Query("SELECT * FROM reservas")
    fun todas(): Flow<List<Reserva>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun inserir(reserva: Reserva): Long

    @Insert
    suspend fun inserirVarias(reservas: List<Reserva>)

    @Update
    suspend fun atualizar(reserva: Reserva)

    @Delete
    suspend fun eliminar(reserva: Reserva)

    @Query("UPDATE reservas SET pago = :pago WHERE id = :id")
    suspend fun definirPago(id: Long, pago: Boolean)

    @Query("SELECT COUNT(*) FROM reservas")
    suspend fun contar(): Int
}

@Database(entities = [Reserva::class], version = 1, exportSchema = false)
abstract class AppDatabase : RoomDatabase() {
    abstract fun dao(): ReservaDao

    companion object {
        @Volatile private var instancia: AppDatabase? = null

        fun obter(contexto: Context): AppDatabase =
            instancia ?: synchronized(this) {
                instancia ?: Room.databaseBuilder(
                    contexto.applicationContext, AppDatabase::class.java, "alcontrol.db"
                ).build().also { instancia = it }
            }
    }
}
