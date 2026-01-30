package cz.kotrzina.keg_scale_mobile

import android.Manifest
import android.annotation.SuppressLint
import android.bluetooth.BluetoothManager
import android.bluetooth.le.AdvertiseCallback
import android.bluetooth.le.AdvertiseData
import android.bluetooth.le.AdvertiseSettings
import android.content.Context
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.os.Build
import android.os.ParcelUuid
import android.util.Log
import androidx.core.content.ContextCompat
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import kotlinx.coroutines.delay
import kotlinx.coroutines.suspendCancellableCoroutine
import java.util.UUID
import kotlin.coroutines.resume

/**
 * WorkManager worker that performs BLE advertising for PanBotka device detection
 * when the app is killed or after phone restart.
 *
 * Advertises for 30 seconds so PanBotka ESP32 can detect the phone.
 * ESP32 uses IRK from bonding to resolve the phone's RPA (Resolvable Private Address).
 */
class PresenceScanWorker(
    private val context: Context,
    params: WorkerParameters
) : CoroutineWorker(context, params) {

    companion object {
        private const val TAG = "PresenceScanWorker"
        const val WORK_NAME = "presence_scan_work"

        // Unique UUID for phone presence advertising (not PanBotka's service UUID)
        private val PHONE_PRESENCE_UUID = UUID.fromString("a1b2c3d4-e5f6-7890-abcd-ef1234567890")

        // SharedPreferences keys - Flutter uses "flutter." prefix
        private const val FLUTTER_PREFS_NAME = "FlutterSharedPreferences"
        private const val KEY_AUTH_TOKEN = "flutter.auth_token"
        private const val KEY_PRESENCE_ENABLED = "flutter.presence_scan_enabled"

        // Advertising duration (30 seconds)
        private const val ADVERTISE_DURATION_MS = 30_000L
    }

    override suspend fun doWork(): Result {
        Log.d(TAG, "PresenceScanWorker started")

        // Check if presence scanning is enabled
        val prefs = getFlutterSharedPreferences()
        val isEnabled = prefs.getBoolean(KEY_PRESENCE_ENABLED, false)
        if (!isEnabled) {
            Log.d(TAG, "Presence scanning is disabled, skipping")
            return Result.success()
        }

        // Check for auth token
        val authToken = prefs.getString(KEY_AUTH_TOKEN, null)
        if (authToken.isNullOrEmpty()) {
            Log.d(TAG, "No auth token, skipping advertising")
            return Result.success()
        }

        // Check Bluetooth permissions
        if (!hasBluetoothPermissions()) {
            Log.w(TAG, "Missing Bluetooth permissions")
            return Result.failure()
        }

        // Get Bluetooth adapter
        val bluetoothManager = context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
        val bluetoothAdapter = bluetoothManager?.adapter
        if (bluetoothAdapter == null || !bluetoothAdapter.isEnabled) {
            Log.w(TAG, "Bluetooth is not available or disabled")
            return Result.retry()
        }

        // Perform BLE advertising
        val success = performBleAdvertising()
        if (success) {
            Log.d(TAG, "Successfully advertised for ${ADVERTISE_DURATION_MS}ms")
        } else {
            Log.w(TAG, "Failed to advertise")
        }

        return Result.success()
    }

    private fun getFlutterSharedPreferences(): SharedPreferences {
        return context.getSharedPreferences(FLUTTER_PREFS_NAME, Context.MODE_PRIVATE)
    }

    private fun hasBluetoothPermissions(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            ContextCompat.checkSelfPermission(context, Manifest.permission.BLUETOOTH_ADVERTISE) == PackageManager.PERMISSION_GRANTED
        } else {
            ContextCompat.checkSelfPermission(context, Manifest.permission.BLUETOOTH) == PackageManager.PERMISSION_GRANTED
        }
    }

    @SuppressLint("MissingPermission")
    private suspend fun performBleAdvertising(): Boolean {
        val bluetoothManager = context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
        val advertiser = bluetoothManager?.adapter?.bluetoothLeAdvertiser

        if (advertiser == null) {
            Log.w(TAG, "BLE advertiser not available")
            return false
        }

        val settings = AdvertiseSettings.Builder()
            .setAdvertiseMode(AdvertiseSettings.ADVERTISE_MODE_BALANCED)
            .setConnectable(false)
            .setTimeout(ADVERTISE_DURATION_MS.toInt())
            .setTxPowerLevel(AdvertiseSettings.ADVERTISE_TX_POWER_MEDIUM)
            .build()

        // ESP32 uses IRK from bonding to identify device via RPA resolution
        // Include service UUID to ensure Android actually broadcasts
        val data = AdvertiseData.Builder()
            .addServiceUuid(ParcelUuid(PHONE_PRESENCE_UUID))
            .setIncludeDeviceName(true)
            .build()

        // Start advertising and wait for callback
        val startResult = startAdvertisingAndWait(advertiser, settings, data)

        if (!startResult.started) {
            return false
        }

        // Advertising started successfully, wait for the duration
        delay(ADVERTISE_DURATION_MS)

        // Stop advertising
        try {
            advertiser.stopAdvertising(startResult.callback)
            Log.d(TAG, "Advertising stopped")
        } catch (e: Exception) {
            Log.w(TAG, "Failed to stop advertising: ${e.message}")
        }

        return true
    }

    private data class AdvertiseStartResult(
        val started: Boolean,
        val callback: AdvertiseCallback
    )

    @SuppressLint("MissingPermission")
    private suspend fun startAdvertisingAndWait(
        advertiser: android.bluetooth.le.BluetoothLeAdvertiser,
        settings: AdvertiseSettings,
        data: AdvertiseData
    ): AdvertiseStartResult {
        return suspendCancellableCoroutine { continuation ->
            val callback = object : AdvertiseCallback() {
                override fun onStartSuccess(settingsInEffect: AdvertiseSettings) {
                    Log.d(TAG, "Advertising started successfully")
                    if (continuation.isActive) {
                        continuation.resume(AdvertiseStartResult(true, this))
                    }
                }

                override fun onStartFailure(errorCode: Int) {
                    Log.e(TAG, "Advertising failed with error code: $errorCode")
                    if (continuation.isActive) {
                        continuation.resume(AdvertiseStartResult(false, this))
                    }
                }
            }

            try {
                advertiser.startAdvertising(settings, data, callback)
            } catch (e: Exception) {
                Log.e(TAG, "Failed to start advertising: ${e.message}")
                if (continuation.isActive) {
                    continuation.resume(AdvertiseStartResult(false, callback))
                }
            }

            continuation.invokeOnCancellation {
                try {
                    advertiser.stopAdvertising(callback)
                } catch (e: Exception) {
                    Log.w(TAG, "Failed to stop advertising on cancellation: ${e.message}")
                }
            }
        }
    }
}
