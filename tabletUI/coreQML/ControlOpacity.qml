/* Krita - ControlOpacity.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: controlOpacity
    TextSlider {
        id: controlSlider
        anchors.left: parent.left
        anchors.top: parent.top
        width: parent.width - SharedProps.buttonSize
        text: qsTr("Opacity: %1").arg(value)
        from: 0
        to: 100
        enabled: true
        value: SharedProps.brushPresetOpacity

        onValueChanged: {
            SharedProps.brushPresetOpacity = value;
        }
    }

    SimpleButton {
        id: gridButton
        anchors.left: controlSlider.right
        anchors.top: parent.top
        icon.source: "../images/newIcons/" + SharedProps.themePrefix + "opacityGrid.svg"
        onClicked: {
            if(!opacityGrid.visible) {
                opacityGrid.showMenu();
            } else {
                opacityGrid.hideMenu();
            }
        }
    }

    PopUpGridPanel {
        id: opacityGrid
        parent: gridButton
        y: parent.height
        x: (-width + parent.width) * 0.5
        width: 5 * menuGridView.cellWidth + 2 * SharedProps.smallMargins
        height: 4 * menuGridView.cellHeight + 2 * SharedProps.smallMargins

        menuModel: ListModel {
            ListElement {
                text: "5"
            }
            ListElement {
                text: "10"
            }
            ListElement {
                text: "15"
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
                text: "45"
            }
            ListElement {
                text: "50"
            }
            ListElement {
                text: "55"
            }
            ListElement {
                text: "60"
            }
            ListElement {
                text: "65"
            }
            ListElement {
                text: "70"
            }
            ListElement {
                text: "75"
            }
            ListElement {
                text: "80"
            }
            ListElement {
                text: "85"
            }
            ListElement {
                text: "90"
            }
            ListElement {
                text: "95"
            }
            ListElement {
                text: "100"
            }
        }

        menuFunctions: {
            "setOpacity": function(_opacity) {
                SharedProps.brushPresetOpacity = _opacity;
                opacityGrid.hideMenu();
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
                property real opacityValue: parseFloat(gridItem.text)

                function clicked() {
                    opacityGrid.menuFunctions["setOpacity"](parseFloat(gridItem.text)); // qmllint disable unqualified
                }

                SimpleButton {
                    Rectangle {
                        id: opacityValue
                        anchors.fill: parent
                        anchors.margins: SharedProps.smallMargins
                        radius: width
                        color: SharedProps.selectedPalette.text
                        opacity: gridItem.opacityValue * 0.01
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
