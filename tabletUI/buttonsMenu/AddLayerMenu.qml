/* Krita - AddLayerMenu.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

PopUpMenuPanel {
    id: addLayerMenu
    menuFunctions: {
        "paintLayer": function() {
            console.log("Add Paint Layer");
        },
        "groupLayer": function() {
            console.log("Add Group Layer");
        },
        "cloneLayer": function() {
            console.log("Add Clone Layer");
        },
        "vectorLayer": function() {
            console.log("Add Vector Layer");
        },
        "filterLayer": function() {
            console.log("Add Filter Layer");
        },
        "fillLayer": function() {
            console.log("Add Fill Layer");
        },
        "fileLayer": function() {
            console.log("Add File Layer");
        },
        "transparencyMask": function() {
            console.log("Add Transparency Mask");
        },
        "filterMask": function() {
            console.log("Add Filter Mask");
        },
        "colorOverlayMask": function() {
            console.log("Add Color Overlay Mask");
        },
        "colorizeMask": function() {
            console.log("Add Colorize Mask");
        },
        "transformMask": function() {
            console.log("Add Transform Mask");
        },
        "localSelection": function() {
            console.log("Add Local Selection");
        }
    }
    menuModel: ListModel {
        ListElement {
            hasSpacer: false
            text: qsTr("Add Paint Layer")
            trigger: "paintLayer"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Add Group Layer")
            trigger: "groupLayer"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Add Clone Layer")
            trigger: "cloneLayer"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Add Vector Layer")
            trigger: "vectorLayer"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Add Filter Layer")
            trigger: "filterLayer"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Add Fill Layer")
            trigger: "fillLayer"
        }
        ListElement {
            hasSpacer: true
            text: qsTr("Add File Layer")
            trigger: "fileLayer"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Add Transparency Mask")
            trigger: "transparencyMask"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Add Filter Mask")
            trigger: "filterMask"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Add Color Overlay Mask")
            trigger: "colorOverlayMask"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Add Colorize Mask")
            trigger: "colorizeMask"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Add Transform Mask")
            trigger: "transformMask"
        }
        ListElement {
            hasSpacer: false
            text: qsTr("Add Local Selection")
            trigger: "localSelection"
        }
    }
}
