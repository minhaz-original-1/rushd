package com.rushd.app

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

/**
 * ফোরগ্রাউন্ড অ্যাপ শনাক্তকরণ + Reels অনুমান।
 * Reels: Facebook/Instagram-এ Reels UI খোলা থাকলে (ক্লাস/টেক্সটে "Reel")।
 * হিউরিস্টিক — Meta UI বদলালে ভুল হতে পারে; অ্যাপ-সময় (UsageStats) নির্ভুল।
 */
class RushdAccessibilityService : AccessibilityService() {

    companion object {
        @Volatile var lastPackage: String? = null
        @Volatile var lastReels: Boolean = false

        fun isEnabled(context: Context): Boolean {
            val enabled = android.provider.Settings.Secure.getString(
                context.contentResolver,
                android.provider.Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
            ) ?: return false
            return enabled.contains(context.packageName)
        }
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        if (event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            val pkg = event.packageName?.toString() ?: return
            lastPackage = pkg
            lastReels = isReelsWindow(event)
        }
    }

    private fun isReelsWindow(event: AccessibilityEvent): Boolean {
        val pkg = event.packageName?.toString() ?: return false
        if (pkg != "com.facebook.katana" && pkg != "com.instagram.android") return false
        val cls = event.className?.toString() ?: ""
        if (cls.contains("Reel", ignoreCase = true)) return true
        val text = event.text?.joinToString(" ") ?: ""
        if (text.contains("Reels", ignoreCase = true)) return true
        return findReelsText(rootInActiveWindow)
    }

    private fun findReelsText(node: AccessibilityNodeInfo?): Boolean {
        if (node == null) return false
        val text = node.text?.toString() ?: ""
        if (text.equals("Reels", ignoreCase = true)) return true
        for (i in 0 until node.childCount) {
            if (findReelsText(node.getChild(i))) return true
        }
        return false
    }

    override fun onInterrupt() {}
}
