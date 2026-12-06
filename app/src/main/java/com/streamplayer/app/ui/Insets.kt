package com.streamplayer.app.ui

import android.app.Activity
import android.util.TypedValue
import android.view.View
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat

/**
 * Android 15+ draws apps edge-to-edge: the content would otherwise sit under the
 * status bar, the action bar and the navigation bar. Pads [root] so it starts
 * below the action bar and ends above the navigation bar.
 */
fun Activity.applySystemBarPadding(root: View, hasActionBar: Boolean = true) {
    val actionBarHeight = if (hasActionBar) {
        val tv = TypedValue()
        if (theme.resolveAttribute(androidx.appcompat.R.attr.actionBarSize, tv, true))
            TypedValue.complexToDimensionPixelSize(tv.data, resources.displayMetrics)
        else 0
    } else 0
    val base = intArrayOf(root.paddingLeft, root.paddingTop, root.paddingRight, root.paddingBottom)
    ViewCompat.setOnApplyWindowInsetsListener(root) { v, insets ->
        val bars = insets.getInsets(
            WindowInsetsCompat.Type.systemBars() or WindowInsetsCompat.Type.displayCutout()
        )
        v.setPadding(
            base[0] + bars.left,
            base[1] + bars.top + actionBarHeight,
            base[2] + bars.right,
            base[3] + bars.bottom
        )
        insets
    }
    ViewCompat.requestApplyInsets(root)
}
