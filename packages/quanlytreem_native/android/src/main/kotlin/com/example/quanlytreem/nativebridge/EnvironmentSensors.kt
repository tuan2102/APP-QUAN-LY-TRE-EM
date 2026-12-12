package com.example.quanlytreem.nativebridge

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Handler
import android.os.Looper

/**
 * Bảo vệ mắt (Nhóm 1): đọc nhanh 2 cảm biến KHÔNG cần quyền, rồi tắt ngay.
 * - Ánh sáng môi trường (TYPE_LIGHT, lux): nhắc "phòng quá tối".
 * - Trọng lực (TYPE_GRAVITY, dự phòng TYPE_ACCELEROMETER, m/s²): máy đang nghiêng thế nào,
 *   kết hợp góc đầu để biết trẻ cúi đầu quá lâu hay đang nằm dùng máy.
 *
 * Trục của máy: x sang phải, y lên phía trên màn hình, z hướng ra khỏi màn hình (về phía mặt trẻ).
 * Máy đứng yên thì vector đo được chỉ lên trời.
 */
object EnvironmentSensors {

    /** Lấy trung bình vài mẫu trọng lực cho đỡ rung tay. */
    private const val GRAVITY_SAMPLES = 5

    /**
     * Trả về Map{lux: Double?, gravityX: Double?, gravityY: Double?, gravityZ: Double?} qua [reply]
     * (luôn gọi trên luồng chính, đúng 1 lần). Giá trị null = máy không có cảm biến hoặc quá [timeoutMs].
     */
    fun read(context: Context, timeoutMs: Long, reply: (Map<String, Any?>) -> Unit) {
        val manager = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        if (manager == null) {
            reply(emptyResult())
            return
        }
        val light = manager.getDefaultSensor(Sensor.TYPE_LIGHT)
        val gravity = manager.getDefaultSensor(Sensor.TYPE_GRAVITY)
            ?: manager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        if (light == null && gravity == null) {
            reply(emptyResult())
            return
        }

        val handler = Handler(Looper.getMainLooper())
        var lux: Double? = null
        val sum = DoubleArray(3)
        var gravityCount = 0
        var finished = false

        lateinit var listener: SensorEventListener
        val finish = Runnable {
            if (finished) return@Runnable
            finished = true
            manager.unregisterListener(listener)
            reply(
                mapOf(
                    "lux" to lux,
                    "gravityX" to if (gravityCount > 0) sum[0] / gravityCount else null,
                    "gravityY" to if (gravityCount > 0) sum[1] / gravityCount else null,
                    "gravityZ" to if (gravityCount > 0) sum[2] / gravityCount else null,
                ),
            )
        }

        listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                if (finished) return
                when (event.sensor.type) {
                    Sensor.TYPE_LIGHT -> lux = event.values[0].toDouble()
                    else -> if (gravityCount < GRAVITY_SAMPLES) {
                        sum[0] += event.values[0]
                        sum[1] += event.values[1]
                        sum[2] += event.values[2]
                        gravityCount++
                    }
                }
                val lightDone = light == null || lux != null
                val gravityDone = gravity == null || gravityCount >= GRAVITY_SAMPLES
                if (lightDone && gravityDone) {
                    handler.removeCallbacks(finish)
                    handler.post(finish)
                }
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
        }

        light?.let { manager.registerListener(listener, it, SensorManager.SENSOR_DELAY_NORMAL, handler) }
        gravity?.let { manager.registerListener(listener, it, SensorManager.SENSOR_DELAY_UI, handler) }
        handler.postDelayed(finish, timeoutMs)
    }

    private fun emptyResult(): Map<String, Any?> =
        mapOf("lux" to null, "gravityX" to null, "gravityY" to null, "gravityZ" to null)
}
