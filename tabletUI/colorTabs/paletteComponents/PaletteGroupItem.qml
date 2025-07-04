/* Krita - PaletteGroupItem.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../../coreQML"

Item {
    id: paletteGroupItem
    width: childrenRect.width
    height: childrenRect.height

    required property int index
    required property SwatchGroup modelData
    property string title: modelData.groupTitle
    property int rows: modelData.rows

    property int swatchSize: SharedProps.buttonSize

    // values from panel for layout
    required property int backgroundWidth
    // value from selected palette
    required property int columns
    // value from ColorPalette tab
    required property bool paletteLocked

    signal selectGroupName(groupName: Item)
    signal selectSwatch(swatch: Swatch)

    Rectangle {
        id: groupTitleLabel
        // NOTE: index 0 is rootGroup, no title displayed...
        visible: paletteGroupItem.index > 0
        width: paletteGroupItem.backgroundWidth - groupButtonsRow.width - SharedProps.margins * 2
        height: visible ? SharedProps.buttonSize : 0
        color: selected ? SharedProps.selectedPalette.highlight : "transparent"

        property bool selected: false

        DefaultLabel {
            x: SharedProps.margins
            width: parent.width - SharedProps.margins * 2
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignLeft
            color: groupTitleLabel.selected ? SharedProps.selectedPalette.highlightedText :
            SharedProps.selectedPalette.text
            text: paletteGroupItem.title
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                paletteGroupItem.selectGroupName(groupTitleLabel);
            }
        }
    }

    Row {
        id: groupButtonsRow
        width: childrenRect.width
        height: childrenRect.height
        spacing: SharedProps.margins
        visible: groupTitleLabel.selected
        anchors.left: groupTitleLabel.right
        anchors.leftMargin: SharedProps.margins
        anchors.top: groupTitleLabel.top
        enabled: !paletteGroupItem.paletteLocked

        SimpleButton {
            id: editGroupButton
            icon.source: "../images/copies/" + SharedProps.themePrefix + "document-edit.svg"
        }

        SimpleButton {
            id: deleteGroupButton
            icon.source: "../images/layerbox/" + SharedProps.themePrefix + "deletelayer.svg"
        }
    }

    Flow {
        width: paletteGroupItem.columns * SharedProps.buttonSize
        height: paletteGroupItem.rows * SharedProps.buttonSize
        anchors.top: groupTitleLabel.bottom
        anchors.topMargin: groupTitleLabel.visible ? SharedProps.smallMargins : 0

        Repeater {
            id: swatchRepeater
            model: paletteGroupItem.modelData.swatches
            delegate: Rectangle {
                id: swatchDelegate
                width: SharedProps.buttonSize
                height: SharedProps.buttonSize
                color: swatchMouse.pressed ? SharedProps.selectedPalette.accent :
                (selected ? SharedProps.selectedPalette.highlight : "transparent")

                required property int index
                required property Swatch modelData

                property bool selected: modelData.selected
                property color swatchColor: modelData.swatchColor

                Rectangle {
                    id: swatchColorArea
                    anchors.fill: parent
                    anchors.margins: SharedProps.smallMargins
                    border.color: SharedProps.selectedPalette.accent
                    border.width: SharedProps.defaultBorderWidth
                    color: swatchDelegate.swatchColor
                }

                Image {
                    anchors.fill: swatchColorArea
                    sourceSize.width: width
                    source: "../../images/newIcons/empty-checkboard.svg"
                    visible: swatchDelegate.swatchColor != "#00000000" ? false : true
                }

                MouseArea {
                    id: swatchMouse
                    anchors.fill: parent
                    onClicked: {
                        paletteGroupItem.selectSwatch(swatchDelegate.modelData);
                    }
                }
            }
        }
    }
}
