/* Krita - EditSwatchPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"
import "../colorTabs/paletteComponents"

PopUpPanel {
    id: editSwatchPanel
    title: qsTr("Edit Color Swatch")
    sourceComponent: editSwatchPanelComponent
    visible: true
    isChildPanel: true

    property Swatch selectedSwatch: Swatch {}

    Component {
        id: editSwatchPanelComponent

        Flickable {
            id: panelFlickable
            contentWidth: width
            contentHeight: Math.max(childrenRect.height, height)
            pixelAligned: true
            clip: true

            Column {
                id: panelColumn
                width: parent.width
                height: childrenRect.height
                spacing: SharedProps.margins
                anchors.verticalCenter: parent.verticalCenter

                property int halfWidth: width * 0.5 - SharedProps.margins

                Row {
                    id: idRow
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: panelColumn.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Swatch ID:")
                    }

                    SimpleTextField {
                        id: idField
                        width: panelColumn.halfWidth
                        text: editSwatchPanel.selectedSwatch.swatchId
                        dialogTitle: qsTr("Enter Color Swatch ID")
                        placeholder: qsTr("ID")
                        // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
                        inputRexExp: "^\\S.*"

                        onTextChanged: {
                            editSwatchPanel.selectedSwatch.swatchId = text;
                        }
                    }
                }

                Row {
                    id: nameRow
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: panelColumn.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Swatch Name:")
                    }

                    SimpleTextField {
                        id: nameField
                        width: panelColumn.halfWidth
                        text: editSwatchPanel.selectedSwatch.swatchName
                        dialogTitle: qsTr("Enter Color Swatch Name")
                        placeholder: qsTr("name")
                        // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
                        inputRexExp: "^\\S.*"

                        onTextChanged: {
                            editSwatchPanel.selectedSwatch.swatchName = text;
                        }
                    }
                }

                Row {
                    id: colorRow
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: panelColumn.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Color:")
                    }

                    Rectangle {
                        width: panelColumn.halfWidth
                        height: parent.height
                        border.width: SharedProps.defaultBorderWidth
                        border.color: SharedProps.selectedPalette.accent
                        color: editSwatchPanel.selectedSwatch.swatchColor
                    }
                }

                Row {
                    id: spotRow
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: panelColumn.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Spot color:")
                    }

                    SimpleCheckBox {
                        checked: editSwatchPanel.selectedSwatch.isSpot
                        onCheckedChanged: {
                            editSwatchPanel.selectedSwatch.isSpot = checked;
                        }
                    }
                }
            }
        }
    }
}
