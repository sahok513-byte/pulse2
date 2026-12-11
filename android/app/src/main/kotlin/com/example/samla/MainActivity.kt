package com.example.samla

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app_icon_service")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isDisguised" -> result.success(isDisguised())
                    "setDisguised" -> {
                        val disguised = call.argument<Boolean>("disguised") ?: false
                        setDisguised(disguised)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun pulseAlias() = ComponentName(this, "$packageName.AliasPulse")
    private fun notesAlias() = ComponentName(this, "$packageName.AliasNotes")

    private fun isDisguised(): Boolean =
        packageManager.getComponentEnabledSetting(notesAlias()) ==
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED

    private fun setDisguised(disguised: Boolean) {
        val enable = if (disguised) notesAlias() else pulseAlias()
        val disable = if (disguised) pulseAlias() else notesAlias()
        packageManager.setComponentEnabledSetting(
            enable,
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
            PackageManager.DONT_KILL_APP
        )
        packageManager.setComponentEnabledSetting(
            disable,
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
            PackageManager.DONT_KILL_APP
        )
    }
}