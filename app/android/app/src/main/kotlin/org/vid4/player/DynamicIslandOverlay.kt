package org.vid4.player

import android.animation.Animator
import android.animation.AnimatorListenerAdapter
import android.animation.ValueAnimator
import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.content.res.ColorStateList
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.PixelFormat
import android.graphics.RectF
import android.graphics.Typeface
import android.graphics.drawable.ClipDrawable
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.LayerDrawable
import android.graphics.drawable.RippleDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.text.TextUtils
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.WindowManager
import android.view.animation.DecelerateInterpolator
import android.view.animation.PathInterpolator
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.TextView
import java.util.Locale
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

/**
 * Hardware-aligned native WindowManager Dynamic Island overlay for Vid4.org.
 *
 * Three fluid states:
 * - [Mode.DOCKED]: Pure black capsule seamlessly wrapped around the front camera cutout when idle.
 * - [Mode.COMPACT]: Brief unobstructed pill revealing the song title & animated equalizer bars.
 * - [Mode.EXPANDED]: Minimal AMOLED card with custom vector controls, seekable progress bar,
 *   and one-tap return to the player.
 */
class DynamicIslandOverlay(
    private val context: Context,
    private val onAction: (action: String, positionMs: Long?) -> Unit,
    private val onDismiss: () -> Unit,
) {
    private enum class Mode { DOCKED, COMPACT, EXPANDED }

    private data class CutoutMetrics(
        val screenW: Int,
        val centerOffsetX: Int,
        val hasCenterCutout: Boolean,
        val cutoutTopY: Int,
        val cutoutBottomY: Int,
        val cutoutW: Int,
        val cutoutH: Int,
        val statusBarH: Int,
    )

    private val wm = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val handler = Handler(Looper.getMainLooper())
    private val touchSlop = ViewConfiguration.get(context).scaledTouchSlop
    private val morphCurve = PathInterpolator(0.22f, 1.0f, 0.36f, 1.0f)

    private var rootView: FrameLayout? = null
    private var dockedGroup: LinearLayout? = null
    private var compactGroup: LinearLayout? = null
    private var expandedGroup: LinearLayout? = null
    private var layoutParams: WindowManager.LayoutParams? = null
    private var pillBackground: GradientDrawable? = null

    private var dockedEqView: MiniEqBarsView? = null
    private var dockedPausedDot: View? = null
    private var dockedGapSpacer: View? = null

    private var compactTitleView: TextView? = null
    private var compactEqView: MiniEqBarsView? = null
    private var compactPausedIcon: ImageView? = null

    private var expandedTitleView: TextView? = null
    private var expandedSubtitleView: TextView? = null
    private var expandedEqView: MiniEqBarsView? = null
    private var expandedProgressBar: ProgressBar? = null
    private var expandedElapsedView: TextView? = null
    private var expandedDurationView: TextView? = null
    private var expandedPlayIcon: ImageView? = null

    private var morphAnimator: ValueAnimator? = null
    private var snapAnimator: ValueAnimator? = null

    private var isShowing = false
    private var mode = Mode.COMPACT
    private var dockOnCamera = true
    private var isPreview = false
    private var isScrubbingBar = false

    private var currentTitle = "Vid4.org"
    private var currentSubtitle = "Playing offline"
    private var currentIsPlaying = false
    private var currentDurationMs = 0L
    private var currentPositionMs = 0L
    private var currentKind = "audio"
    private var userDraggedY: Int? = null
    private var lastTitleShown: String? = null

    private var downRawX = 0f
    private var downRawY = 0f
    private var startParamX = 0
    private var startParamY = 0
    private var isDragging = false

    private val dockIdleRunnable = Runnable {
        if (isShowing && mode == Mode.COMPACT && dockOnCamera) {
            transitionTo(Mode.DOCKED)
        }
    }

    private val autoCollapseRunnable = Runnable {
        if (isShowing && mode == Mode.EXPANDED) {
            transitionTo(if (dockOnCamera) Mode.DOCKED else Mode.COMPACT)
        }
    }

    private val endPreviewRunnable = Runnable {
        if (isPreview) {
            isPreview = false
            hideInternal()
        }
    }

    private val progressTickRunnable = object : Runnable {
        override fun run() {
            if (!isShowing || !currentIsPlaying || isScrubbingBar) return
            currentPositionMs = if (currentDurationMs > 0L) {
                min(currentDurationMs, currentPositionMs + 1000L)
            } else {
                currentPositionMs + 1000L
            }
            if (mode == Mode.EXPANDED) updateProgressUi()
            handler.postDelayed(this, 1000L)
        }
    }

    fun canDrawOverlays(): Boolean {
        return Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(context)
    }

    fun showOrUpdate(
        title: String,
        subtitle: String,
        isPlaying: Boolean,
        durationMs: Long,
        positionMs: Long,
        mediaKind: String,
        dockEnabled: Boolean,
        previewOnly: Boolean = false,
    ) {
        if (!canDrawOverlays()) {
            hide()
            return
        }
        val titleChanged = lastTitleShown != null && lastTitleShown != title
        lastTitleShown = title.ifBlank { "Vid4.org" }
        currentTitle = lastTitleShown!!
        currentSubtitle = subtitle.ifBlank { "Playing offline" }
        currentIsPlaying = isPlaying
        currentDurationMs = max(0L, durationMs)
        if (!isScrubbingBar) {
            currentPositionMs = max(0L, positionMs)
        }
        currentKind = mediaKind
        dockOnCamera = dockEnabled
        isPreview = previewOnly

        handler.post {
            handler.removeCallbacks(endPreviewRunnable)
            if (!canDrawOverlays()) {
                hideInternal()
                return@post
            }
            val wasShowing = isShowing && rootView != null
            if (!wasShowing) {
                attachOverlay(initialMode = Mode.COMPACT)
                scheduleDockAfterCompact()
            } else if (titleChanged && mode == Mode.DOCKED) {
                transitionTo(Mode.COMPACT)
                scheduleDockAfterCompact()
            } else if (!dockOnCamera && mode == Mode.DOCKED) {
                transitionTo(Mode.COMPACT)
            }
            bindState()
            restartProgressTick()
            if (previewOnly) {
                handler.postDelayed(endPreviewRunnable, 5500L)
            }
        }
    }

    fun hide() {
        handler.post {
            isPreview = false
            hideInternal()
        }
    }

    fun release() {
        handler.post {
            isPreview = false
            hideInternal()
            handler.removeCallbacksAndMessages(null)
        }
    }

    private fun hideInternal() {
        handler.removeCallbacks(dockIdleRunnable)
        handler.removeCallbacks(autoCollapseRunnable)
        handler.removeCallbacks(endPreviewRunnable)
        handler.removeCallbacks(progressTickRunnable)
        morphAnimator?.cancel()
        morphAnimator = null
        snapAnimator?.cancel()
        snapAnimator = null
        dockedEqView?.setPlaying(false)
        compactEqView?.setPlaying(false)
        expandedEqView?.setPlaying(false)
        isScrubbingBar = false

        val view = rootView
        if (view != null && isShowing) {
            try {
                wm.removeViewImmediate(view)
            } catch (_: Throwable) {
                try {
                    wm.removeView(view)
                } catch (_: Throwable) {}
            }
        }
        rootView = null
        layoutParams = null
        dockedGroup = null
        compactGroup = null
        expandedGroup = null
        isShowing = false
        mode = Mode.COMPACT
        lastTitleShown = null
    }

    private fun measureCutout(): CutoutMetrics {
        val dm = context.resources.displayMetrics
        val screenW = dm.widthPixels
        val statusResId = context.resources.getIdentifier("status_bar_height", "dimen", "android")
        val statusBarH = if (statusResId > 0) {
            context.resources.getDimensionPixelSize(statusResId)
        } else {
            dp(28)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                val cutout = wm.currentWindowMetrics.windowInsets.displayCutout
                val topRect = cutout?.boundingRects
                    ?.filter { it.top < dp(100) && it.width() > 0 && it.height() > 0 }
                    ?.maxByOrNull { it.width() * it.height() }
                if (topRect != null) {
                    val isCentered = abs(topRect.centerX() - screenW / 2) <= (screenW * 0.22f)
                    if (isCentered) {
                        return CutoutMetrics(
                            screenW = screenW,
                            centerOffsetX = topRect.centerX() - screenW / 2,
                            hasCenterCutout = true,
                            cutoutTopY = max(0, topRect.top),
                            cutoutBottomY = max(topRect.bottom, statusBarH),
                            cutoutW = topRect.width(),
                            cutoutH = topRect.height(),
                            statusBarH = statusBarH,
                        )
                    }
                    return CutoutMetrics(
                        screenW = screenW,
                        centerOffsetX = 0,
                        hasCenterCutout = false,
                        cutoutTopY = max(dp(4), topRect.top),
                        cutoutBottomY = max(topRect.bottom, statusBarH),
                        cutoutW = 0,
                        cutoutH = topRect.height(),
                        statusBarH = statusBarH,
                    )
                }
            } catch (_: Throwable) {}
        }

        return CutoutMetrics(
            screenW = screenW,
            centerOffsetX = 0,
            hasCenterCutout = false,
            cutoutTopY = dp(6),
            cutoutBottomY = statusBarH,
            cutoutW = 0,
            cutoutH = 0,
            statusBarH = statusBarH,
        )
    }

    private data class Geometry(val width: Int, val height: Int, val x: Int, val y: Int, val radius: Float)

    private fun geometryFor(target: Mode, m: CutoutMetrics): Geometry {
        return when (target) {
            Mode.DOCKED -> {
                val h = dp(32)
                val w = if (m.hasCenterCutout) max(m.cutoutW + dp(72), dp(112)) else dp(108)
                Geometry(w, h, m.centerOffsetX, dp(3), h / 2f)
            }
            Mode.COMPACT -> {
                val w = min(dp(236), max(dp(190), (m.screenW * 0.62f).toInt()))
                val h = dp(38)
                Geometry(w, h, 0, userDraggedY ?: dp(4), h / 2f)
            }
            Mode.EXPANDED -> {
                val w = min(dp(352), max(dp(284), m.screenW - dp(20)))
                val h = dp(134)
                Geometry(w, h, 0, dp(6), dp(28).toFloat())
            }
        }
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun attachOverlay(initialMode: Mode) {
        val m = measureCutout()
        val geo = geometryFor(initialMode, m)

        val bg = GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            setColor(if (initialMode == Mode.DOCKED) Color.BLACK else Color.parseColor("#FA09090D"))
            setStroke(
                max(1, dp(1)),
                Color.parseColor(if (initialMode == Mode.DOCKED) "#FF24242C" else "#FF26262F"),
            )
            cornerRadius = geo.radius
        }
        pillBackground = bg

        val container = FrameLayout(context).apply {
            background = bg
            elevation = dp(if (initialMode == Mode.DOCKED) 6 else 14).toFloat()
            clipToOutline = true
        }

        val docked = buildDockedView(m)
        val compact = buildCompactView()
        val expanded = buildExpandedView()

        docked.alpha = if (initialMode == Mode.DOCKED) 1f else 0f
        docked.visibility = if (initialMode == Mode.DOCKED) View.VISIBLE else View.GONE
        compact.alpha = if (initialMode == Mode.COMPACT) 1f else 0f
        compact.visibility = if (initialMode == Mode.COMPACT) View.VISIBLE else View.GONE
        expanded.alpha = if (initialMode == Mode.EXPANDED) 1f else 0f
        expanded.visibility = if (initialMode == Mode.EXPANDED) View.VISIBLE else View.GONE

        container.addView(docked, matchParentParams())
        container.addView(compact, matchParentParams())
        container.addView(expanded, matchParentParams())

        docked.isClickable = true
        docked.isFocusable = false
        docked.background = rippleDrawable(dp(18).toFloat(), Color.TRANSPARENT)
        docked.setOnClickListener {
            handler.removeCallbacks(endPreviewRunnable)
            transitionTo(Mode.EXPANDED)
        }
        compact.setOnTouchListener { _, event -> handleCompactTouch(event) }

        container.setOnTouchListener { _, event ->
            if (event.action == MotionEvent.ACTION_OUTSIDE && mode == Mode.EXPANDED) {
                transitionTo(if (dockOnCamera) Mode.DOCKED else Mode.COMPACT)
                true
            } else {
                false
            }
        }

        val overlayType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        // Keep overlay strictly below TYPE_STATUS_BAR (no FLAG_LAYOUT_NO_LIMITS) so every pixel
        // of the docked camera pill receives touch input across all Android ROMs.
        val params = WindowManager.LayoutParams(
            geo.width,
            geo.height,
            overlayType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_WATCH_OUTSIDE_TOUCH or
                WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
            x = geo.x
            y = geo.y
            alpha = 1.0f
        }

        try {
            wm.addView(container, params)
            rootView = container
            dockedGroup = docked
            compactGroup = compact
            expandedGroup = expanded
            layoutParams = params
            isShowing = true
            mode = initialMode
        } catch (_: Throwable) {
            rootView = null
            layoutParams = null
            isShowing = false
        }
    }

    private fun buildDockedView(m: CutoutMetrics): LinearLayout {
        val row = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(9), 0, dp(9), 0)
        }

        val leftEmblem = FrameLayout(context).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.parseColor("#2BE11D48"))
            }
        }
        val miniIcon = ImageView(context).apply {
            setImageResource(R.drawable.ic_stat_vid4)
            setColorFilter(Color.parseColor("#FFE11D48"))
            scaleType = ImageView.ScaleType.FIT_CENTER
        }
        leftEmblem.addView(miniIcon, FrameLayout.LayoutParams(dp(11), dp(11), Gravity.CENTER))
        row.addView(leftEmblem, LinearLayout.LayoutParams(dp(18), dp(18)))

        // Keep center gap open around the physical front camera lens so nothing overlaps it.
        val gap = View(context)
        dockedGapSpacer = gap
        val gapW = if (m.hasCenterCutout) max(m.cutoutW + dp(8), dp(28)) else dp(28)
        row.addView(gap, LinearLayout.LayoutParams(gapW, 1, 1f))

        val eq = MiniEqBarsView(context)
        dockedEqView = eq
        row.addView(eq, LinearLayout.LayoutParams(dp(15), dp(12)))

        val dot = View(context).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.parseColor("#FF71717A"))
            }
            visibility = View.GONE
        }
        dockedPausedDot = dot
        row.addView(dot, LinearLayout.LayoutParams(dp(6), dp(6)))

        return row
    }

    private fun buildCompactView(): LinearLayout {
        val row = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(8), 0, dp(11), 0)
        }

        val badge = FrameLayout(context).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.parseColor("#26E11D48"))
            }
        }
        val logoIcon = ImageView(context).apply {
            setImageResource(R.drawable.ic_stat_vid4)
            setColorFilter(Color.parseColor("#FFE11D48"))
            scaleType = ImageView.ScaleType.FIT_CENTER
        }
        badge.addView(logoIcon, FrameLayout.LayoutParams(dp(13), dp(13), Gravity.CENTER))
        row.addView(badge, LinearLayout.LayoutParams(dp(23), dp(23)))

        val title = TextView(context).apply {
            setTextColor(Color.parseColor("#FFF4F4F5"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12.2f)
            typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            maxLines = 1
            isSingleLine = true
            ellipsize = TextUtils.TruncateAt.MARQUEE
            marqueeRepeatLimit = -1
            isSelected = true
            setPadding(dp(8), 0, dp(8), 0)
        }
        compactTitleView = title
        row.addView(title, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))

        val eq = MiniEqBarsView(context)
        compactEqView = eq
        row.addView(eq, LinearLayout.LayoutParams(dp(17), dp(13)))

        val pausedIcon = ImageView(context).apply {
            setImageResource(R.drawable.ic_island_play)
            setColorFilter(Color.parseColor("#FFA1A1AA"))
            visibility = View.GONE
        }
        compactPausedIcon = pausedIcon
        row.addView(pausedIcon, LinearLayout.LayoutParams(dp(13), dp(13)))

        return row
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun buildExpandedView(): LinearLayout {
        val root = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(15), dp(12), dp(14), dp(10))
        }

        // Top row: artwork emblem + title/subtitle (tap opens player) + live EQ + dismiss X.
        val header = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }

        val tapOpenArea = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            isClickable = true
            background = rippleDrawable(dp(12).toFloat(), Color.TRANSPARENT)
            setPadding(0, dp(2), dp(6), dp(2))
            setOnClickListener {
                openPlayerActivity()
                transitionTo(if (dockOnCamera) Mode.DOCKED else Mode.COMPACT)
            }
        }

        val artBox = FrameLayout(context).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = dp(11).toFloat()
                setColor(Color.parseColor("#FF16161C"))
                setStroke(max(1, dp(1)), Color.parseColor("#38E11D48"))
            }
        }
        val artIcon = ImageView(context).apply {
            setImageResource(R.drawable.ic_stat_vid4)
            setColorFilter(Color.parseColor("#FFE11D48"))
            scaleType = ImageView.ScaleType.FIT_CENTER
        }
        artBox.addView(artIcon, FrameLayout.LayoutParams(dp(20), dp(20), Gravity.CENTER))
        tapOpenArea.addView(artBox, LinearLayout.LayoutParams(dp(40), dp(40)))

        val textCol = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(11), 0, dp(4), 0)
        }
        val titleView = TextView(context).apply {
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 14f)
            typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
        }
        expandedTitleView = titleView
        textCol.addView(titleView)

        val subtitleView = TextView(context).apply {
            setTextColor(Color.parseColor("#FF9CA3AF"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 11.5f)
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
            setPadding(0, dp(1), 0, 0)
        }
        expandedSubtitleView = subtitleView
        textCol.addView(subtitleView)

        tapOpenArea.addView(textCol, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))
        header.addView(tapOpenArea, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))

        val eq = MiniEqBarsView(context)
        expandedEqView = eq
        header.addView(
            eq,
            LinearLayout.LayoutParams(dp(18), dp(15)).apply { marginEnd = dp(8) },
        )

        val closeBtn = circleIconButton(
            resId = R.drawable.ic_island_close,
            tint = Color.parseColor("#FF8E8E99"),
            bgColor = Color.parseColor("#18FFFFFF"),
            iconPx = dp(13),
            desc = "Hide floating player",
        ) {
            isPreview = false
            hideInternal()
            onDismiss()
        }
        header.addView(closeBtn, LinearLayout.LayoutParams(dp(28), dp(28)))

        root.addView(
            header,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ),
        )

        // Interactive seekable progress rail + tabular timestamps.
        val progressRow = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(0, dp(10), 0, dp(6))
        }
        val elapsedView = TextView(context).apply {
            setTextColor(Color.parseColor("#FFA1A1AA"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 10.5f)
            fontFeatureSettings = "tnum"
        }
        expandedElapsedView = elapsedView
        progressRow.addView(elapsedView, LinearLayout.LayoutParams(dp(38), LinearLayout.LayoutParams.WRAP_CONTENT))

        val seekTouchWrap = FrameLayout(context).apply {
            setPadding(0, dp(7), 0, dp(7))
        }
        val progress = ProgressBar(context, null, android.R.attr.progressBarStyleHorizontal).apply {
            max = 1000
            progressDrawable = LayerDrawable(
                arrayOf(
                    GradientDrawable().apply {
                        cornerRadius = dp(2).toFloat()
                        setColor(Color.parseColor("#FF2A2A34"))
                    },
                    ClipDrawable(
                        GradientDrawable().apply {
                            cornerRadius = dp(2).toFloat()
                            setColor(Color.parseColor("#FFE11D48"))
                        },
                        Gravity.START,
                        ClipDrawable.HORIZONTAL,
                    ),
                ),
            ).apply {
                setId(0, android.R.id.background)
                setId(1, android.R.id.progress)
            }
        }
        expandedProgressBar = progress
        seekTouchWrap.addView(
            progress,
            FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, dp(3), Gravity.CENTER_VERTICAL),
        )
        seekTouchWrap.setOnTouchListener { v, ev ->
            if (currentDurationMs <= 0L || v.width <= 0) return@setOnTouchListener false
            val frac = (ev.x / v.width.toFloat()).coerceIn(0f, 1f)
            val targetMs = (frac * currentDurationMs.toFloat()).toLong()
            when (ev.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    isScrubbingBar = true
                    handler.removeCallbacks(autoCollapseRunnable)
                    currentPositionMs = targetMs
                    updateProgressUi()
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    currentPositionMs = targetMs
                    updateProgressUi()
                    true
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    isScrubbingBar = false
                    currentPositionMs = targetMs
                    updateProgressUi()
                    scheduleAutoCollapse()
                    restartProgressTick()
                    onAction("seek", targetMs)
                    true
                }
                else -> false
            }
        }
        progressRow.addView(
            seekTouchWrap,
            LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f).apply {
                marginStart = dp(6)
                marginEnd = dp(6)
            },
        )

        val durationView = TextView(context).apply {
            setTextColor(Color.parseColor("#FF71717A"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 10.5f)
            gravity = Gravity.END
            fontFeatureSettings = "tnum"
        }
        expandedDurationView = durationView
        progressRow.addView(durationView, LinearLayout.LayoutParams(dp(38), LinearLayout.LayoutParams.WRAP_CONTENT))

        root.addView(
            progressRow,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ),
        )

        // Balanced symmetrical controls row.
        val controls = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }

        // Left balance spacer matches right collapse button so Play/Pause sits dead-center.
        controls.addView(View(context), LinearLayout.LayoutParams(dp(34), dp(34)))
        controls.addView(View(context), LinearLayout.LayoutParams(0, 1, 1f))

        val prevBtn = circleIconButton(
            resId = R.drawable.ic_island_prev,
            tint = Color.parseColor("#FFF4F4F5"),
            bgColor = Color.TRANSPARENT,
            iconPx = dp(20),
            desc = "Previous",
        ) {
            scheduleAutoCollapse()
            onAction("previous", null)
        }
        controls.addView(prevBtn, LinearLayout.LayoutParams(dp(42), dp(38)))

        val playWrap = FrameLayout(context).apply {
            background = rippleDrawable(dp(20).toFloat(), Color.parseColor("#FFE11D48"))
            isClickable = true
            contentDescription = "Play or pause"
            setOnClickListener {
                scheduleAutoCollapse()
                onAction("toggle", null)
            }
        }
        val playIcon = ImageView(context).apply {
            setColorFilter(Color.WHITE)
            scaleType = ImageView.ScaleType.FIT_CENTER
        }
        expandedPlayIcon = playIcon
        playWrap.addView(playIcon, FrameLayout.LayoutParams(dp(20), dp(20), Gravity.CENTER))
        controls.addView(
            playWrap,
            LinearLayout.LayoutParams(dp(40), dp(40)).apply {
                marginStart = dp(20)
                marginEnd = dp(20)
            },
        )

        val nextBtn = circleIconButton(
            resId = R.drawable.ic_island_next,
            tint = Color.parseColor("#FFF4F4F5"),
            bgColor = Color.TRANSPARENT,
            iconPx = dp(20),
            desc = "Next",
        ) {
            scheduleAutoCollapse()
            onAction("next", null)
        }
        controls.addView(nextBtn, LinearLayout.LayoutParams(dp(42), dp(38)))

        controls.addView(View(context), LinearLayout.LayoutParams(0, 1, 1f))

        val collapseBtn = circleIconButton(
            resId = R.drawable.ic_island_collapse,
            tint = Color.parseColor("#FF8E8E99"),
            bgColor = Color.parseColor("#12FFFFFF"),
            iconPx = dp(16),
            desc = "Dock on camera",
        ) {
            transitionTo(if (dockOnCamera) Mode.DOCKED else Mode.COMPACT)
        }
        controls.addView(collapseBtn, LinearLayout.LayoutParams(dp(34), dp(34)))

        root.addView(
            controls,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ),
        )

        return root
    }

    private fun rippleDrawable(radiusPx: Float, fillColor: Int): RippleDrawable {
        val content = GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadius = radiusPx
            setColor(fillColor)
        }
        val mask = GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadius = radiusPx
            setColor(Color.WHITE)
        }
        return RippleDrawable(ColorStateList.valueOf(Color.parseColor("#33FFFFFF")), content, mask)
    }

    private fun circleIconButton(
        resId: Int,
        tint: Int,
        bgColor: Int,
        iconPx: Int,
        desc: String,
        onClick: () -> Unit,
    ): FrameLayout {
        return FrameLayout(context).apply {
            background = rippleDrawable(dp(20).toFloat(), bgColor)
            isClickable = true
            contentDescription = desc
            setOnClickListener { onClick() }
            val iv = ImageView(context).apply {
                setImageResource(resId)
                setColorFilter(tint)
                scaleType = ImageView.ScaleType.FIT_CENTER
            }
            addView(iv, FrameLayout.LayoutParams(iconPx, iconPx, Gravity.CENTER))
        }
    }

    private fun handleCompactTouch(event: MotionEvent): Boolean {
        val params = layoutParams ?: return false
        val view = rootView ?: return false
        when (event.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                snapAnimator?.cancel()
                handler.removeCallbacks(dockIdleRunnable)
                downRawX = event.rawX
                downRawY = event.rawY
                startParamX = params.x
                startParamY = params.y
                isDragging = false
                return true
            }
            MotionEvent.ACTION_MOVE -> {
                val dx = (event.rawX - downRawX).toInt()
                val dy = (event.rawY - downRawY).toInt()
                if (!isDragging && (abs(dx) > touchSlop || abs(dy) > touchSlop)) {
                    isDragging = true
                }
                if (isDragging) {
                    val maxX = (context.resources.displayMetrics.widthPixels - params.width) / 2
                    params.x = (startParamX + dx).coerceIn(-maxX, maxX)
                    params.y = (startParamY + dy).coerceIn(dp(4), dp(180))
                    userDraggedY = params.y
                    try {
                        wm.updateViewLayout(view, params)
                    } catch (_: Throwable) {}
                }
                return true
            }
            MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                if (!isDragging) {
                    transitionTo(Mode.EXPANDED)
                } else {
                    snapHorizontalToCenter()
                    scheduleDockAfterCompact()
                }
                return true
            }
        }
        return false
    }

    private fun snapHorizontalToCenter() {
        val params = layoutParams ?: return
        val startX = params.x
        if (startX == 0) return
        snapAnimator?.cancel()
        snapAnimator = ValueAnimator.ofInt(startX, 0).apply {
            duration = 210L
            interpolator = DecelerateInterpolator()
            addUpdateListener { anim ->
                val p = layoutParams ?: return@addUpdateListener
                val v = rootView ?: return@addUpdateListener
                p.x = anim.animatedValue as Int
                try {
                    wm.updateViewLayout(v, p)
                } catch (_: Throwable) {}
            }
            start()
        }
    }

    private fun transitionTo(target: Mode) {
        if (!isShowing || mode == target) return
        val view = rootView ?: return
        val params = layoutParams ?: return
        val docked = dockedGroup ?: return
        val compact = compactGroup ?: return
        val expanded = expandedGroup ?: return
        val bg = pillBackground ?: return

        val prevMode = mode
        mode = target
        handler.removeCallbacks(dockIdleRunnable)
        handler.removeCallbacks(autoCollapseRunnable)

        val m = measureCutout()
        val startGeo = Geometry(params.width, params.height, params.x, params.y, bg.cornerRadius)
        val endGeo = geometryFor(target, m)

        val leavingView = when (prevMode) {
            Mode.DOCKED -> docked
            Mode.COMPACT -> compact
            Mode.EXPANDED -> expanded
        }
        val enteringView = when (target) {
            Mode.DOCKED -> docked
            Mode.COMPACT -> compact
            Mode.EXPANDED -> expanded
        }

        if (target == Mode.DOCKED) {
            dockedGapSpacer?.layoutParams?.width = if (m.hasCenterCutout) max(m.cutoutW + dp(8), dp(28)) else dp(28)
            dockedGapSpacer?.requestLayout()
            bg.setColor(Color.BLACK)
            bg.setStroke(max(1, dp(1)), Color.parseColor("#FF24242C"))
            view.elevation = dp(6).toFloat()
        } else {
            bg.setColor(Color.parseColor("#FA09090D"))
            bg.setStroke(max(1, dp(1)), Color.parseColor("#FF26262F"))
            view.elevation = dp(if (target == Mode.EXPANDED) 14 else 10).toFloat()
        }

        if (target == Mode.EXPANDED) {
            handler.removeCallbacks(endPreviewRunnable)
            updateProgressUi()
            scheduleAutoCollapse()
        } else if (target == Mode.COMPACT) {
            scheduleDockAfterCompact()
        } else if (isPreview) {
            handler.removeCallbacks(endPreviewRunnable)
            handler.postDelayed(endPreviewRunnable, 5500L)
        }

        enteringView.visibility = View.VISIBLE
        enteringView.alpha = 0f

        var finalized = false
        fun finalizeTransition() {
            if (finalized) return
            finalized = true
            val p = layoutParams
            val v = rootView
            if (p != null && v != null) {
                p.width = endGeo.width
                p.height = endGeo.height
                p.x = endGeo.x
                p.y = endGeo.y
                p.alpha = 1.0f
                bg.cornerRadius = endGeo.radius
                try {
                    wm.updateViewLayout(v, p)
                } catch (_: Throwable) {}
            }
            leavingView.visibility = View.GONE
            leavingView.alpha = 0f
            enteringView.visibility = View.VISIBLE
            enteringView.alpha = 1f
        }

        morphAnimator?.cancel()
        morphAnimator = ValueAnimator.ofFloat(0f, 1f).apply {
            duration = if (target == Mode.EXPANDED) 260L else 220L
            interpolator = morphCurve
            addUpdateListener { anim ->
                val f = anim.animatedValue as Float
                val p = layoutParams ?: return@addUpdateListener
                val v = rootView ?: return@addUpdateListener
                p.width = lerp(startGeo.width, endGeo.width, f)
                p.height = lerp(startGeo.height, endGeo.height, f)
                p.x = lerp(startGeo.x, endGeo.x, f)
                p.y = lerp(startGeo.y, endGeo.y, f)
                bg.cornerRadius = startGeo.radius + (endGeo.radius - startGeo.radius) * f
                leavingView.alpha = (1f - f * 2.4f).coerceIn(0f, 1f)
                enteringView.alpha = ((f - 0.28f) / 0.72f).coerceIn(0f, 1f)
                try {
                    wm.updateViewLayout(v, p)
                } catch (_: Throwable) {}
            }
            addListener(object : AnimatorListenerAdapter() {
                override fun onAnimationEnd(animation: Animator) {
                    finalizeTransition()
                }

                override fun onAnimationCancel(animation: Animator) {
                    finalizeTransition()
                }
            })
            start()
        }
    }

    private fun lerp(a: Int, b: Int, t: Float): Int = (a + (b - a) * t).toInt()

    private fun scheduleDockAfterCompact() {
        handler.removeCallbacks(dockIdleRunnable)
        if (dockOnCamera && !isPreview) {
            handler.postDelayed(dockIdleRunnable, 3200L)
        } else if (dockOnCamera && isPreview) {
            handler.postDelayed(dockIdleRunnable, 2400L)
        }
    }

    private fun scheduleAutoCollapse() {
        handler.removeCallbacks(autoCollapseRunnable)
        handler.postDelayed(autoCollapseRunnable, 4500L)
    }

    private fun bindState() {
        compactTitleView?.text = currentTitle
        expandedTitleView?.text = currentTitle
        expandedSubtitleView?.text = currentSubtitle

        dockedEqView?.visibility = if (currentIsPlaying) View.VISIBLE else View.GONE
        dockedEqView?.setPlaying(currentIsPlaying)
        dockedPausedDot?.visibility = if (currentIsPlaying) View.GONE else View.VISIBLE

        compactEqView?.visibility = if (currentIsPlaying) View.VISIBLE else View.GONE
        compactEqView?.setPlaying(currentIsPlaying)
        compactPausedIcon?.visibility = if (currentIsPlaying) View.GONE else View.VISIBLE

        expandedEqView?.setPlaying(currentIsPlaying)
        expandedPlayIcon?.setImageResource(
            if (currentIsPlaying) R.drawable.ic_island_pause else R.drawable.ic_island_play,
        )
        updateProgressUi()
    }

    private fun updateProgressUi() {
        expandedElapsedView?.text = formatDuration(currentPositionMs)
        expandedDurationView?.text = formatDuration(currentDurationMs)
        val pct = if (currentDurationMs > 0L) {
            ((currentPositionMs.toDouble() / currentDurationMs.toDouble()) * 1000.0).toInt().coerceIn(0, 1000)
        } else {
            0
        }
        expandedProgressBar?.progress = pct
    }

    private fun restartProgressTick() {
        handler.removeCallbacks(progressTickRunnable)
        if (isShowing && currentIsPlaying && !isScrubbingBar) {
            handler.postDelayed(progressTickRunnable, 1000L)
        }
    }

    private fun openPlayerActivity() {
        try {
            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("openKind", currentKind)
            }
            context.startActivity(openIntent)
        } catch (_: Throwable) {}
    }

    private fun matchParentParams() = FrameLayout.LayoutParams(
        FrameLayout.LayoutParams.MATCH_PARENT,
        FrameLayout.LayoutParams.MATCH_PARENT,
    )

    private fun formatDuration(ms: Long): String {
        val totalSec = max(0L, ms / 1000L)
        val h = totalSec / 3600L
        val m = (totalSec % 3600L) / 60L
        val s = totalSec % 60L
        return if (h > 0L) {
            String.format(Locale.US, "%d:%02d:%02d", h, m, s)
        } else {
            String.format(Locale.US, "%d:%02d", m, s)
        }
    }

    private fun dp(value: Int): Int {
        return TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            value.toFloat(),
            context.resources.displayMetrics,
        ).toInt()
    }

    /** Crisp 3-bar animated equalizer indicator matching Vid4.org's #E11D48 emblem. */
    private class MiniEqBarsView(context: Context) : View(context) {
        private val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#FFE11D48")
            style = Paint.Style.FILL
        }
        private val rect = RectF()
        private var playing = false
        private var phase = 0f
        private val animHandler = Handler(Looper.getMainLooper())
        private val tick = object : Runnable {
            override fun run() {
                if (!playing || !isAttachedToWindow) return
                phase += 0.34f
                invalidate()
                animHandler.postDelayed(this, 65L)
            }
        }

        fun setPlaying(active: Boolean) {
            if (playing == active) return
            playing = active
            animHandler.removeCallbacks(tick)
            if (active && isAttachedToWindow) {
                animHandler.post(tick)
            } else {
                invalidate()
            }
        }

        override fun onAttachedToWindow() {
            super.onAttachedToWindow()
            if (playing) animHandler.post(tick)
        }

        override fun onDetachedFromWindow() {
            animHandler.removeCallbacks(tick)
            super.onDetachedFromWindow()
        }

        override fun onDraw(canvas: Canvas) {
            super.onDraw(canvas)
            val w = width.toFloat()
            val h = height.toFloat()
            if (w <= 0f || h <= 0f) return
            val barW = w / 5f
            val gap = barW
            val radius = barW / 2f
            val offsets = floatArrayOf(0.0f, 1.8f, 3.2f)
            for (i in 0 until 3) {
                val frac = if (playing) {
                    (0.30f + 0.65f * abs(sin(phase + offsets[i]))).coerceIn(0.24f, 0.96f)
                } else {
                    if (i == 1) 0.44f else 0.26f
                }
                val bh = h * frac
                val left = i * (barW + gap)
                val top = (h - bh) / 2f
                rect.set(left, top, left + barW, top + bh)
                canvas.drawRoundRect(rect, radius, radius, paint)
            }
        }
    }
}
