package com.wortise.ads.flutter.example

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager.PERMISSION_GRANTED
import com.google.android.libraries.ads.mobile.sdk.MobileAds
import com.wortise.ads.identifier.IdentifierManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class SampleChannel(private val activity: Activity, messenger: BinaryMessenger) : MethodCallHandler {

    private val channel = MethodChannel(messenger, CHANNEL_ID)

    private var permissionsResult: Result? = null


    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
    }

    fun onRequestPermissionsResult(requestCode: Int) {
        if (requestCode != PERMISSIONS_REQUEST_CODE) return

        permissionsResult?.success(null)
        permissionsResult = null
    }


    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {

            "getAdvertisingId"   -> getAdvertisingId(result)

            "openAdInspector"    -> openAdInspector(result)

            "requestPermissions" -> requestPermissions(result)

            else                 -> result.notImplemented()
        }
    }


    private fun getAdvertisingId(result: Result) {
        val identifier = IdentifierManager.get(activity)

        val values = mapOf(
            "detail" to "Type: ${identifier?.type?.name ?: "n/a"}",
            "id"     to identifier?.id
        )

        result.success(values)
    }

    private fun openAdInspector(result: Result) {
        if (!MobileAds.isInitialized) {
            result.error("AD_INSPECTOR", "Google Mobile Ads is not initialized", null)
            return
        }

        MobileAds.openAdInspector { error ->
            activity.runOnUiThread {
                if (error != null) {
                    result.error("AD_INSPECTOR", error.message, null)
                } else {
                    result.success(null)
                }
            }
        }
    }

    private fun requestPermissions(result: Result) {
        val isGranted = PERMISSIONS.all { activity.checkSelfPermission(it) == PERMISSION_GRANTED }

        if (isGranted || permissionsResult != null) {
            result.success(null)
            return
        }

        permissionsResult = result

        activity.requestPermissions(PERMISSIONS, PERMISSIONS_REQUEST_CODE)
    }


    companion object {

        private const val CHANNEL_ID = "wortise_example"

        private val PERMISSIONS = arrayOf(
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.ACCESS_COARSE_LOCATION
        )

        private const val PERMISSIONS_REQUEST_CODE = 1
    }
}
