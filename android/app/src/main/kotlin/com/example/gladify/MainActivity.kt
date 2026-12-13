package com.example.gladify

import android.media.MediaMetadataRetriever
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        private const val VIDEO_CHANNEL = "com.example.app/video_info"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            VIDEO_CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                "getVideoInfo" -> {

                    val path = call.argument<String>("path")

                    if (path.isNullOrBlank()) {
                        result.success(
                            mapOf(
                                "width" to 0,
                                "height" to 0,
                                "rotation" to 0
                            )
                        )
                        return@setMethodCallHandler
                    }

                    val retriever = MediaMetadataRetriever()

                    try {
                        retriever.setDataSource(path)

                        val width = retriever.extractMetadata(
                            MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH
                        )?.toInt() ?: 0

                        val height = retriever.extractMetadata(
                            MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT
                        )?.toInt() ?: 0

                        val rotation = retriever.extractMetadata(
                            MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION
                        )?.toInt() ?: 0

                        result.success(
                            mapOf(
                                "width" to width,
                                "height" to height,
                                "rotation" to rotation
                            )
                        )

                    } catch (_: Exception) {

                        result.success(
                            mapOf(
                                "width" to 0,
                                "height" to 0,
                                "rotation" to 0
                            )
                        )

                    } finally {
                        retriever.release()
                    }
                }

                else -> result.notImplemented()
            }
        }
    }
}