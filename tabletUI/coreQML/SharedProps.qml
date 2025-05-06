/* Krita - SharedProps.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma Singleton
import QtQuick

QtObject {

    // Set default screen values, but they are actually set on application start.
    property int screenWidth: 1920
    property int screenHeight: 1080
    property real pixelDensity: 5 // per mm
    // Value to make sure we can fit at least 10 buttons, or actully 9 + margins, on any side.
    readonly property real maxButtonSize: Math.min(screenWidth, screenHeight) * 0.1
    // Value for buttons of 1cm according to given screen pixelDensity
    readonly property real idealButtonSize: pixelDensity * 10

    property bool isDarkTheme: true
    readonly property Palette selectedPalette: isDarkTheme ? kritaDark : kritaBright
    readonly property string themePrefix: isDarkTheme ? "light_" : "dark_"

    // max value for scale slider, rounded to first decimal
    readonly property real maxScaleFactorAllowed: Math.max(1,
        Math.round(Math.min(screenWidth, screenHeight) / (idealButtonSize * 10) * 10) / 10)
    property real scaleFactor: 1 // Controled by the scale slider for user customization.
    readonly property int baseButtonSize: Math.min(maxButtonSize, idealButtonSize)
    readonly property int buttonSize: baseButtonSize * scaleFactor
    readonly property int smallMargins: baseButtonSize * 0.125
    readonly property int margins: baseButtonSize * 0.25
    readonly property int mediumMargins: baseButtonSize * 0.5
    readonly property int bigMargins: baseButtonSize

    readonly property int labelSize: buttonSize * 0.5
    readonly property int defaultRadius: baseButtonSize * 0.125
    readonly property int defaultBorderWidth: Math.ceil(baseButtonSize * 0.03)

    property bool panelLeftSide: true

    readonly property Palette kritaDark: Palette {
        accent: "#4a4a4a"
        base: "#383838"
        light: "#4a4a4a"
        text: "#C0C0C0"
        highlightedText: "#f2f2f2"
        highlight: "#53728E"
        window: "#7f7f7f"
    }

    readonly property Palette kritaBright: Palette {
        accent: "#dadada"
        base: "#f4f4f4"
        light: "#ffffff"
        text: "#343434"
        highlightedText: "#232323"
        highlight: "#3daee9"
        window: "#7f7f7f"
    }
}
