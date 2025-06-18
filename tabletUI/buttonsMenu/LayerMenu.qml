/* Krita - LayerMenu.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

// Content from layer menu in desktop app,
// but limited to actions not already in the layer panel buttons or in layer properties page.

PopUpMenuPanel {
    id: layerMenu
    menuFunctions: {
        "cutLayer": function() {
            console.log("Cut selected layer(s)...");
        },
        "copyLayer": function() {
            console.log("Copy selected layer(s)...");
        },
        "pasteLayer": function() {
            console.log("Paste layer(s)...");
        },
        "mergeLayer": function() {
            console.log("Merge layer(s)...");
        },
        "newFromVisible": function() {
            console.log("New layer from visible...");
        },
        "flattenImage": function() {
            console.log("Flatten image...");
        },
        "flattenLayer": function() {
            console.log("Flatten layer...");
        }
    }
    menuModel: ListModel {
        ListElement {
            hasSpacer: false
            text: qsTr("Cut Layer")
            trigger: "cutLayer"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Copy Layer")
            trigger: "copyLayer"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Paste Layer")
            trigger: "pasteLayer"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Merge with Layer Below")
            trigger: "mergeLayer"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("New Layer From Visible")
            trigger: "newFromVisible"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Flatten image")
            trigger: "flattenImage"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Flatten Layer")
            trigger: "flattenLayer"
        }
    }
}
