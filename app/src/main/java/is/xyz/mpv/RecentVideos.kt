package `is`.xyz.mpv

import android.content.Context
import android.net.Uri
import android.preference.PreferenceManager
import android.provider.OpenableColumns
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

/**
 * Remembers the most recently started videos (newest first), shown on the start screen.
 */
object RecentVideos {
    private const val KEY = "recent_videos"
    private const val MAX = 30

    /** Per-video choices that are restored when the video is opened again. */
    data class VideoSettings(
        val aid: Int, val sid: Int, val subDelay: Double, val audioDelay: Double,
        val panscan: Double, val keepAspect: String, val aspect: String,
        val subs: List<String> = emptyList()
    )

    data class Entry(
        val path: String, val name: String, val pos: Int = 0, val dur: Int = 0,
        val settings: VideoSettings? = null,
        /** Real file behind a content:// address; that address may stop working, the file does not. */
        val file: String? = null
    )

    fun load(context: Context): List<Entry> {
        val prefs = PreferenceManager.getDefaultSharedPreferences(context)
        val raw = prefs.getString(KEY, null) ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            (0 until arr.length()).map {
                val o = arr.getJSONObject(it)
                Entry(
                    o.getString("p"), o.getString("n"), o.optInt("t", 0), o.optInt("d", 0),
                    o.optJSONObject("v")?.let { v ->
                        VideoSettings(
                            v.optInt("a", -1), v.optInt("s", -1), v.optDouble("sd", 0.0),
                            v.optDouble("ad", 0.0), v.optDouble("pz", 0.0),
                            v.optString("ka", "yes"), v.optString("va", "-1"),
                            v.optJSONArray("x")?.let { a -> (0 until a.length()).map { i -> a.getString(i) } } ?: emptyList()
                        )
                    },
                    o.optString("f", "").ifEmpty { null }
                )
            }
        } catch (e: Exception) {
            emptyList()
        }
    }

    private fun save(context: Context, list: List<Entry>) {
        val arr = JSONArray()
        for (e in list)
        {
            val o = JSONObject().put("p", e.path).put("n", e.name).put("t", e.pos).put("d", e.dur)
            e.file?.let { o.put("f", it) }
            e.settings?.let { v ->
                o.put("v", JSONObject().put("a", v.aid).put("s", v.sid).put("sd", v.subDelay)
                    .put("ad", v.audioDelay).put("pz", v.panscan).put("ka", v.keepAspect).put("va", v.aspect)
                    .put("x", JSONArray(v.subs)))
            }
            arr.put(o)
        }
        PreferenceManager.getDefaultSharedPreferences(context).edit()
            .putString(KEY, arr.toString()).apply()
    }

    fun add(context: Context, path: String) {
        val old = load(context)
        val prev = old.firstOrNull { it.path == path }
        val entry = prev ?: Entry(path, displayName(context, path))
        val list = old.filter { it.path != path }.toMutableList()
        list.add(0, entry)
        save(context, list.take(MAX))
    }

    /** Remembers how far the video got, for the progress shown in the list. */
    fun updateProgress(context: Context, path: String, pos: Int, dur: Int, settings: VideoSettings? = null) {
        if (dur <= 0)
            return
        val list = load(context)
        if (list.none { it.path == path })
            return
        val finished = pos >= dur - 15
        save(context, list.map {
            if (it.path == path)
                it.copy(pos = if (finished) dur else pos, dur = dur, settings = settings ?: it.settings)
            else
                it
        })
    }

    fun setFile(context: Context, path: String, file: String) {
        save(context, load(context).map { if (it.path == path) it.copy(file = file) else it })
    }

    /** False only when the video is known to be gone (deleted or moved); unknown counts as present. */
    fun exists(context: Context, path: String): Boolean {
        return try {
            when {
                path.startsWith("content://") -> {
                    context.contentResolver.openFileDescriptor(Uri.parse(path), "r")?.close()
                    true
                }
                path.startsWith("file://") -> File(Uri.parse(path).path ?: return true).exists()
                path.startsWith("/") -> File(path).exists()
                else -> true // network streams, playlists
            }
        } catch (e: java.io.FileNotFoundException) {
            false
        } catch (e: Exception) {
            true // for example no permission any more: cannot tell
        }
    }

    /** Drops entries whose video was deleted, with their pictures. */
    fun prune(context: Context) {
        val list = load(context)
        // a file's absence only means something if we are allowed to look at it
        val kept = list.filter {
            val file = it.file
            if (file != null && canReadStorage(context)) File(file).exists()
            else exists(context, it.path)
        }
        if (kept.size == list.size)
            return
        list.filter { it !in kept }.forEach { thumbFile(context, it.path).delete() }
        save(context, kept)
    }

    val storagePermission: String =
        if (android.os.Build.VERSION.SDK_INT >= 33) "android.permission.READ_MEDIA_VIDEO"
        else "android.permission.READ_EXTERNAL_STORAGE"

    fun canReadStorage(context: Context) =
        androidx.core.content.ContextCompat.checkSelfPermission(context, storagePermission) ==
            android.content.pm.PackageManager.PERMISSION_GRANTED

    fun thumbFile(context: Context, path: String): File =
        File(File(context.cacheDir, "thumbs"), Integer.toHexString(path.hashCode()) + ".jpg")

    fun remove(context: Context, path: String) {
        thumbFile(context, path).delete()
        save(context, load(context).filter { it.path != path })
    }

    fun displayName(context: Context, path: String): String {
        if (path.startsWith("memory://")) {
            val items = path.lines().drop(1).filter { it.isNotEmpty() }
            val first = items.firstOrNull() ?: return path
            return "${shortName(context, first)} (+${items.size - 1})"
        }
        return shortName(context, path)
    }

    private fun shortName(context: Context, path: String): String {
        if (path.startsWith("content://")) {
            try {
                context.contentResolver.query(
                    Uri.parse(path), arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null
                )?.use { c ->
                    if (c.moveToFirst()) {
                        val name = c.getString(0)
                        if (!name.isNullOrEmpty())
                            return name
                    }
                }
            } catch (e: Exception) {
                // fall through to the generic handling
            }
        }
        val decoded = Uri.decode(path.substringBefore('?'))
        val last = decoded.trimEnd('/').substringAfterLast('/')
        return if (last.isEmpty()) path else last
    }
}
