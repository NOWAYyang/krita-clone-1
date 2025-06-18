/* Krita - FileButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

SimpleButton {
    icon.source: "../images/copies/" + SharedProps.themePrefix + "document-new.svg"

    onClicked: {
        if(!fileMenuPanel.visible) {
            canvasScreen.closeOpenedPanel(); // qmllint disable unqualified
            fileMenuPanel.showMenu();
        } else {
            fileMenuPanel.hideMenu();
        }
    }

    PopUpMenuPanel {
        id: fileMenuPanel
        y: parent.height
        maxHeight: SharedProps.screenHeight - 2 * SharedProps.buttonSize
        menuFunctions: {
            "newFile": function() {
                dialogLoader.source = "dialogs/DialogCreate.qml";
            },
            "openFile": function() {
                console.log("Open file selector");
            },
            "saveFile": function() {
                console.log("Save file");
            },
            "saveAsFile": function() {
                console.log("Open save file dialog");
            },
            "saveIncremental": function() {
                console.log("Save incremental");
            },
            "closeFile": function() {
                canvasScreen.closeFile();
            }
        }

        menuModel: ListModel {
            ListElement {
                hasSpacer: false
                text: qsTr("New...")
                trigger: "newFile"
            }
            ListElement {
                hasSpacer: true
                text: qsTr("Open...")
                trigger: "openFile"
            }
            ListElement {
                hasSpacer: false
                text: qsTr("Save")
                trigger: "saveFile"
            }
            ListElement {
                hasSpacer: false
                text: qsTr("Save as...")
                trigger: "saveAsFile"
            }
            ListElement {
                hasSpacer: true
                text: qsTr("Save incremental")
                trigger: "saveIncremental"
            }
            ListElement {
                hasSpacer: false
                text: "Close"
                trigger: "closeFile"
            }
        }
    }
}
