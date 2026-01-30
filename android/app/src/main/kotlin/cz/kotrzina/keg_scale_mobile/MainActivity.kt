package cz.kotrzina.keg_scale_mobile

import android.annotation.SuppressLint
import android.bluetooth.BluetoothManager
import android.bluetooth.le.AdvertiseCallback
import android.bluetooth.le.AdvertiseData
import android.bluetooth.le.AdvertiseSettings
import android.bluetooth.le.BluetoothLeAdvertiser
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.ParcelUuid
import android.os.PowerManager
import android.provider.Settings
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

class MainActivity : FlutterActivity() {
    companion object {
        private const val TAG = "MainActivity"
        private const val CHANNEL = "cz.kotrzina.keg_scale_mobile/presence"
        private val PHONE_PRESENCE_UUID = UUID.fromString("a1b2c3d4-e5f6-7890-abcd-ef1234567890")
    }

    private var advertiser: BluetoothLeAdvertiser? = null
    private var advertiseCallback: AdvertiseCallback? = null
    private var isAdvertising = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startPersistentScanning" -> {
                    PresenceBootReceiver.enqueuePresenceWork(applicationContext)
                    result.success(true)
                }
                "stopPersistentScanning" -> {
                    PresenceBootReceiver.cancelPresenceWork(applicationContext)
                    result.success(true)
                }
                "startNativeAdvertising" -> {
                    val success = startNativeAdvertising()
                    result.success(success)
                }
                "stopNativeAdvertising" -> {
                    stopNativeAdvertising()
                    result.success(true)
                }
                "isNativeAdvertising" -> {
                    result.success(isAdvertising)
                }
                "isIgnoringBatteryOptimizations" -> {
                    val isIgnoring = isIgnoringBatteryOptimizations()
                    result.success(isIgnoring)
                }
                "requestBatteryOptimizationExemption" -> {
                    requestBatteryOptimizationExemption()
                    result.success(true)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    @SuppressLint("MissingPermission")
    private fun startNativeAdvertising(): Boolean {
        if (isAdvertising) {
            Log.d(TAG, "Already advertising")
            return true
        }

        val bluetoothManager = getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
        advertiser = bluetoothManager?.adapter?.bluetoothLeAdvertiser

        if (advertiser == null) {
            Log.e(TAG, "BLE advertiser not available")
            return false
        }

        val settings = AdvertiseSettings.Builder()
            .setAdvertiseMode(AdvertiseSettings.ADVERTISE_MODE_LOW_LATENCY)
            .setConnectable(true)
            .setTimeout(0) // Advertise indefinitely
            .setTxPowerLevel(AdvertiseSettings.ADVERTISE_TX_POWER_HIGH)
            .build()

        val data = AdvertiseData.Builder()
            .addServiceUuid(ParcelUuid(PHONE_PRESENCE_UUID))
            .setIncludeDeviceName(false)
            .build()

        advertiseCallback = object : AdvertiseCallback() {
            override fun onStartSuccess(settingsInEffect: AdvertiseSettings) {
                Log.d(TAG, "Native advertising started successfully")
                isAdvertising = true
            }

            override fun onStartFailure(errorCode: Int) {
                Log.e(TAG, "Native advertising failed with error code: $errorCode")
                isAdvertising = false
            }
        }

        try {
            advertiser?.startAdvertising(settings, data, advertiseCallback)
            Log.d(TAG, "Started native BLE advertising")
            return true
        } catch (e: Exception) {
            Log.e(TAG, "Failed to start advertising: ${e.message}")
            return false
        }
    }

    @SuppressLint("MissingPermission")
    private fun stopNativeAdvertising() {
        if (!isAdvertising || advertiser == null || advertiseCallback == null) {
            Log.d(TAG, "Not advertising, nothing to stop")
            return
        }

        try {
            advertiser?.stopAdvertising(advertiseCallback)
            Log.d(TAG, "Stopped native BLE advertising")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to stop advertising: ${e.message}")
        }
        isAdvertising = false
        advertiseCallback = null
    }

    override fun onDestroy() {
        stopNativeAdvertising()
        super.onDestroy()
    }

    private fun isIgnoringBatteryOptimizations(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
            return powerManager.isIgnoringBatteryOptimizations(packageName)
        }
        return true // Battery optimization not applicable on older versions
    }

    private fun requestBatteryOptimizationExemption() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                data = Uri.parse("package:$packageName")
            }
            startActivity(intent)
        }
    }
}
