package com.pfpprinter.pfp_printer

import android.content.Context
import android.graphics.Color
import android.media.AudioAttributes
import android.media.SoundPool
import android.net.Uri
import android.view.View
import androidx.media3.common.MediaItem
import androidx.media3.common.Player
import androidx.media3.common.util.UnstableApi
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.ui.AspectRatioFrameLayout
import androidx.media3.ui.PlayerView
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import java.io.File

@OptIn(UnstableApi::class)
class PfpPrinterMediaBridge(
    private val activity: FlutterActivity,
) : MethodChannel.MethodCallHandler {
    // Exactly one video player/decoder is owned by this Activity.
    private val player: ExoPlayer = ExoPlayer.Builder(activity).build().apply {
        repeatMode = Player.REPEAT_MODE_ONE
        volume = 0f
    }

    // One SoundPool instance is owned by the single audio manager bridge.
    private val soundPool: SoundPool = SoundPool.Builder()
        .setMaxStreams(3)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()

    private val soundIds = mutableMapOf<String, Int>()
    private val readySoundIds = mutableSetOf<Int>()
    private val activeSoundStreams = mutableSetOf<Int>()
    private var channel: MethodChannel? = null

    fun attach(engine: FlutterEngine) {
        engine.platformViewsController.registry.registerViewFactory(
            VIDEO_VIEW_TYPE,
            PfpPrinterVideoViewFactory(player),
        )
        channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL_NAME)
        channel?.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setFileSource" -> setFileSource(call, result)
            "setDebugFixture" -> setDebugFixture(result)
            "pause" -> {
                player.pause()
                result.success(null)
            }
            "resume" -> {
                player.play()
                result.success(null)
            }
            "setVolume" -> {
                val value = call.argument<Number>("volume")?.toFloat()
                if (value == null) {
                    result.error("invalid_volume", "Volume is required.", null)
                } else {
                    // Companion video remains muted by default.
                    player.volume = value.coerceIn(0f, 1f)
                    result.success(null)
                }
            }
            "loadSound" -> loadSound(call, result)
            "playSound" -> playSound(call, result)
            "stopAllSounds" -> {
                activeSoundStreams.forEach(soundPool::stop)
                activeSoundStreams.clear()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun setFileSource(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")?.trim()
        if (path.isNullOrEmpty()) {
            result.error("invalid_path", "A local video path is required.", null)
            return
        }
        val file = File(path)
        if (!file.isFile) {
            result.error("missing_video", "The selected video file does not exist.", null)
            return
        }

        player.volume = 0f
        player.setMediaItem(MediaItem.fromUri(Uri.fromFile(file)))
        player.prepare()
        player.playWhenReady = true
        result.success(null)
    }

    private fun setDebugFixture(result: MethodChannel.Result) {
        try {
            val file = File(activity.cacheDir, "pfp_m2_fixture.mp4")
            activity.assets.open("pfp_m2_fixture.mp4").use { input ->
                file.outputStream().use { output -> input.copyTo(output) }
            }

            player.volume = 0f
            player.setMediaItem(MediaItem.fromUri(Uri.fromFile(file)))
            player.prepare()
            player.playWhenReady = true
            result.success(null)
        } catch (error: Exception) {
            result.error(
                "debug_fixture_unavailable",
                "The debug-only M2 video fixture is not present.",
                error.message,
            )
        }
    }

    private fun loadSound(call: MethodCall, result: MethodChannel.Result) {
        val key = call.argument<String>("key")?.trim()
        val path = call.argument<String>("path")?.trim()
        if (key.isNullOrEmpty() || path.isNullOrEmpty()) {
            result.error("invalid_sound", "A sound key and local path are required.", null)
            return
        }
        if (!File(path).isFile) {
            result.error("missing_sound", "The selected sound file does not exist.", null)
            return
        }

        soundIds.remove(key)?.let { previousId ->
            readySoundIds.remove(previousId)
            soundPool.unload(previousId)
        }
        val soundId = soundPool.load(path, 1)
        if (soundId == 0) {
            result.error("sound_load_failed", "SoundPool rejected this sound file.", null)
            return
        }
        soundIds[key] = soundId
        result.success(true)
    }

    private fun playSound(call: MethodCall, result: MethodChannel.Result) {
        val key = call.argument<String>("key")?.trim()
        val soundId = if (key == null) null else soundIds[key]
        if (soundId == null || soundId !in readySoundIds) {
            result.success(false)
            return
        }
        val streamId = soundPool.play(soundId, 1f, 1f, 1, 0, 1f)
        if (streamId != 0) activeSoundStreams.add(streamId)
        result.success(streamId != 0)
    }

    fun dispose() {
        channel?.setMethodCallHandler(null)
        channel = null
        player.release()
        soundPool.release()
        soundIds.clear()
        readySoundIds.clear()
        activeSoundStreams.clear()
    }

    companion object {
        const val CHANNEL_NAME = "pfp_printer/media"
        const val VIDEO_VIEW_TYPE = "pfp_printer/video_surface"
    }

    init {
        soundPool.setOnLoadCompleteListener { _, sampleId, status ->
            if (status == 0) {
                readySoundIds.add(sampleId)
            } else {
                readySoundIds.remove(sampleId)
            }
        }
    }
}

@OptIn(UnstableApi::class)
private class PfpPrinterVideoViewFactory(
    private val player: ExoPlayer,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView =
        PfpPrinterVideoPlatformView(context, player)
}

@OptIn(UnstableApi::class)
private class PfpPrinterVideoPlatformView(
    context: Context,
    player: ExoPlayer,
) : PlatformView {
    private val playerView = PlayerView(context).apply {
        setBackgroundColor(Color.BLACK)
        useController = false
        resizeMode = AspectRatioFrameLayout.RESIZE_MODE_FIT
        setKeepContentOnPlayerReset(true)
        this.player = player
    }

    override fun getView(): View = playerView

    override fun dispose() {
        // Detach this surface only; the Activity keeps the single player alive.
        playerView.player = null
    }
}
