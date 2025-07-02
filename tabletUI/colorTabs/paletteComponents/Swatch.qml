/* Krita - Swatch.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

QtObject {
    property string swatchId: ""
    property string swatchName: ""
    property color swatchColor: "#00000000" // transparent
    property bool isSpot: false
    property bool selected: false
}
