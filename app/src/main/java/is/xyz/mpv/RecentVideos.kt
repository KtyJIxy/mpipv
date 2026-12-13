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

    data class Entry(val path: String, val name: String)

    fun load(context: Context): List<Entry> {
        val prefs = PreferenceManager.getDefaultSharedPreferences(context)
        val raw = prefs.getString(KEY, null) ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            (0 until arr.length()).map {
                val o = arr.getJSONObject(it)
                Entry(o.getString("p"), o.getString("n"))
            }
        } catch (e: Exception) {
            emptyList()
        }
    }

    private fun save(context: Context, list: List<Entry>) {
        val arr = JSONArray()
        for (e in list)
            arr.put(JSONObject().put("p", e.path).put("n", e.name))
        PreferenceManager.getDefaultSharedPreferences(context).edit()
            .putString(KEY, arr.toString()).apply()
    }

    fun add(context: Context, path: String) {
        val entry = Entry(path, displayName(context, path))
        val list = load(context).filter { it.path != path }.toMutableList()
        list.add(0, entry)
        save(context, list.take(MAX))
    }

    fun remove(context: Context, path: String) {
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
