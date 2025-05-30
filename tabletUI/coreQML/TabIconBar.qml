/* Krita - TabIconBar.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick

Row {
    id: tabIconBar
    height: SharedProps.buttonSize
    width: parent.width
    anchors.horizontalCenter: parent.horizontalCenter
    spacing: SharedProps.margins

    property int currentIndex: 0
    property list<string> tabIconList: undefined

    Repeater {
        model: tabIconBar.tabIconList
        delegate: TabIconButton {
            width: (tabIconBar.width + SharedProps.margins) / tabIconBar.tabIconList.length - SharedProps.margins
            checked: index === tabIconBar.currentIndex
            onClicked: {
                tabIconBar.currentIndex = index;
            }
        }
    }
}
