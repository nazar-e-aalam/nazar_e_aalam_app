package com.fazilshah.nazareaalam

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

object CertificateChannel {
    @Suppress("DEPRECATION")
    fun install(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, "nazar/device_certificate").setMethodCallHandler { call, result ->
            if (call.method != "sha256") {
                result.notImplemented()
            } else {
                try {
                    val pm = context.packageManager
                    val signatures = if (Build.VERSION.SDK_INT >= 28) {
                        pm.getPackageInfo(context.packageName, PackageManager.GET_SIGNING_CERTIFICATES)
                            .signingInfo?.apkContentsSigners.orEmpty()
                    } else {
                        pm.getPackageInfo(context.packageName, PackageManager.GET_SIGNATURES)
                            .signatures.orEmpty()
                    }
                    result.success(signatures.map { signature ->
                        MessageDigest.getInstance("SHA-256").digest(signature.toByteArray())
                            .joinToString("") { "%02X".format(it.toInt() and 0xff) }
                    })
                } catch (e: Exception) {
                    result.error("certificate_unavailable", "Unable to read signing certificate", null)
                }
            }
        }
    }
}
