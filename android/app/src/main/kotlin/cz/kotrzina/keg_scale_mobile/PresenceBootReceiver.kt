package cz.kotrzina.keg_scale_mobile

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import java.util.concurrent.TimeUnit

/**
 * BroadcastReceiver that re-enqueues the presence scan WorkManager job
 * after device boot or app update.
 */
class PresenceBootReceiver : BroadcastReceiver() {

    companion object {
        private const val TAG = "PresenceBootReceiver"
        private const val FLUTTER_PREFS_NAME = "FlutterSharedPreferences"
        private const val KEY_PRESENCE_ENABLED = "flutter.presence_scan_enabled"
        private const val KEY_AUTH_TOKEN = "flutter.auth_token"

        // Scan interval when app is killed (15 minutes minimum for WorkManager)
        const val WORK_INTERVAL_MINUTES = 15L

        /**
         * Enqueue periodic presence scanning work.
         * Called from Flutter via MethodChannel and from BootReceiver.
         */
        fun enqueuePresenceWork(context: Context) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()

            val workRequest = PeriodicWorkRequestBuilder<PresenceScanWorker>(
                WORK_INTERVAL_MINUTES, TimeUnit.MINUTES
            )
                .setConstraints(constraints)
                .addTag(PresenceScanWorker.WORK_NAME)
                .build()

            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                PresenceScanWorker.WORK_NAME,
                ExistingPeriodicWorkPolicy.UPDATE,
                workRequest
            )

            Log.d(TAG, "Enqueued presence scan work with ${WORK_INTERVAL_MINUTES}min interval")
        }

        /**
         * Cancel the periodic presence scanning work.
         * Called from Flutter via MethodChannel.
         */
        fun cancelPresenceWork(context: Context) {
            WorkManager.getInstance(context).cancelUniqueWork(PresenceScanWorker.WORK_NAME)
            Log.d(TAG, "Cancelled presence scan work")
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        Log.d(TAG, "Received broadcast: $action")

        if (action == Intent.ACTION_BOOT_COMPLETED || action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            // Check if presence scanning was enabled and user is authenticated
            val prefs = context.getSharedPreferences(FLUTTER_PREFS_NAME, Context.MODE_PRIVATE)
            val isEnabled = prefs.getBoolean(KEY_PRESENCE_ENABLED, false)
            val authToken = prefs.getString(KEY_AUTH_TOKEN, null)

            if (isEnabled && !authToken.isNullOrEmpty()) {
                Log.d(TAG, "Re-enqueuing presence scan work after boot/update")
                enqueuePresenceWork(context)
            } else {
                Log.d(TAG, "Presence scanning is disabled or no auth token, not enqueuing work")
            }
        }
    }
}
