import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class ApexTacticalView extends WatchUi.WatchFace {

    private var _provider as DataProvider;
    private var _isSleeping as Boolean = false;
    private var _visualStyle as Number = 2; // 0 = Tactical, 1 = 8-Bit Arcade, 2 = DDR Logo Edition
    private var _accentColor as Number = 0xE2E8F0;
    private var _accentDimColor as Number = 0x475569;
    private var _secondaryColor as Number = 0x94A3B8;
    private var _retro as Dictionary<Symbol, Number> = {};
    private var _showSeconds as Boolean = true;
    private var _showSpokes as Boolean = true;
    private var _showSnowStrip as Boolean = true;
    private var _aodMinimal as Boolean = true;
    private var _useCelsius as Boolean = false;
    private var _useMeters as Boolean = true;
    private var _showBezelTicks as Boolean = true;

    // 4-step diamond pixel shift pattern for AMOLED burn-in protection in AOD mode
    private var _shiftOffsets as Array<Array<Number>> = [
        [0, -2],
        [2, 0],
        [0, 2],
        [-2, 0]
    ];

    function initialize() {
        WatchFace.initialize();
        _provider = new DataProvider();
        reloadSettings();
    }

    function reloadSettings() as Void {
        _visualStyle = Settings.getNumber("VisualStyle", 2);
        var theme = Settings.getThemeColors();
        _accentColor = theme[:accent] as Number;
        _accentDimColor = theme[:accentDim] as Number;
        _secondaryColor = theme[:secondary] as Number;
        _retro = Settings.getRetroPalette();
        _showSeconds = Settings.getBoolean("ShowSeconds", true);
        _showSpokes = Settings.getBoolean("ShowSpokes", true);
        _showSnowStrip = Settings.getBoolean("ShowSnowStrip", true);
        _aodMinimal = Settings.getBoolean("AodMinimal", true);
        _useCelsius = Settings.getBoolean("UseCelsius", false);
        _useMeters = Settings.getBoolean("UseMeters", true);
        _showBezelTicks = Settings.getBoolean("ShowBezelTicks", true);
        _provider.setUseCelsius(_useCelsius);
    }

    function onLayout(dc as Dc) as Void {
    }

    function onShow() as Void {
    }

    function onHide() as Void {
    }

    function onEnterSleep() as Void {
        _isSleeping = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _isSleeping = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;

        // Always pure black background for maximum AMOLED contrast & power savings
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        if (dc has :setAntiAlias) {
            dc.setAntiAlias(_visualStyle != 1);
        }

        var now = System.getClockTime();
        var dateInfo = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var data = _provider.collect();

        if (_visualStyle == 2) {
            if (_isSleeping && _aodMinimal) {
                drawLogoAodView(dc, cx, cy, now, dateInfo, data);
            } else {
                drawLogoActiveView(dc, cx, cy, now, dateInfo, data);
            }
            return;
        }

        if (_visualStyle == 1) {
            if (_isSleeping && _aodMinimal) {
                drawRetroAodView(dc, cx, cy, now, dateInfo, data);
            } else {
                drawRetroActiveView(dc, cx, cy, now, dateInfo, data);
            }
            return;
        }

        if (_isSleeping && _aodMinimal) {
            drawAodView(dc, cx, cy, now, dateInfo, data);
            return;
        }

        drawActiveView(dc, cx, cy, w, h, now, dateInfo, data);
    }

    private function drawActiveView(
        dc as Dc,
        cx as Number,
        cy as Number,
        w as Number,
        h as Number,
        now as System.ClockTime,
        dateInfo as Gregorian.Info,
        data as WatchData
    ) as Void {
        // 1. Subtle radial bezel ring + 60 tick marks
        if (_showBezelTicks) {
            drawBezelTicks(dc, cx, cy, 218, now.sec);
        }

        // 2. Four tactical perimeter arcs (Battery, Body Battery, Steps, Readiness)
        drawPerimeterArcs(dc, cx, cy, 198, data);

        // 3. Top status bar: BT, Notifications, Alarm/DND + Date & Weather
        drawTopStatusAndDate(dc, cx, dateInfo, data);

        // 4. Hero digital clock + stacked seconds & AM/PM
        drawTimeBlock(dc, cx, cy - 16, now, false);

        // 5. Biometric pill row: HR | HRV & BB | Readiness / Sleep
        drawBiometricsRow(dc, cx, 294, data);

        // 6. Lower environment strip: Sunrise/Sunset, Altitude/Pressure, Calories/Active Min
        drawEnvironmentStrip(dc, cx, 356, data);
    }

    private function drawAodView(
        dc as Dc,
        cx as Number,
        cy as Number,
        now as System.ClockTime,
        dateInfo as Gregorian.Info,
        data as WatchData
    ) as Void {
        var idx = now.min % 4;
        var ox = (_shiftOffsets[idx])[0];
        var oy = (_shiftOffsets[idx])[1];

        var scx = cx + ox;
        var scy = cy + oy;

        // Ultra-thin dim ring outline (<10% pixel duty cycle)
        dc.setPenWidth(2);
        dc.setColor(0x1E293B, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(scx, scy, 206);

        // Dim date
        var dateStr = dateInfo.day_of_week.toUpper() + " " + dateInfo.day.format("%02d") + " " + dateInfo.month.toUpper();
        dc.setColor(0x64748B, Graphics.COLOR_TRANSPARENT);
        dc.drawText(scx, scy - 96, Graphics.FONT_XTINY, dateStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Dimmed digital time (no seconds in AOD)
        drawTimeBlock(dc, scx, scy - 8, now, true);

        // Compact single-line HR & Battery summary
        var hrStr = data.heartRate != null ? data.heartRate.toString() : "--";
        var summary = "HR " + hrStr + "  •  BAT " + data.batteryPct.toString() + "%";
        dc.setColor(0x64748B, Graphics.COLOR_TRANSPARENT);
        dc.drawText(scx, scy + 82, Graphics.FONT_XTINY, summary, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function drawBezelTicks(dc as Dc, cx as Number, cy as Number, radius as Number, currentSec as Number) as Void {
        for (var i = 0; i < 60; i++) {
            var angleDeg = i * 6 - 90;
            var angleRad = Math.toRadians(angleDeg);
            var isMajor = (i % 5 == 0);
            var inner = isMajor ? radius - 10 : radius - 5;

            var x1 = cx + Math.cos(angleRad) * inner;
            var y1 = cy + Math.sin(angleRad) * inner;
            var x2 = cx + Math.cos(angleRad) * radius;
            var y2 = cy + Math.sin(angleRad) * radius;

            if (i == currentSec && _showSeconds) {
                dc.setColor(_accentColor, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(3);
            } else if (isMajor) {
                dc.setColor(0x64748B, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(2);
            } else {
                dc.setColor(0x1E293B, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(1);
            }
            dc.drawLine(x1.toNumber(), y1.toNumber(), x2.toNumber(), y2.toNumber());
        }
    }

    private function drawPerimeterArcs(dc as Dc, cx as Number, cy as Number, r as Number, data as WatchData) as Void {
        var arcW = 6;
        // Top arc: Battery (120° to 60° CCW = upper arch)
        var batFrac = clamp01(data.batteryPct / 100.0);
        var batColor = data.batteryPct <= 15 ? 0xEF4444 : _accentColor;
        drawGaugeArc(dc, cx, cy, r, 118, 62, batFrac, arcW, batColor, 0x1E293B);

        // Left arc: Body Battery (152° to 208° -> sweep upward)
        var bbVal = data.bodyBattery != null ? data.bodyBattery as Number : 0;
        var bbFrac = clamp01(bbVal / 100.0);
        drawGaugeArc(dc, cx, cy, r, 206, 154, bbFrac, arcW, _secondaryColor, 0x1E293B);

        // Right arc: Steps goal progress (28° to -28° -> sweep upward)
        var stepFrac = clamp01(data.steps.toFloat() / data.stepGoal.toFloat());
        drawGaugeArc(dc, cx, cy, r, 334, 26, stepFrac, arcW, 0x4ADE80, 0x1E293B);

        // Bottom arc: Training Readiness / Sleep Score fallback
        var readyVal = data.trainingReadiness != null ? data.trainingReadiness as Number : (data.sleepScore != null ? data.sleepScore as Number : 0);
        var readyFrac = clamp01(readyVal / 100.0);
        drawGaugeArc(dc, cx, cy, r, 242, 298, readyFrac, arcW, 0xA855F7, 0x1E293B);
    }

    private function drawGaugeArc(
        dc as Dc,
        cx as Number,
        cy as Number,
        r as Number,
        startDeg as Number,
        endDeg as Number,
        frac as Float,
        penW as Number,
        fgColor as Number,
        bgColor as Number
    ) as Void {
        dc.setPenWidth(penW);
        // Determine direction based on span
        var span = endDeg - startDeg;
        if (span > 180) {
            span -= 360;
        } else if (span < -180) {
            span += 360;
        }
        var dir = span >= 0 ? Graphics.ARC_COUNTER_CLOCKWISE : Graphics.ARC_CLOCKWISE;

        // Track
        dc.setColor(bgColor, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(cx, cy, r, dir, startDeg, endDeg);

        // Active fill
        if (frac > 0.01) {
            var fillEnd = startDeg + (span * frac).toNumber();
            dc.setColor(fgColor, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, cy, r, dir, startDeg, fillEnd);
        }
    }

    private function drawTopStatusAndDate(dc as Dc, cx as Number, dateInfo as Gregorian.Info, data as WatchData) as Void {
        // Battery readout centered right under top arc
        var batLabel = "BAT " + data.batteryPct.toString() + "%";
        if (data.batteryDays != null) {
            batLabel = batLabel + " · " + (data.batteryDays as Float).format("%.0f") + "d";
        }
        dc.setColor(_accentColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 54, Graphics.FONT_XTINY, batLabel, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Status indicators row
        var btColor = data.phoneConnected ? _secondaryColor : 0x475569;
        dc.setColor(btColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx - 58, 86, Graphics.FONT_XTINY, data.phoneConnected ? "BT" : "NO BT", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var notifColor = data.notificationCount > 0 ? _accentColor : 0x64748B;
        dc.setColor(notifColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 86, Graphics.FONT_XTINY, "MSG " + data.notificationCount.toString(), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var flagText = data.dndActive ? "DND" : (data.alarmCount > 0 ? "ALM" : "OK");
        var flagColor = data.dndActive ? 0xEF4444 : (data.alarmCount > 0 ? 0xFBBF24 : 0x475569);
        dc.setColor(flagColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 58, 86, Graphics.FONT_XTINY, flagText, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Date & Weather line
        var dateStr = dateInfo.day_of_week.toUpper() + " " + dateInfo.day.format("%02d") + " " + dateInfo.month.toUpper();
        var weatherStr = _provider.formatTemp(data.tempC);
        dc.setColor(0xE2E8F0, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 120, Graphics.FONT_TINY, dateStr + "   " + weatherStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function drawTimeBlock(dc as Dc, cx as Number, cy as Number, now as System.ClockTime, isAod as Boolean) as Void {
        var is24 = System.getDeviceSettings().is24Hour;
        var hour = now.hour;
        var amPm = "";
        if (!is24) {
            amPm = hour >= 12 ? "PM" : "AM";
            hour = hour % 12;
            if (hour == 0) {
                hour = 12;
            }
        }

        var timeStr = hour.format("%02d") + ":" + now.min.format("%02d");
        var timeColor = isAod ? 0x94A3B8 : 0xF8FAFC;

        // Slightly shift main time left when showing seconds column in active mode
        var showSecCol = !isAod && _showSeconds;
        var timeX = showSecCol ? cx - 28 : cx;

        dc.setColor(timeColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(timeX, cy, Graphics.FONT_NUMBER_THAI_HOT, timeStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        if (showSecCol) {
            var secX = cx + 124;
            // Subtle accent divider bar
            dc.setColor(_accentDimColor, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(secX - 28, cy - 32, 3, 64);

            // Seconds
            dc.setColor(_accentColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(secX + 6, cy - 14, Graphics.FONT_SMALL, now.sec.format("%02d"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            // AM/PM or 24H tag
            dc.setColor(0x94A3B8, Graphics.COLOR_TRANSPARENT);
            dc.drawText(secX + 6, cy + 18, Graphics.FONT_XTINY, is24 ? "24H" : amPm, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    private function drawBiometricsRow(dc as Dc, cx as Number, y as Number, data as WatchData) as Void {
        // Hairline divider
        dc.setColor(0x1E293B, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawLine(cx - 145, y - 28, cx + 145, y - 28);

        var colOffset = 104;

        // Left pill: HR
        var hrVal = data.heartRate != null ? data.heartRate.toString() : "--";
        drawMetricCell(dc, cx - colOffset, y, "HR", hrVal, 0xF87171);

        // Center pill: Body Battery / HRV
        var bbVal = data.bodyBattery != null ? data.bodyBattery.toString() : "--";
        var bbSub = data.hrvStatus.equals("--") ? "BODY BAT" : "BB/" + data.hrvStatus;
        drawMetricCell(dc, cx, y, bbSub, bbVal, _secondaryColor);

        // Right pill: Readiness / Sleep
        var trVal = data.trainingReadiness != null ? data.trainingReadiness.toString() : (data.sleepScore != null ? data.sleepScore.toString() : "--");
        var trLabel = data.trainingReadiness != null ? "READY" : "SLEEP";
        drawMetricCell(dc, cx + colOffset, y, trLabel, trVal, 0xC084FC);
    }

    private function drawMetricCell(dc as Dc, x as Number, y as Number, label as String, value as String, color as Number) as Void {
        dc.setColor(0x64748B, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y - 12, Graphics.FONT_XTINY, label, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y + 14, Graphics.FONT_SMALL, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function drawEnvironmentStrip(dc as Dc, cx as Number, y as Number, data as WatchData) as Void {
        // Steps & Calories & Active Min
        var stepsStr = formatSteps(data.steps);
        var actLine = stepsStr + " STP  ·  " + data.calories.toString() + " CAL  ·  " + data.activeMinutes.toString() + "m";
        dc.setColor(0xCBD5E1, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, y - 14, Graphics.FONT_XTINY, actLine, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Sunrise / Sunset
        var sunLine = "SR " + data.sunriseStr + "   SS " + data.sunsetStr;
        dc.setColor(_accentColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, y + 14, Graphics.FONT_XTINY, sunLine, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Altitude & Barometric pressure
        var altStr = "--";
        if (data.altitudeM != null) {
            if (_useMeters) {
                altStr = (data.altitudeM as Float).format("%.0f") + "m";
            } else {
                altStr = ((data.altitudeM as Float) * 3.28084).format("%.0f") + "ft";
            }
        }
        var pressStr = data.pressureHpa != null ? (data.pressureHpa as Float).format("%.0f") + " hPa" : "-- hPa";
        dc.setColor(0x64748B, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, y + 40, Graphics.FONT_XTINY, altStr + "  ·  " + pressStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // -------------------------------------------------------------------------
    // 8-BIT ARCADE MODE (DEATH DRINKS RYE EDITION)
    // -------------------------------------------------------------------------
    private function drawRetroActiveView(
        dc as Dc,
        cx as Number,
        cy as Number,
        now as System.ClockTime,
        dateInfo as Gregorian.Info,
        data as WatchData
    ) as Void {
        var primary = _retro[:primary] as Number;
        var shadow = _retro[:shadow] as Number;
        var accent = _retro[:accent] as Number;
        var heart = _retro[:heart] as Number;
        var energy = _retro[:energy] as Number;
        var star = _retro[:star] as Number;
        var border = _retro[:border] as Number;
        var track = _retro[:track] as Number;
        var muted = _retro[:muted] as Number;
        var hp = _retro[:hp] as Number;

        // 1. Knobby MTB / gravel tire tread bezel (48 lugs, accent tracks seconds)
        PixelRenderer.drawTireBezel(dc, cx, cy, 206, 220, track, border, now.sec, _showSeconds ? accent : null);

        // 2. Twin rye / wheat stalks curving along the lower-left and lower-right perimeter
        PixelRenderer.drawRyeStalks(dc, cx, cy, 188, muted, border);

        // 3. Three-peak mountain range silhouette framing the top
        PixelRenderer.drawMountains(dc, cx, 118, 0.92, border, shadow);

        // 4. Compact brand header
        dc.setColor(primary, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 48, Graphics.FONT_XTINY, "DEATH DRINKS RYE", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // 5. Top HP / Battery segmented bar tucked beneath peaks
        var batFrac = clamp01(data.batteryPct / 100.0);
        var batColor = data.batteryPct <= 15 ? 0xEF4444 : hp;
        dc.setColor(muted, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx - 72, 134, Graphics.FONT_XTINY, "HP", Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        PixelRenderer.drawSegmentedBar(dc, cx - 62, 127, 10, 9, 12, 3, batFrac, batColor, track, border);
        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 72, 134, Graphics.FONT_XTINY, data.batteryPct.toString() + "%", Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        // 6. Status & date line
        var dateStr = dateInfo.day_of_week.toUpper() + " " + dateInfo.day.format("%02d") + " " + dateInfo.month.toUpper();
        dc.setColor(energy, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 156, Graphics.FONT_XTINY, dateStr + "  " + _provider.formatTemp(data.tempC), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // 7. Giant chunky 5x7 pixel-art digital time with blinking colon
        var is24 = System.getDeviceSettings().is24Hour;
        var hour = now.hour;
        var amPm = "";
        if (!is24) {
            amPm = hour >= 12 ? "PM" : "AM";
            hour = hour % 12;
            if (hour == 0) {
                hour = 12;
            }
        }
        var sep = (now.sec % 2 == 0) ? ":" : " ";
        var timeStr = hour.format("%02d") + sep + now.min.format("%02d");
        PixelRenderer.drawPixelText(dc, timeStr, cx, 206, 10, 9, primary, shadow);

        // 8. Pixel skull crest flanking the seconds/AM-PM badge
        PixelRenderer.drawSprite(dc, PixelRenderer.SKULL_ICON, cx - 98, 247, 3, primary);
        if (_showSeconds) {
            PixelRenderer.drawPixelBox(dc, cx - 54, 245, 108, 26, border, null, 3);
            var secTag = now.sec.format("%02d") + (is24 ? " 24H" : " " + amPm);
            dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, 258, Graphics.FONT_XTINY, secTag, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
        PixelRenderer.drawSprite(dc, PixelRenderer.SKULL_ICON, cx + 71, 247, 3, primary);

        // 9. Classic RPG stepped-border dialog box for core stats
        var boxX = 72;
        var boxY = 282;
        var boxW = 310;
        var boxH = 68;
        PixelRenderer.drawPixelBox(dc, boxX, boxY, boxW, boxH, border, 0x05070D, 4);

        // Heart Rate cell
        PixelRenderer.drawSprite(dc, PixelRenderer.HEART_ICON, boxX + 26, boxY + 12, 4, heart);
        var hrVal = data.heartRate != null ? data.heartRate.toString() : "--";
        dc.setColor(primary, Graphics.COLOR_TRANSPARENT);
        dc.drawText(boxX + 40, boxY + 49, Graphics.FONT_SMALL, hrVal, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Body Battery cell
        PixelRenderer.drawSprite(dc, PixelRenderer.BOLT_ICON, boxX + 145, boxY + 10, 4, energy);
        var bbVal = data.bodyBattery != null ? data.bodyBattery.toString() : "--";
        dc.setColor(primary, Graphics.COLOR_TRANSPARENT);
        dc.drawText(boxX + 155, boxY + 49, Graphics.FONT_SMALL, bbVal, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Training Readiness / Sleep Score cell
        PixelRenderer.drawSprite(dc, PixelRenderer.STAR_ICON, boxX + 248, boxY + 10, 4, star);
        var trVal = data.trainingReadiness != null ? data.trainingReadiness.toString() : (data.sleepScore != null ? data.sleepScore.toString() : "--");
        dc.setColor(primary, Graphics.COLOR_TRANSPARENT);
        dc.drawText(boxX + 262, boxY + 49, Graphics.FONT_SMALL, trVal, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // 10. Steps XP segmented bar
        var stepFrac = clamp01(data.steps.toFloat() / data.stepGoal.toFloat());
        dc.setColor(muted, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx - 82, 368, Graphics.FONT_XTINY, "XP", Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        PixelRenderer.drawSegmentedBar(dc, cx - 72, 361, 10, 9, 12, 2, stepFrac, energy, track, border);
        dc.setColor(primary, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 50, 368, Graphics.FONT_XTINY, formatSteps(data.steps), Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        // 11. Twin 4-point sparkles flanking bottom status
        PixelRenderer.drawSprite(dc, PixelRenderer.SPARKLE_ICON, cx - 98, 388, 3, accent);
        var altStr = "--";
        if (data.altitudeM != null) {
            altStr = _useMeters ? (data.altitudeM as Float).format("%.0f") + "m" : ((data.altitudeM as Float) * 3.28084).format("%.0f") + "ft";
        }
        var envLine = (data.phoneConnected ? "BT" : "--") + "  " + data.sunriseStr + "  " + altStr;
        dc.setColor(muted, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 395, Graphics.FONT_XTINY, envLine, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        PixelRenderer.drawSprite(dc, PixelRenderer.SPARKLE_ICON, cx + 83, 388, 3, accent);
    }

    private function drawRetroAodView(
        dc as Dc,
        cx as Number,
        cy as Number,
        now as System.ClockTime,
        dateInfo as Gregorian.Info,
        data as WatchData
    ) as Void {
        var idx = now.min % 4;
        var ox = (_shiftOffsets[idx])[0];
        var oy = (_shiftOffsets[idx])[1];
        var scx = cx + ox;
        var scy = cy + oy;

        var is24 = System.getDeviceSettings().is24Hour;
        var hour = now.hour;
        if (!is24) {
            hour = hour % 12;
            if (hour == 0) {
                hour = 12;
            }
        }
        var timeStr = hour.format("%02d") + ":" + now.min.format("%02d");

        // Dim pixel skull crest + hollow pixel numerals stay well under the 10% AMOLED AOD pixel budget
        PixelRenderer.drawSprite(dc, PixelRenderer.SKULL_ICON, scx - 13, scy - 96, 3, 0x475569);
        PixelRenderer.drawHollowPixelText(dc, timeStr, scx, scy - 6, 10, 9, 0x64748B);

        var dateStr = dateInfo.day_of_week.toUpper() + " " + dateInfo.day.format("%02d");
        var hrStr = data.heartRate != null ? data.heartRate.toString() : "--";
        dc.setColor(0x475569, Graphics.COLOR_TRANSPARENT);
        dc.drawText(scx, scy + 68, Graphics.FONT_XTINY, dateStr + "  •  HR " + hrStr + "  •  " + data.batteryPct.toString() + "%", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // -------------------------------------------------------------------------
    // DEATH DRINKS RYE — LOGO EDITION (SMOOTH ANTI-ALIASED)
    // -------------------------------------------------------------------------
    private function drawLogoActiveView(
        dc as Dc,
        cx as Number,
        cy as Number,
        now as System.ClockTime,
        dateInfo as Gregorian.Info,
        data as WatchData
    ) as Void {
        var bone = 0xF1F5F9;
        var slate = 0x94A3B8;
        var tire = 0x334155;
        var spoke = 0x1E293B;
        var accent = _accentColor;

        // 1. Knobby MTB / gravel tire bezel + optional radial spokes
        LogoRenderer.drawTireWheel(dc, cx, cy, 200, 222, slate, tire, spoke, now.sec, _showSeconds ? accent : null, _showSpokes);

        // 2. Twin smooth curved rye / wheat stalks along lower-left and lower-right rim
        LogoRenderer.drawRyeStalks(dc, cx, cy, 178, slate, bone);

        // 3. Arched "DEATH DRINKS RYE" wordmark along the top inner rim
        LogoRenderer.drawArchedWordmark(dc, cx, cy, 180, "DEATH DRINKS RYE", bone);

        // 4. Three-peak mountain range with signature jagged center ridge
        LogoRenderer.drawMountains(dc, cx, 126, 0.92, bone, slate);

        // 5. Crisp date & temperature nestled below the mountain base
        var dateStr = dateInfo.day_of_week.toUpper() + " " + dateInfo.day.format("%02d") + " " + dateInfo.month.toUpper();
        dc.setColor(slate, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 146, Graphics.FONT_XTINY, dateStr + "  ·  " + _provider.formatTemp(data.tempC), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // 6. Clean bold digital time centered in the wheel hub
        var is24 = System.getDeviceSettings().is24Hour;
        var hour = now.hour;
        var amPm = "";
        if (!is24) {
            amPm = hour >= 12 ? "PM" : "AM";
            hour = hour % 12;
            if (hour == 0) {
                hour = 12;
            }
        }
        var timeStr = hour.format("%02d") + ":" + now.min.format("%02d");
        dc.setColor(bone, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 202, Graphics.FONT_NUMBER_THAI_HOT, timeStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // 7. Focal-point smooth skull emblem flanked by HR & Battery
        LogoRenderer.drawSkull(dc, cx, 294, 1.08, bone, bone);

        var hrVal = data.heartRate != null ? data.heartRate.toString() : "--";
        dc.setColor(slate, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx - 98, 282, Graphics.FONT_XTINY, "HR", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx - 98, 306, Graphics.FONT_SMALL, hrVal, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(slate, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 98, 282, Graphics.FONT_XTINY, "BAT", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 98, 306, Graphics.FONT_SMALL, data.batteryPct.toString() + "%", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // 8. Quiet bottom resort snowfall strip (or steps/alt fallback) flanked by twin 4-point sparkles
        var footer = "";
        if (_showSnowStrip) {
            footer = SnowStore.getCompactStrip();
        } else {
            var altStr = "--";
            if (data.altitudeM != null) {
                altStr = _useMeters ? (data.altitudeM as Float).format("%.0f") + "m" : ((data.altitudeM as Float) * 3.28084).format("%.0f") + "ft";
            }
            footer = formatSteps(data.steps) + " STP  ·  " + altStr;
        }
        dc.setColor(_showSnowStrip ? accent : slate, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 372, Graphics.FONT_XTINY, footer, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        LogoRenderer.drawSparkle(dc, cx - 78, 392, 8, bone);
        if (_showSeconds) {
            dc.setColor(slate, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, 392, Graphics.FONT_XTINY, now.sec.format("%02d") + (is24 ? "  24H" : "  " + amPm), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
        LogoRenderer.drawSparkle(dc, cx + 78, 392, 8, bone);
    }

    private function drawLogoAodView(
        dc as Dc,
        cx as Number,
        cy as Number,
        now as System.ClockTime,
        dateInfo as Gregorian.Info,
        data as WatchData
    ) as Void {
        var idx = now.min % 4;
        var ox = (_shiftOffsets[idx])[0];
        var oy = (_shiftOffsets[idx])[1];
        var scx = cx + ox;
        var scy = cy + oy;

        var is24 = System.getDeviceSettings().is24Hour;
        var hour = now.hour;
        if (!is24) {
            hour = hour % 12;
            if (hour == 0) {
                hour = 12;
            }
        }
        var timeStr = hour.format("%02d") + ":" + now.min.format("%02d");

        // Dim outline skull + minimal time stay well under the 10% AMOLED AOD pixel budget
        LogoRenderer.drawSkull(dc, scx, scy - 78, 0.72, 0x475569, null);

        dc.setColor(0x94A3B8, Graphics.COLOR_TRANSPARENT);
        dc.drawText(scx, scy + 10, Graphics.FONT_NUMBER_THAI_HOT, timeStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var dateStr = dateInfo.day_of_week.toUpper() + " " + dateInfo.day.format("%02d");
        var hrStr = data.heartRate != null ? data.heartRate.toString() : "--";
        dc.setColor(0x475569, Graphics.COLOR_TRANSPARENT);
        dc.drawText(scx, scy + 84, Graphics.FONT_XTINY, dateStr + "  ·  HR " + hrStr + "  ·  " + data.batteryPct.toString() + "%", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function formatSteps(steps as Number) as String {
        if (steps >= 1000) {
            return (steps / 1000.0).format("%.1f") + "k";
        }
        return steps.toString();
    }

    private function clamp01(v as Float) as Float {
        if (v < 0.0) {
            return 0.0;
        }
        if (v > 1.0) {
            return 1.0;
        }
        return v;
    }
}
