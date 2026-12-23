package com.bashar.gifts

import android.content.Intent
import android.net.Uri
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "com.bashar.gifts/whatsapp"
    private val whatsappPkg = "com.whatsapp"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "sendDirectWhatsApp") {
                    val phone = call.argument<String>("phone") ?: ""
                    val message = call.argument<String>("message") ?: ""
                    val imagePaths = call.argument<List<String>>("imagePaths") ?: emptyList()
                    val ok = sendToOfficialWhatsApp(phone, message, imagePaths)
                    result.success(ok)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun isPackageInstalled(pkg: String): Boolean {
        return try {
            packageManager.getPackageInfo(pkg, 0)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun sendToOfficialWhatsApp(phone: String, message: String, imagePaths: List<String>): Boolean {
        if (!isPackageInstalled(whatsappPkg)) {
            return false
        }
        return try {
            val cleanPhone = phone.replace(Regex("[^0-9]"), "")
            val jid = "$cleanPhone@s.whatsapp.net"
            val uris = ArrayList<Uri>()
            for (path in imagePaths) {
                val f = File(path)
                if (f.exists()) {
                    val uri = FileProvider.getUriForFile(this, "$packageName.fileprovider", f)
                    uris.add(uri)
                }
            }

            val intent = if (uris.size > 1) {
                Intent(Intent.ACTION_SEND_MULTIPLE).apply {
                    type = "image/*"
                    putParcelableArrayListExtra(Intent.EXTRA_STREAM, uris)
                    putExtra(Intent.EXTRA_TEXT, message)
                    putExtra("jid", jid)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
            } else if (uris.size == 1) {
                Intent(Intent.ACTION_SEND).apply {
                    type = "image/*"
                    putExtra(Intent.EXTRA_STREAM, uris[0])
                    putExtra(Intent.EXTRA_TEXT, message)
                    putExtra("jid", jid)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
            } else {
                Intent(Intent.ACTION_VIEW).apply {
                    data = Uri.parse("https://api.whatsapp.com/send?phone=$cleanPhone&text=${Uri.encode(message)}")
                }
            }

            intent.setPackage(whatsappPkg)
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }
}
