package com.jobsahi.app

import android.os.Bundle
import androidx.activity.enableEdgeToEdge
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity() {
  override fun onCreate(savedInstanceState: Bundle?) {
    // Android 15 (SDK 35) edge-to-edge. enableEdgeToEdge() already handles
    // decor-fits-system-windows internally, so the deprecated
    // WindowCompat.setDecorFitsSystemWindows() call is not needed.
    enableEdgeToEdge()
    super.onCreate(savedInstanceState)
  }
}


