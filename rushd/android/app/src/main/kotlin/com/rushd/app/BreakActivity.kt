package com.rushd.app

import android.os.Bundle
import android.os.CountDownTimer
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import android.view.Gravity
import androidx.activity.ComponentActivity
import androidx.activity.OnBackPressedCallback

/**
 * ৫ সেকেন্ডের ব্রেক পর্দা — এড়ানো যায় না।
 * (Flutter দিকের BreakPopup-এর নেটিভ সমতুল্য — সার্ভিস থেকে খোলা হয়,
 *  তাই নেটিভ Activity হিসেবে বানানো। হাদিস: সহীহ বুখারী ৬৪১২।)
 */
class BreakActivity : ComponentActivity() {

    private var secondsLeft = 5
    private lateinit var button: Button

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // ব্যাক বাটন বন্ধ — ৫ সেকেন্ড শেষ না হলে বের হওয়া যাবে না।
        onBackPressedDispatcher.addCallback(this, object : OnBackPressedCallback(true) {
            override fun handleOnBackPressed() {}
        })

        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(48, 48, 48, 48)
            setBackgroundColor(0xFFFDF9F0.toInt())
        }

        val line = TextView(this).apply {
            text = "একটু বিরতি নাও — অনেকক্ষণ ধরে এগুলো টিপতেছো।"
            textSize = 24f
            gravity = Gravity.CENTER
        }
        val arabic = TextView(this).apply {
            text = "نِعْمَتَانِ مَغْبُونٌ فِيهِمَا كَثِيرٌ مِنَ النَّاسِ، الصِّحَّةُ وَالْفَرَاغُ"
            textSize = 22f
            gravity = Gravity.CENTER
        }
        val bangla = TextView(this).apply {
            text = "দুটি নিয়ামত আছে, যেগুলোর ব্যাপারে অনেক মানুষ ক্ষতিগ্রস্ত: সুস্থতা ও অবসর সময়।"
            textSize = 18f
            gravity = Gravity.CENTER
        }
        val cite = TextView(this).apply {
            text = "সহীহ বুখারী ৬৪১২"
            textSize = 16f
            gravity = Gravity.CENTER
        }
        val timer = TextView(this).apply {
            text = "৫"
            textSize = 48f
            gravity = Gravity.CENTER
        }
        button = Button(this).apply {
            text = "ঠিক আছে"
            isEnabled = false
            setOnClickListener { finish() }
        }

        layout.addView(line)
        layout.addView(arabic)
        layout.addView(bangla)
        layout.addView(cite)
        layout.addView(timer)
        layout.addView(button)
        setContentView(layout)

        object : CountDownTimer(5000, 1000) {
            override fun onTick(millisUntilFinished: Long) {
                secondsLeft = (millisUntilFinished / 1000).toInt() + 1
                timer.text = secondsLeft.toString()
            }
            override fun onFinish() {
                timer.text = "০"
                button.isEnabled = true
            }
        }.start()
    }
}
