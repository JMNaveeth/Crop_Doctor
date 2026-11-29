package com.example.crop_doctor

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicBoolean

class MainActivity : FlutterActivity() {
    private val locationChannelName = "com.example.crop_doctor/location"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, locationChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isLocationEnabled" -> result.success(isLocationEnabled())
                    "openLocationSettings" -> {
                        openLocationSettings()
                        result.success(true)
                    }
                    "getCurrentLocation" -> fetchCurrentLocation(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun isLocationEnabled(): Boolean {
        val lm = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            lm.isLocationEnabled
        } else {
            @Suppress("DEPRECATION")
            lm.isProviderEnabled(LocationManager.GPS_PROVIDER) ||
                lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
        }
    }

    private fun openLocationSettings() {
        val intent = Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
    }

    private fun hasLocationPermission(): Boolean {
        val fine = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        val coarse = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_COARSE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        return fine || coarse
    }

    @SuppressLint("MissingPermission")
    private fun getFreshestLastKnownLocation(lm: LocationManager): Location? {
        val providers = buildList {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                add(LocationManager.FUSED_PROVIDER)
            }
            add(LocationManager.GPS_PROVIDER)
            add(LocationManager.NETWORK_PROVIDER)
            add(LocationManager.PASSIVE_PROVIDER)
        }
        var best: Location? = null
        for (provider in providers) {
            try {
                if (lm.allProviders.contains(provider)) {
                    val loc = lm.getLastKnownLocation(provider) ?: continue
                    if (best == null || loc.time > best.time) {
                        best = loc
                    }
                }
            } catch (_: Exception) {
                // Ignore provider access issues
            }
        }
        return best
    }

    private fun toResultMap(loc: Location): Map<String, Double> = mapOf(
        "lat" to loc.latitude,
        "lon" to loc.longitude,
        "accuracy" to loc.accuracy.toDouble()
    )

    @SuppressLint("MissingPermission")
    private fun fetchCurrentLocation(result: MethodChannel.Result) {
        if (!hasLocationPermission()) {
            result.error("PERMISSION_DENIED", "Location permission is not granted.", null)
            return
        }
        if (!isLocationEnabled()) {
            result.error("LOCATION_DISABLED", "Location services are turned off.", null)
            return
        }

        val lm = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        val settled = AtomicBoolean(false)
        val mainHandler = Handler(Looper.getMainLooper())
        val cancellationSignal = CancellationSignal()

        val activeProvider = when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                lm.allProviders.contains(LocationManager.FUSED_PROVIDER) -> LocationManager.FUSED_PROVIDER
            lm.isProviderEnabled(LocationManager.GPS_PROVIDER) -> LocationManager.GPS_PROVIDER
            lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER) -> LocationManager.NETWORK_PROVIDER
            else -> null
        }

        if (activeProvider == null) {
            val cached = getFreshestLastKnownLocation(lm)
            if (cached != null) {
                result.success(toResultMap(cached))
            } else {
                result.error("NO_PROVIDER", "No active location provider available.", null)
            }
            return
        }

        val fallbackListener = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                if (settled.compareAndSet(false, true)) {
                    mainHandler.removeCallbacksAndMessages(null)
                    try {
                        lm.removeUpdates(this)
                    } catch (_: Exception) {
                    }
                    result.success(toResultMap(location))
                }
            }

            @Deprecated("Deprecated in Java")
            override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
            override fun onProviderEnabled(provider: String) {}
            override fun onProviderDisabled(provider: String) {}
        }

        // Timeout after 7s and fall back to freshest cached location if any
        mainHandler.postDelayed({
            if (settled.compareAndSet(false, true)) {
                cancellationSignal.cancel()
                try {
                    lm.removeUpdates(fallbackListener)
                } catch (_: Exception) {
                }
                val cached = getFreshestLastKnownLocation(lm)
                if (cached != null) {
                    result.success(toResultMap(cached))
                } else {
                    result.error(
                        "TIMEOUT",
                        "Unable to acquire GPS fix yet. Please move to an open area and try again.",
                        null
                    )
                }
            }
        }, 7000L)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                lm.getCurrentLocation(
                    activeProvider,
                    cancellationSignal,
                    ContextCompat.getMainExecutor(this)
                ) { location ->
                    if (settled.compareAndSet(false, true)) {
                        mainHandler.removeCallbacksAndMessages(null)
                        val resolved = location ?: getFreshestLastKnownLocation(lm)
                        if (resolved != null) {
                            result.success(toResultMap(resolved))
                        } else {
                            result.error("UNAVAILABLE", "Could not determine device location.", null)
                        }
                    }
                }
            } catch (e: Exception) {
                if (settled.compareAndSet(false, true)) {
                    mainHandler.removeCallbacksAndMessages(null)
                    val cached = getFreshestLastKnownLocation(lm)
                    if (cached != null) {
                        result.success(toResultMap(cached))
                    } else {
                        result.error("LOCATION_ERROR", e.message, null)
                    }
                }
            }
        } else {
            val cached = getFreshestLastKnownLocation(lm)
            if (cached != null && (System.currentTimeMillis() - cached.time) < 120_000L) {
                if (settled.compareAndSet(false, true)) {
                    mainHandler.removeCallbacksAndMessages(null)
                    result.success(toResultMap(cached))
                }
                return
            }
            try {
                @Suppress("DEPRECATION")
                lm.requestSingleUpdate(activeProvider, fallbackListener, Looper.getMainLooper())
            } catch (e: Exception) {
                if (settled.compareAndSet(false, true)) {
                    mainHandler.removeCallbacksAndMessages(null)
                    if (cached != null) {
                        result.success(toResultMap(cached))
                    } else {
                        result.error("LOCATION_ERROR", e.message, null)
                    }
                }
            }
        }
    }
}
