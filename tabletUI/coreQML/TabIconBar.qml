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
    property int buttonWidth: (tabIconBar.width + SharedProps.margins) / tabIconBar.tabIconList.length - SharedProps.margins

    Repeater {
        model: tabIconBar.tabIconList
        delegate: TabIconButton {
            width: tabIconBar.buttonWidth
            checked: index === tabIconBar.currentIndex
            onClicked: {
                tabIconBar.currentIndex = index;
            }
        }
    }
}
