package `is`.xyz.mpv

import android.graphics.Typeface
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint

/**
 * Adaptive subtitle size: every subtitle gets the biggest size at which the whole text fits
 * in a limited number of lines and a limited height. Short phrases come out big, long ones shrink.
 * (Ported from PlusPlayPiP's SubtitleFit; here the result is a scale factor for mpv's `sub-scale`.)
 */
object SubtitleFit {
    /** Largest value in [min, max] for which [fits] is true; [min] if none does. */
    fun largestFitting(min: Int, max: Int, fits: (Int) -> Boolean): Int {
        if (max <= min) return min
        if (fits(max)) return max
        var low = min
        var high = max
        while (high - low > 1) {
            val mid = (low + high) / 2
            if (fits(mid)) low = mid else high = mid
        }
        return low
    }

    /**
     * Largest sub-scale (in percent, 30..[maxPercent]) for [text].
     * [refPx] is the pixel height mpv uses for one line of text at scale 1.0 in this window.
     */
    fun fitPercent(
        text: String, refPx: Double, widthPx: Int, heightPx: Int,
        maxLines: Int, maxPercent: Int
    ): Int {
        val paint = TextPaint(TextPaint.ANTI_ALIAS_FLAG)
        paint.typeface = Typeface.DEFAULT
        val usableWidth = (widthPx * 0.9).toInt()
        val usableHeight = heightPx
        return largestFitting(MIN_PERCENT, maxOf(MIN_PERCENT, maxPercent)) { percent ->
            paint.textSize = (refPx * percent / 100.0).toFloat()
            val layout = StaticLayout.Builder
                .obtain(text, 0, text.length, paint, usableWidth)
                .setAlignment(Layout.Alignment.ALIGN_CENTER)
                .build()
            var widest = 0f
            for (i in 0 until layout.lineCount)
                widest = maxOf(widest, layout.getLineWidth(i))
            layout.lineCount <= maxLines && layout.height <= usableHeight && widest <= usableWidth
        }
    }

    const val MIN_PERCENT = 30
}
