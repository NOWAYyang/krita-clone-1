/* Krita - FileMenuPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

Rectangle {
    id: fileMenuPanel
    visible: false
    color: SharedProps.selectedPalette.base
    width: SharedProps.buttonSize * 5
    height: SharedProps.buttonSize * 6 + SharedProps.defaultBorderWidth * 2
                + SharedProps.margins * 2 // 6 button lines and 2 spacers
    anchors.top: topBar.bottom

    MouseArea {
        anchors.fill: parent
    }

    property var menuFunctions: {
        "newFile": function() { canvasScreen.openPanel(dialogCreate); },
        "openFile": function() { console.log("Open file selector"); },
        "saveFile": function() { console.log("Save file"); },
        "saveAsFile": function() { console.log("Open save file dialog"); },
        "saveIncremental": function() { console.log("Save incremental"); },
        "closeFile": function() { canvasScreen.closeFile(); }
    }

    ListModel {
        id: fileMenuModel

        ListElement {
            isSpacer: false
            text: qsTr("New...")
            trigger: "newFile"
        }
        ListElement {
            isSpacer: false
            text: qsTr("Open...")
            trigger: "openFile"
        }
        ListElement {
            isSpacer: true
            text: ""
            trigger: ""
        }
        ListElement {
            isSpacer: false
            text: qsTr("Save")
            trigger: "saveFile"
        }
        ListElement {
            isSpacer: false
            text: qsTr("Save as...")
            trigger: "saveAsFile"
        }
        ListElement {
            isSpacer: false
            text: qsTr("Save incremental")
            trigger: "saveIncremental"
        }
        ListElement {
            isSpacer: true
            text: ""
            trigger: ""
        }
        ListElement {
            isSpacer: false
            text: "Close"
            trigger: "closeFile"
        }
    }

    ListView {
        anchors.fill: parent
        anchors.topMargin: SharedProps.margins
        anchors.bottomMargin: SharedProps.margins
        clip: true
        model: fileMenuModel
        delegate: Rectangle {
            id: listItem
            required property bool isSpacer
            required property string text
            required property string trigger

            width: parent.width
            height: isSpacer ? SharedProps.defaultBorderWidth : SharedProps.buttonSize
            color: isSpacer || menuClick.pressed ? SharedProps.selectedPalette.accent :
                                    SharedProps.selectedPalette.base

            MouseArea {
                id: menuClick
                anchors.fill: parent
                enabled: !listItem.isSpacer
                onClicked: {
                    canvasScreen.closeOpenedPanel();
                    fileMenuPanel.menuFunctions[listItem.trigger]();
                }
            }

            DefaultLabel {
                visible: !listItem.isSpacer
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: SharedProps.margins
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                text: listItem.text
            }
        }
    }
}
