/* Krita - ZoomToolOptions.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
pragma ComponentBehavior: Bound
import QtQuick
import "../../coreQML"

Item {
    id: zoomToolOptions
    width: parent.width
    height: childrenRect.height

    Row {
        width: parent.width
        height: SharedProps.buttonSize
        spacing: SharedProps.margins

        TabIconBar {
            id: modeBar
            width: tabIconList.length * SharedProps.buttonSize + SharedProps.smallMargins
            buttonWidth: SharedProps.buttonSize
            spacing: SharedProps.smallMargins
            currentIndex: SharedProps.zoomToolOptions.zoomMode ? 0 : 1 // qmllint disable missing-property

            function setIndex(_index) {
                if(_index === 0) {
                    SharedProps.zoomToolOptions.zoomMode = true;
                } else {
                    SharedProps.zoomToolOptions.zoomMode = false;
                }
            }

            tabIconList: [
                "../images/copies/" + SharedProps.themePrefix + "zoom-in.svg",
                "../images/copies/" + SharedProps.themePrefix + "zoom-out.svg",
            ]
        }

        DefaultLabel {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - modeBar.width - SharedProps.margins
            horizontalAlignment: Text.AlignLeft
            text: modeBar.currentIndex === 0 ? qsTr("Zoom In") : qsTr("Zoom Out")
        }
    }
}
