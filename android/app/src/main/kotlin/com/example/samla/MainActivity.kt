package com.example.samla

import android.content.ComponentName
import android.content.pm.PackageManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val aliasMap = mapOf(
        "pulse" to "AliasPulse",
        "notes" to "AliasNotes",
        "calendar" to "AliasCalendar",
        "utilities" to "AliasUtilities"
    )

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val saved = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
            .getString("flutter.app_icon_key", "pulse") ?: "pulse"
        if (getCurrentAlias() != saved) {
            setAlias(saved)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app_icon_service")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isDisguised" -> {
                        result.success(getCurrentAlias() == "notes")
                    }
                    "setDisguised" -> {
                        val disguised = call.argument<Boolean>("disguised") ?: false
                        setAlias(if (disguised) "notes" else "pulse")
                        result.success(true)
                    }
                    "setAlias" -> {
                        val key = call.argument<String>("key") ?: "pulse"
                        setAlias(key)
                        result.success(true)
                    }
                    "getAlias" -> result.success(getCurrentAlias())
                    else -> result.notImplemented()
                }
            }
    }

    private fun componentFor(key: String): ComponentName? {
        val alias = aliasMap[key] ?: return null
        return ComponentName(this, "$packageName.$alias")
    }

    private fun getCurrentAlias(): String {
        val pm = packageManager
        aliasMap.forEach { (key, _) ->
            val comp = componentFor(key) ?: return@forEach
            if (pm.getComponentEnabledSetting(comp) ==
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED) {
                return key
            }
        }
        return "pulse"
    }

    private fun setAlias(key: String) {
        val target = componentFor(key) ?: return
        val pm = packageManager
        val pkg = packageName

        // 1. Включаем целевой алиас
        pm.setComponentEnabledSetting(
            target,
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
            PackageManager.DONT_KILL_APP
        )

        // 2. Остальные отключаем с задержкой (без broadcast!)
        Handler(Looper.getMainLooper()).postDelayed({
            aliasMap.forEach { (k, alias) ->
                if (k != key) {
                    val comp = ComponentName(pkg, "$pkg.$alias")
                    pm.setComponentEnabledSetting(
                        comp,
                        PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                        PackageManager.DONT_KILL_APP
                    )
                }
            }
        }, 500)
    }
}