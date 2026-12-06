package com.streamplayer.app.ui

import android.app.Activity
import android.view.View
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat

/**
 * Android 15+ draws apps edge-to-edge: the content would otherwise sit under the
 * status bar, the action bar and the navigation bar. AppCompat already includes
 * the action bar in the top inset it gives the content, so padding [root] by the
 * system-bar insets is enough. Before Android 15 the insets are 0 here.
 */
fun Activity.applySystemBarPadding(root: View) {
    val base = intArrayOf(root.paddingLeft, root.paddingTop, root.paddingRight, root.paddingBottom)
    ViewCompat.setOnApplyWindowInsetsListener(root) { v, insets ->
        val bars = insets.getInsets(
            WindowInsetsCompat.Type.systemBars() or WindowInsetsCompat.Type.displayCutout()
        )
        v.setPadding(base[0] + bars.left, base[1] + bars.top, base[2] + bars.right, base[3] + bars.bottom)
        insets
    }
    ViewCompat.requestApplyInsets(root)
}
