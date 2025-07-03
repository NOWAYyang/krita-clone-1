/* Krita - SwatchGroup.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

QtObject {
    property string groupTitle: qsTr("Root Group") // Default name for the first/root group
    property int rows: 1
    property list<Swatch> swatches: []
}

