/* Krita - EditPalettePanel.qml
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
    id: editPalettePanel
    title: qsTr("Edit Palette")
    sourceComponent: editPaletteComponent
    visible: true
    isChildPanel: true

    property PaletteObject selectedPalette: PaletteObject {}

    property string paletteTitle: ""
    property int columns: 1

    onSelectedPaletteChanged: {
        populateSwatchGroupNames();
        paletteTitle = selectedPalette.title;
        columns = parseInt(selectedPalette.columns);
    }

    property list<string> swatchGroupNames: [] // used as model for the repater

    property list<int> swatchGroupRows: []

    property int selectedGroupIndex: -1

    function populateSwatchGroupNames() {
        swatchGroupNames.length = 0;
        for(var i = 0; i < selectedPalette.groups.length; i++) {
            swatchGroupRows.push(selectedPalette.groups[i].rows);
            swatchGroupNames.push(selectedPalette.groups[i].groupTitle);
        }
        selectedGroupIndex = 0;
    }

    function validateChanges() {

    }

    Component {
        id: editPaletteComponent

        Item {

            Flickable {
                id: panelFlickable
                width: parent.width
                height: parent.height - bottomRow.height - SharedProps.margins
                contentWidth: width
                contentHeight: panelColumn.height
                pixelAligned: true
                clip: true

                Column {
                    id: panelColumn
                    width: parent.width
                    height: childrenRect.height
                    spacing: SharedProps.margins

                    property int halfWidth: width * 0.5 - SharedProps.margins

                    Row {
                        id: nameRow
                        width: parent.width
                        height: SharedProps.buttonSize
                        spacing: SharedProps.margins

                        DefaultLabel {
                            width: panelColumn.halfWidth
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Palette Name:")
                        }

                        SimpleTextField {
                            id: idField
                            width: panelColumn.halfWidth
                            text: editPalettePanel.paletteTitle
                            dialogTitle: qsTr("Enter Palette Name")
                            placeholder: qsTr("name")
                            // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
                            inputRexExp: "^\\S.*"

                            onTextChanged: {
                                editPalettePanel.paletteTitle = text;
                            }
                        }
                    }

                    Row {
                        id: columnsRow
                        width: parent.width
                        height: SharedProps.buttonSize
                        spacing: SharedProps.margins

                        DefaultLabel {
                            width: panelColumn.halfWidth
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Columns:")
                        }

                        SimpleTextField {
                            id: columnsField
                            width: panelColumn.halfWidth
                            text: (editPalettePanel.columns).toString()
                            dialogTitle: qsTr("Enter Number of Columns")
                            placeholder: qsTr("columns")
                            // RegExp: number between 1 and 99
                            inputRexExp: "^[1-9][0-9]{0,1}$"

                            onTextChanged: {
                                editPalettePanel.columns = parseInt(text);
                            }
                        }
                    }

                    DefaultLabel {
                        width: parent.width
                        text: qsTr("Warning: removing Columns will remove colors.")
                    }

                    LineSpacer {}

                    DefaultLabel {
                        width: parent.width
                        text: qsTr("Swatch Groups")
                    }

                    SimpleComboBox {
                        id: groupSelector
                        width: parent.width
                        menuContent: editPalettePanel.swatchGroupNames
                        currentIndex: editPalettePanel.selectedGroupIndex
                    }

                    Row {
                        id: rowsRow
                        width: parent.width
                        height: SharedProps.buttonSize
                        spacing: SharedProps.margins

                        DefaultLabel {
                            width: panelColumn.halfWidth
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Rows:")
                        }

                        SimpleTextField {
                            id: rowsField
                            width: panelColumn.halfWidth
                            text: groupSelector.currentIndex > -1 ?
                                (editPalettePanel.swatchGroupRows[groupSelector.currentIndex]).toString() : ""
                            dialogTitle: qsTr("Enter Number of Rows")
                            placeholder: qsTr("rows")
                            // RegExp: number between 1 and 99
                            inputRexExp: "^[1-9][0-9]{0,1}$"

                            onTextChanged: {
                                editPalettePanel.swatchGroupRows[groupSelector.currentIndex] = parseInt(text);
                            }
                        }
                    }

                    DefaultLabel {
                        width: parent.width
                        text: qsTr("Warning: removing Rows will remove colors.")
                    }

                    TextButton {
                        enabled: groupSelector.currentIndex > 0
                        width: parent.width
                        text: qsTr("Rename Selected Group")
                    }

                    TextButton {
                        enabled: groupSelector.currentIndex > 0
                        width: parent.width
                        text: qsTr("Remove Selected Group")
                    }

                    TextButton {
                       width: parent.width
                       text: qsTr("Add a Swatch Group")
                    }
                }
            }

            LineSpacer {
                width: parent.width
                anchors.bottom: bottomRow.top
            }

            Row {
                id: bottomRow
                width: childrenRect.width
                height: SharedProps.buttonSize
                spacing: SharedProps.buttonSize * 2
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter

                SimpleButton {
                    icon.source: "../images/newIcons/" + SharedProps.themePrefix + "ok.svg"
                    onClicked: {
                        editPalettePanel.validateChanges();
                    }
                }

                SimpleButton {
                    icon.source: "../images/newIcons/" + SharedProps.themePrefix + "closePanel.svg"
                    onClicked: {
                        editPalettePanel.previous();
                    }
                }
            }
        }
    }
}
