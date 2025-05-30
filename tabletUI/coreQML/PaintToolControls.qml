/* Krita - PaintToolControls.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: controlsArea
    property int controlSize: 7 * SharedProps.buttonSize
    property var paintControlComponents: [
        "ControlOpacity.qml",
        "ControlFlow.qml",
        "ControlSize.qml",
        "ControlBlendingMode.qml"
    ]

    property list<int> selectedControls: ["0", "2", "3", "1"]

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        width: childrenRect.width
        spacing: SharedProps.margins
        Repeater {
            model: Math.max(1,
                   Math.min(4,
                   Math.floor(controlsArea.width /
                    (controlsArea.controlSize + SharedProps.margins))))
            delegate: Item {
                id: controlItem
                width: controlsArea.controlSize
                height: SharedProps.buttonSize
                required property int index

                SimpleButton {
                    id: controlSelector
                    anchors.left: parent.left
                    anchors.top: parent.top
                    icon.source: "../images/newIcons/" + SharedProps.themePrefix + "dropdownArrow.svg"
                    onClicked: buttonMenu.forceActiveFocus();

                    PopUpMenuPanel {
                        id: buttonMenu
                        anchors.top: parent.bottom
                        anchors.left: parent.left
                        maxHeight: 5 * SharedProps.buttonSize
                        menuFunctions: {
                            "selectOpacity": function() {
                                buttonMenu.focus = false;
                                controlsArea.selectedControls[controlItem.index] = 0;
                            },
                            "selectFlow": function() {
                                buttonMenu.focus = false;
                                controlsArea.selectedControls[controlItem.index] = 1;
                            },
                            "selectSize": function() {
                                buttonMenu.focus = false;
                                controlsArea.selectedControls[controlItem.index] = 2;
                            },
                            "selectBlendingMode": function() {
                                buttonMenu.focus = false;
                                controlsArea.selectedControls[controlItem.index] = 3;
                            }
                        }
                        menuModel: ListModel {
                            ListElement {
                                isSpacer: false
                                text: qsTr("Opacity")
                                trigger: "selectOpacity"
                            }
                            ListElement {
                                isSpacer: false
                                text: qsTr("Flow")
                                trigger: "selectFlow"
                            }
                            ListElement {
                                isSpacer: false
                                text: qsTr("Size")
                                trigger: "selectSize"
                            }
                            ListElement {
                                isSpacer: false
                                text: qsTr("Blending mode")
                                trigger: "selectBlendingMode"
                            }
                        }
                    }

                    Loader {
                        id: paintControlsLoader
                        anchors.left: controlSelector.right
                        anchors.top: parent.top
                        width: 6 * SharedProps.buttonSize
                        height: parent.height
                        source: controlsArea.paintControlComponents[controlsArea.selectedControls[controlItem.index]]
                    }
                }
            }
        }
    }
}
