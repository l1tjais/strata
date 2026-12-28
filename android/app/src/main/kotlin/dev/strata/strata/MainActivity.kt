package dev.strata.strata

import android.app.AppOpsManager
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.Calendar

class MainActivity : FlutterActivity() {
    companion object {
        private const val UPDATER_CHANNEL = "dev.strata.strata/updater"
        private const val SCREEN_TIME_CHANNEL = "dev.strata.strata/screen_time"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canInstallPackages" -> {
                        val canInstall = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            packageManager.canRequestPackageInstalls()
                        } else {
                            true
                        }
                        result.success(canInstall)
                    }

                    "openInstallPermissionSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:$packageName")
                            ).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                        }
                        result.success(true)
                    }

                    "installApk" -> {
                        val apkPath = call.argument<String>("path")
                        if (apkPath.isNullOrBlank()) {
                            result.error("INVALID_PATH", "APK path is required.", null)
                            return@setMethodCallHandler
                        }
                        val apkFile = File(apkPath)
                        if (!apkFile.exists()) {
                            result.error("FILE_NOT_FOUND", "APK file not found: $apkPath", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val apkUri = FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                apkFile
                            )
                            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(apkUri, "application/vnd.android.package-archive")
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(installIntent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("INSTALL_FAILED", e.message, null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SCREEN_TIME_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasUsageAccess" -> result.success(hasUsageAccessPermission())

                    "openUsageAccessSettings" -> {
                        try {
                            val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SETTINGS_ERROR", e.message, null)
                        }
                    }

                    "getUsageSummary" -> {
                        if (!hasUsageAccessPermission()) {
                            result.success(mapOf("hasPermission" to false))
                            return@setMethodCallHandler
                        }
                        try {
                            result.success(queryUsageSummary())
                        } catch (e: Exception) {
                            result.error("USAGE_ERROR", e.message, null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun hasUsageAccessPermission(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as? AppOpsManager ?: return false
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun queryUsageSummary(): Map<String, Any> {
        val usageStatsManager =
            getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager

        val now = System.currentTimeMillis()
        val dailyMinutes7d = mutableListOf<Int>()
        val todayPerPackageMs = mutableMapOf<String, Long>()

        val shortFormKeywords = listOf(
            "musically",
            "trill",
            "tiktok",
            "instagram",
            "youtube",
            "reddit",
            "twitter",
            "katana"
        )

        fun isIgnoredPackage(pkg: String): Boolean {
            val lower = pkg.lowercase()
            return pkg == packageName ||
                lower == "android" ||
                lower.contains("systemui") ||
                lower.contains("launcher") ||
                lower.contains("inputmethod") ||
                lower.contains("nexuslauncher")
        }

        for (daysAgo in 6 downTo 0) {
            val startCal = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, -daysAgo)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val startMs = startCal.timeInMillis
            val endMs = if (daysAgo == 0) {
                now
            } else {
                startMs + 24L * 60L * 60L * 1000L - 1L
            }

            val stats = usageStatsManager.queryUsageStats(
                UsageStatsManager.INTERVAL_DAILY,
                startMs,
                endMs
            ) ?: emptyList()

            var dayTotalMs = 0L
            for (item in stats) {
                val pkg = item.packageName ?: continue
                if (isIgnoredPackage(pkg)) continue
                val fgMs = item.totalTimeInForeground
                if (fgMs <= 0L) continue
                dayTotalMs += fgMs
                if (daysAgo == 0) {
                    todayPerPackageMs[pkg] = (todayPerPackageMs[pkg] ?: 0L) + fgMs
                }
            }
            dailyMinutes7d.add((dayTotalMs / 60_000L).toInt())
        }

        val todayMinutes = dailyMinutes7d.lastOrNull() ?: 0
        var shortFormMs = 0L
        for ((pkg, ms) in todayPerPackageMs) {
            val lower = pkg.lowercase()
            if (shortFormKeywords.any { lower.contains(it) }) {
                shortFormMs += ms
            }
        }

        val topApps = todayPerPackageMs.entries
            .sortedByDescending { it.value }
            .take(5)
            .map { (pkg, ms) ->
                val label = resolveAppName(pkg)
                mapOf(
                    "packageName" to pkg,
                    "appName" to label,
                    "minutes" to (ms / 60_000L).toInt()
                )
            }
            .filter { (it["minutes"] as Int) > 0 }

        return mapOf(
            "hasPermission" to true,
            "todayMinutes" to todayMinutes,
            "shortFormMinutes" to (shortFormMs / 60_000L).toInt(),
            "dailyMinutes7d" to dailyMinutes7d,
            "topApps" to topApps
        )
    }

    private fun resolveAppName(pkg: String): String {
        return try {
            val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getApplicationInfo(pkg, PackageManager.ApplicationInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                packageManager.getApplicationInfo(pkg, 0)
            }
            packageManager.getApplicationLabel(info).toString()
        } catch (_: Exception) {
            pkg.substringAfterLast('.').replaceFirstChar { it.uppercase() }
        }
    }
}
