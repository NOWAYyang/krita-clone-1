/* Krita - PaletteObject.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

QtObject {
    property string title: ""
    property int columns: 1
    property list<SwatchGroup> groups: []
}
