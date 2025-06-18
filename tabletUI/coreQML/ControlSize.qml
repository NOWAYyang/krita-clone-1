/* Krita - ControlSize.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Item {
    id: controlSize
    TextSlider {
        id: controlSlider
        anchors.left: parent.left
        anchors.top: parent.top
        width: parent.width - SharedProps.buttonSize
        text: qsTr("Size: %1").arg(SharedProps.brushPresetSize)
        from: 0.1
        to: 10 //~Math.pow(1000, 1/3), for a max size of 1000px
        stepSize: 0.1
        enabled: true
        value: dividedValue

        property real dividedValue: Math.pow(SharedProps.brushPresetSize, 1/3)
        property real multipliedValue: 1

        onVisualPositionChanged: {
            multipliedValue = Math.pow(value, 3).toFixed(2);
            SharedProps.brushPresetSize = Math.min(1000, Math.max(0.1, multipliedValue));
        }
    }

    SimpleButton {
        id: gridButton
        anchors.left: controlSlider.right
        anchors.top: parent.top
        icon.source: "../images/newIcons/" + SharedProps.themePrefix + "sizeGrid.svg"
        onClicked: {
            if(!sizeGrid.visible) {
                sizeGrid.showMenu();
            } else {
                sizeGrid.hideMenu();
            }
        }
    }

    PopUpGridPanel {
        id: sizeGrid
        parent: gridButton
        y: parent.height
        x: (-width + parent.width) * 0.5
        width: 5 * menuGridView.cellWidth + 2 * SharedProps.smallMargins
        height: 4.3 * menuGridView.cellHeight + 2 * SharedProps.smallMargins

        menuModel: ListModel {
            ListElement {
                text: "1"
            }
            ListElement {
                text: "1.5"
            }
            ListElement {
                text: "2"
            }
            ListElement {
                text: "2.5"
            }
            ListElement {
                text: "3"
            }
            ListElement {
                text: "3.5"
            }
            ListElement {
                text: "4"
            }
            ListElement {
                text: "5"
            }
            ListElement {
                text: "6"
            }
            ListElement {
                text: "7"
            }
            ListElement {
                text: "8"
            }
            ListElement {
                text: "9"
            }
            ListElement {
                text: "10"
            }
            ListElement {
                text: "12"
            }
            ListElement {
                text: "14"
            }
            ListElement {
                text: "16"
            }
            ListElement {
                text: "20"
            }
            ListElement {
                text: "25"
            }
            ListElement {
                text: "30"
            }
            ListElement {
                text: "35"
            }
            ListElement {
                text: "40"
            }
            ListElement {
                text: "50"
            }
            ListElement {
                text: "60"
            }
            ListElement {
                text: "70"
            }
            ListElement {
                text: "80"
            }
            ListElement {
                text: "100"
            }
            ListElement {
                text: "120"
            }
            ListElement {
                text: "160"
            }
            ListElement {
                text: "200"
            }
            ListElement {
                text: "250"
            }
            ListElement {
                text: "300"
            }
            ListElement {
                text: "350"
            }
            ListElement {
                text: "400"
            }
            ListElement {
                text: "450"
            }
            ListElement {
                text: "500"
            }
        }

        menuFunctions: {
            "setSize": function(_size) {
                SharedProps.brushPresetSize = _size;
                sizeGrid.hideMenu();
            }
        }

        menuGridView {
            cellWidth: SharedProps.buttonSize
            cellHeight: SharedProps.buttonSize + SharedProps.labelHeight
            delegate: Item {
                id: gridItem
                width: GridView.view.cellWidth // qmllint disable missing-property
                height: GridView.view.cellHeight // qmllint disable missing-property

                required property string text
                property real sizeValue: parseFloat(gridItem.text)

                function clicked() {
                    sizeGrid.menuFunctions["setSize"](parseFloat(gridItem.text)); // qmllint disable unqualified
                }

                SimpleButton {
                    Rectangle {
                        id: opacityValue
                        anchors.centerIn: parent
                        anchors.margins: SharedProps.smallMargins
                        width: Math.min((SharedProps.buttonSize - SharedProps.margins),
                                        gridItem.sizeValue)
                        height: width
                        radius: width
                        color: SharedProps.selectedPalette.text
                    }
                    onClicked: {
                        gridItem.clicked();
                    }
                }

                DefaultLabel {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    text: gridItem.text
                }
            }
        }
    }
}
