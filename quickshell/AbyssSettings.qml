pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property alias fadeWidth: adapter.fadeWidth
    property alias pillWidth: adapter.pillWidth
    property alias pillHeight: adapter.pillHeight
    property alias edgeGap: adapter.edgeGap
    property alias coreOpacity: adapter.coreOpacity
    property alias edgeOpacity: adapter.edgeOpacity
    property alias gradientCurve: adapter.gradientCurve
    property alias barCurve: adapter.barCurve
    property alias barWidthFactor: adapter.barWidthFactor
    property alias hoverScale: adapter.hoverScale
    property alias hoverCurve: adapter.hoverCurve
    property alias animationMs: adapter.animationMs
    property alias pushWindows: adapter.pushWindows
    property alias pillClockPx: adapter.pillClockPx
    property alias barClockPx: adapter.barClockPx
    property alias barContentWidth: adapter.barContentWidth
    property alias colorMode: adapter.colorMode
    property alias accentColor: adapter.accentColor
    property alias contentPadding: adapter.contentPadding
    property alias contentGap: adapter.contentGap
    property alias batteryLowPercent: adapter.batteryLowPercent
    property alias batteryCriticalPercent: adapter.batteryCriticalPercent
    property alias batteryPulse: adapter.batteryPulse
    property alias powerAutoSwitch: adapter.powerAutoSwitch
    property alias ecoAutoPercent: adapter.ecoAutoPercent
    property alias idleScreenOffSeconds: adapter.idleScreenOffSeconds
    property alias idleLockSeconds: adapter.idleLockSeconds
    property alias locationQuery: adapter.locationQuery
    property alias ipFallback: adapter.ipFallback
    property alias temperatureUnit: adapter.temperatureUnit
    property alias weatherRefreshMinutes: adapter.weatherRefreshMinutes
    property alias barWeatherPx: adapter.barWeatherPx
    property alias batteryFullPercent: adapter.batteryFullPercent
    property alias batteryMediumPercent: adapter.batteryMediumPercent
    property alias cubePathColor: adapter.cubePathColor
    property alias cubePathLength: adapter.cubePathLength
    property alias cubeLetterOutline: adapter.cubeLetterOutline
    property alias batteryChargePulse: adapter.batteryChargePulse
    property alias pillIconPx: adapter.pillIconPx
    property alias barIconPx: adapter.barIconPx
    property alias batteryDebug: adapter.batteryDebug
    property alias iconGap: adapter.iconGap
    property alias capsulePadding: adapter.capsulePadding
    property alias capsuleOpacity: adapter.capsuleOpacity
    property alias volumeStep: adapter.volumeStep
    property alias volumeMaxPercent: adapter.volumeMaxPercent
    property alias brightnessStep: adapter.brightnessStep
    property alias brightnessMin: adapter.brightnessMin
    property alias workspaceCount: adapter.workspaceCount
    property alias wallpaperPath: adapter.wallpaperPath
    property alias wallpaperFill: adapter.wallpaperFill
    property alias powerMenuEdgeWidth: adapter.powerMenuEdgeWidth
    property alias powerMenuFlame: adapter.powerMenuFlame
    property alias powerMenuAnimate: adapter.powerMenuAnimate
    property alias popupWidth: adapter.popupWidth
    property alias popupGap: adapter.popupGap
    property alias wifiWeakPercent: adapter.wifiWeakPercent
    property alias networkListRows: adapter.networkListRows
    property alias capsuleRadius: adapter.capsuleRadius

    property alias powerMenuScale: adapter.powerMenuScale
    property alias powerMenuBlur: adapter.powerMenuBlur
    property alias orbSizePercent: adapter.orbSizePercent
    property alias orbGrowMs: adapter.orbGrowMs
    property alias orbMorph: adapter.orbMorph
    property alias orbSpeed: adapter.orbSpeed
    property alias orbBackdrop: adapter.orbBackdrop
    property alias orbAuraColor: adapter.orbAuraColor
    property alias orbRimColor: adapter.orbRimColor
    property alias orbFillQuality: adapter.orbFillQuality
    property alias powerMenuImage: adapter.powerMenuImage
    property alias powerMenuConfirm: adapter.powerMenuConfirm
    property alias lockShowWeather: adapter.lockShowWeather
    property alias lockShowCity: adapter.lockShowCity
    property alias lockShowMedia: adapter.lockShowMedia
    property alias lockShowMediaTitles: adapter.lockShowMediaTitles
    property alias lockShowAway: adapter.lockShowAway
    property alias usbSentry: adapter.usbSentry
    property alias usbToastSeconds: adapter.usbToastSeconds
    property alias powerCut: adapter.powerCut
    property alias powerCutEco: adapter.powerCutEco
    property alias portToast: adapter.portToast
    property alias portToastSeconds: adapter.portToastSeconds
    property alias portToastScanSeconds: adapter.portToastScanSeconds
    property alias portWatcher: adapter.portWatcher
    property alias portRefreshSeconds: adapter.portRefreshSeconds
    property alias pasteGuard: adapter.pasteGuard
    property alias pasteGuardToastSeconds: adapter.pasteGuardToastSeconds
    property alias orbFillTint: adapter.orbFillTint
    property alias orbFillEdge: adapter.orbFillEdge
    property alias orbEyeLeftColor: adapter.orbEyeLeftColor
    property alias orbEyeRightColor: adapter.orbEyeRightColor
    property alias quoteShow: adapter.quoteShow
    property alias quoteText: adapter.quoteText
    property alias quoteCorner: adapter.quoteCorner
    property alias quoteSize: adapter.quoteSize
    property alias quoteColor: adapter.quoteColor
    property alias quoteFont: adapter.quoteFont
    property alias quoteShadow: adapter.quoteShadow
    property alias pillEndPadding: adapter.pillEndPadding
    property alias dataDailyLimitMB: adapter.dataDailyLimitMB
    property alias dataMonthlyLimitMB: adapter.dataMonthlyLimitMB

      

    FileView {
        path: Quickshell.env("HOME") + "/.config/abyss/settings.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: adapter
            property int fadeWidth: 12
            property int pillWidth: 40
            property int pillHeight: 280
            property int edgeGap: 16
            property real coreOpacity: 1.0
            property real edgeOpacity: 0.0
            property real gradientCurve: 1.4
            property real barCurve: 0.7
            property real barWidthFactor: 2.5
            property real hoverScale: 1.2
            property real hoverCurve: 0.9
            property int animationMs: 550
            property bool pushWindows: false
            property int pillClockPx: 16
            property int barClockPx: 30
            property int barContentWidth: 64
            property string colorMode: "fixed"
            property string accentColor: "#4da3ff"
            property int contentPadding: 4
            property int contentGap: 14
            property int batteryLowPercent: 20
            property int batteryCriticalPercent: 10
            property bool batteryPulse: true
            property bool powerAutoSwitch: true
            property int ecoAutoPercent: 20
            property int idleScreenOffSeconds: 180
            property int idleLockSeconds: 300
            property string locationQuery: "Lilongwe"
            property bool ipFallback: true
            property string temperatureUnit: "celsius"
            property int weatherRefreshMinutes: 15
            property int barWeatherPx: 26
            property int batteryFullPercent: 60
            property int batteryMediumPercent: 50
            property string cubePathColor: "#1e90ff"
            property real cubePathLength: 2.0
            property string cubeLetterOutline: ""
            property bool batteryChargePulse: true
            property int pillIconPx: 20
            property int barIconPx: 26
            property string batteryDebug: ""
            property int iconGap: 8
            property int capsulePadding: 6
            property real capsuleOpacity: 0.08
            property int volumeStep: 2
            property int volumeMaxPercent: 100
            property int brightnessStep: 5
            property int brightnessMin: 1
            property int workspaceCount: 5
            property string wallpaperPath: ""
            property string wallpaperFill: "cover"
            property int powerMenuEdgeWidth: 110
            property int powerMenuFlame: 60
            property bool powerMenuAnimate: true
            property int popupWidth: 220
            property int popupGap: 8
            property int wifiWeakPercent: 50
            property int networkListRows: 6
            property int capsuleRadius: 18
            
            property real powerMenuScale: 0.8
            property real powerMenuBlur: 0.35
            property real orbSizePercent: 70
            property int orbGrowMs: 700
            property real orbMorph: 1.0
            property int orbSpeed: 1
            property real orbBackdrop: 0.3
            property string orbAuraColor: "#8a2be2"
            property string orbRimColor: "#b36bff"
            property real orbFillQuality: 0.5
            property string powerMenuImage: "~/.config/abyss/power-menu.jpg"
            property bool powerMenuConfirm: true
            property bool lockShowWeather: true
            property bool lockShowCity: true
            property bool lockShowMedia: true
            property bool lockShowMediaTitles: false
            property bool lockShowAway: true
            property bool usbSentry: true
            property int usbToastSeconds: 15
            property bool powerCut: true
            property bool powerCutEco: true
            property bool portToast: true
            property int portToastSeconds: 12
            property int portToastScanSeconds: 15
            property bool portWatcher: true
            property int portRefreshSeconds: 5
            property bool pasteGuard: true
            property int pasteGuardToastSeconds: 12
            property string orbFillTint: "#8a2be2"
            property string orbFillEdge: "#b36bff"
            property string orbEyeLeftColor: "#8f5bff"
            property string orbEyeRightColor: "#ff3b3b"
            property bool quoteShow: true
            property string quoteText: "Never Settle"
            property string quoteCorner: "bottom-right"
            property int quoteSize: 32
            property string quoteColor: "#ffffff"
            property string quoteFont: ""
            property bool quoteShadow: true
            property int pillEndPadding: 10
            property int dataDailyLimitMB: 0
            property int dataMonthlyLimitMB: 0
             
             
        }
    }
}
