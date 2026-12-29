package com.neonpulse.neon_pulse_widgets

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Color
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.BatteryManager
import android.os.Environment
import android.os.StatFs
import kotlin.math.roundToInt

data class HardwareSnapshot(
    val batteryLevel: Int,
    val isCharging: Boolean,
    val ramUsedPct: Int,
    val ramUsedGb: Double,
    val ramTotalGb: Double,
    val storageUsedPct: Int,
    val storageUsedGb: Double,
    val storageTotalGb: Double,
    val networkLabel: String,
    val networkStrengthPct: Int
) {
    fun toMap(): Map<String, Any> = mapOf(
        "batteryLevel" to batteryLevel,
        "isCharging" to isCharging,
        "ramUsedPct" to ramUsedPct,
        "ramUsedGb" to ramUsedGb,
        "ramTotalGb" to ramTotalGb,
        "storageUsedPct" to storageUsedPct,
        "storageUsedGb" to storageUsedGb,
        "storageTotalGb" to storageTotalGb,
        "networkLabel" to networkLabel,
        "networkStrengthPct" to networkStrengthPct
    )
}

object SystemTelemetry {

    fun readSnapshot(context: Context): HardwareSnapshot {
        // Battery
        val batteryIntent = context.registerReceiver(
            null,
            IntentFilter(Intent.ACTION_BATTERY_CHANGED)
        )
        val level = batteryIntent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = batteryIntent?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
        val batteryPct = if (level >= 0 && scale > 0) {
            ((level * 100f) / scale).roundToInt().coerceIn(0, 100)
        } else {
            84
        }
        val status = batteryIntent?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
        val isCharging = status == BatteryManager.BATTERY_STATUS_CHARGING ||
            status == BatteryManager.BATTERY_STATUS_FULL

        // RAM
        val am = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memInfo = ActivityManager.MemoryInfo()
        am.getMemoryInfo(memInfo)
        val totalRamBytes = memInfo.totalMem.coerceAtLeast(1L)
        val usedRamBytes = (totalRamBytes - memInfo.availMem).coerceAtLeast(0L)
        val ramPct = ((usedRamBytes * 100.0) / totalRamBytes).roundToInt().coerceIn(0, 100)
        val ramTotalGb = totalRamBytes / (1024.0 * 1024.0 * 1024.0)
        val ramUsedGb = usedRamBytes / (1024.0 * 1024.0 * 1024.0)

        // Storage
        val statFs = StatFs(Environment.getDataDirectory().path)
        val totalDiskBytes = statFs.totalBytes.coerceAtLeast(1L)
        val usedDiskBytes = (totalDiskBytes - statFs.availableBytes).coerceAtLeast(0L)
        val diskPct = ((usedDiskBytes * 100.0) / totalDiskBytes).roundToInt().coerceIn(0, 100)
        val diskTotalGb = totalDiskBytes / (1024.0 * 1024.0 * 1024.0)
        val diskUsedGb = usedDiskBytes / (1024.0 * 1024.0 * 1024.0)

        // Network
        val cm = context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val activeNetwork = cm.activeNetwork
        val caps = cm.getNetworkCapabilities(activeNetwork)
        val (netLabel, netPct) = when {
            caps == null -> "OFFLINE" to 0
            caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "Wi-Fi" to 92
            caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "5G/LTE" to 78
            caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "ETH" to 100
            else -> "ONLINE" to 70
        }

        return HardwareSnapshot(
            batteryLevel = batteryPct,
            isCharging = isCharging,
            ramUsedPct = ramPct,
            ramUsedGb = ramUsedGb,
            ramTotalGb = ramTotalGb,
            storageUsedPct = diskPct,
            storageUsedGb = diskUsedGb,
            storageTotalGb = diskTotalGb,
            networkLabel = netLabel,
            networkStrengthPct = netPct
        )
    }

    fun backgroundDrawableForTheme(themeKey: String?): Int = when (themeKey) {
        "magenta" -> R.drawable.bg_widget_magenta
        "lime" -> R.drawable.bg_widget_lime
        "amber" -> R.drawable.bg_widget_amber
        else -> R.drawable.bg_widget_cyan
    }

    fun primaryColorForTheme(themeKey: String?): Int = when (themeKey) {
        "magenta" -> Color.parseColor("#FF2A85")
        "lime" -> Color.parseColor("#39FF14")
        "amber" -> Color.parseColor("#FFB800")
        else -> Color.parseColor("#00F0FF")
    }

    fun secondaryColorForTheme(themeKey: String?): Int = when (themeKey) {
        "magenta" -> Color.parseColor("#00F0FF")
        "lime" -> Color.parseColor("#00E5FF")
        "amber" -> Color.parseColor("#FF5E00")
        else -> Color.parseColor("#FF2A85")
    }
}
