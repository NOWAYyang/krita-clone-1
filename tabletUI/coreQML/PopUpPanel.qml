/* Krita - PopUpPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Rectangle {
    id: popUpPanel
    color: SharedProps.selectedPalette.base
    width: SharedProps.panelWidth
    visible: false

    property bool centeredPanel: false

    states: [
        State {
            name: "leftPanel"
            when: SharedProps.panelLeftSide && !popUpPanel.centeredPanel
            AnchorChanges {
                target: popUpPanel
                anchors.left: popUpPanel.parent.left
                anchors.right: undefined
                anchors.horizontalCenter: undefined
            }
        },
        State {
            name: "rightPanel"
            when: !SharedProps.panelLeftSide && !popUpPanel.centeredPanel
            AnchorChanges {
                target: popUpPanel
                anchors.left: undefined
                anchors.right: popUpPanel.parent.right
                anchors.horizontalCenter: undefined
            }
        },
        State {
            name: "centeredPanel"
            when: popUpPanel.centeredPanel
            AnchorChanges {
                target: popUpPanel
                anchors.left: undefined
                anchors.right: undefined
                anchors.horizontalCenter: popUpPanel.parent.horizontalCenter
            }
        }
    ]

    property string title: ""
    property alias sourceComponent: panelLoader.sourceComponent

    signal previous(Item popUpPanel)
    signal closed()

    // Default to close on previous
    onPrevious: (popUpPanel) => {
        popUpPanel.closed();
    }

    // Default close panel
    onClosed: {
        popUpPanel.visible = false;
    }

    // click on panel
    MouseArea {
        anchors.fill: parent
    }

    SimpleButton {
        id: previousButton
        anchors {
            top: parent.top
            left: parent.left
            margins: SharedProps.margins
        }
        icon.source: "../images/newIcons/" + SharedProps.themePrefix + "back.svg"
        onClicked: popUpPanel.previous(popUpPanel)
    }

    DefaultLabel {
        id: panelTitle
        text: popUpPanel.title
        anchors {
            left: previousButton.right
            right: closeButton.left
            margins: SharedProps.smallMargins
            verticalCenter: previousButton.verticalCenter
        }
    }

    SimpleButton {
        id: closeButton
        anchors {
            top: parent.top
            right: parent.right
            margins: SharedProps.margins
        }
        icon.source: "../images/newIcons/" + SharedProps.themePrefix + "closePanel.svg"
        onClicked: popUpPanel.closed()
    }

    Loader {
        id: panelLoader
        anchors.top: previousButton.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: SharedProps.margins
        anchors.topMargin: SharedProps.smallMargins
        sourceComponent: popUpPanel.sourceComponent
    }
}
