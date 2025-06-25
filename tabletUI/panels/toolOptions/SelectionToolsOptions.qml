/* Krita - SelectionToolsOptions.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
pragma ComponentBehavior: Bound
import QtQuick
import "../../coreQML"

// Default selection tool options, used as-is by Freehand selection tool,
// and with a different targetToolOptions value for Polygonal selection tool.
// Can be reused as base for most other selection tools by adding another column inside it...

Item {
    id: selectionToolsOptions
    width: parent.width
    height: childrenRect.height

    property QtObject targetToolOptions: SharedProps.freehandSelectionToolOptions

    Column {
        id: optionsColumn
        width: parent.width
        height: childrenRect.height
        spacing: SharedProps.margins

        Row {
            width: parent.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            TabIconBar {
                id: modeBar
                width: tabIconList.length * SharedProps.buttonSize + SharedProps.smallMargins
                buttonWidth: SharedProps.buttonSize
                spacing: SharedProps.smallMargins
                currentIndex: SharedProps.selectionToolsOptions.mode ? 1 : 0 // qmllint disable missing-property

                function setIndex(_index) {
                    if(_index === 0) {
                        SharedProps.selectionToolsOptions.mode = false;
                    } else {
                        SharedProps.selectionToolsOptions.mode = true;
                    }
                }

                tabIconList: [
                    "../images/copies/" + SharedProps.themePrefix + "zoom-in.svg",
                    "../images/copies/" + SharedProps.themePrefix + "zoom-out.svg",
                ]
            }

            DefaultLabel {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - modeBar.width - SharedProps.margins
                horizontalAlignment: Text.AlignLeft
                text: modeBar.currentIndex === 0 ? qsTr("Pixel Mode") : qsTr("Vector Mode")
            }
        }

        LineSpacer {}

        DefaultLabel {
            id: actionName
            width: parent.width
            text: SharedProps.selectionToolsOptions.actionNames[actionModeBar.currentIndex] // qmllint disable missing-property
            onTextChanged: {
                console.log("Selection mode changed to " + actionName.text);
            }
        }

        Item {
            id: actionModeContainer
            width: parent.width
            height: actionModeBar.height

            TabIconBar {
                id: actionModeBar
                anchors.centerIn: parent
                buttonWidth: SharedProps.buttonSize
                width: tabIconList.length * (SharedProps.buttonSize + SharedProps.smallMargins)
                        - SharedProps.smallMargins
                spacing: SharedProps.smallMargins
                currentIndex: SharedProps.selectionToolsOptions.actionIndex // qmllint disable missing-property

                function setIndex(_index) {
                    SharedProps.selectionToolsOptions.actionIndex = _index;
                }

                tabIconList: SharedProps.selectionToolsOptions.actionIcons // qmllint disable missing-property
            }
        }

        LineSpacer {
            visible: adjustments.visible
        }

        // Values in adjustments apply to selectionToolsOptions.targetToolOptions
        Column {
            id: adjustments
            visible: modeBar.currentIndex === 0
            width: parent.width
            height: childrenRect.height
            spacing: SharedProps.margins

            Row {
                width: parent.width
                height: SharedProps.buttonSize
                spacing: SharedProps.margins

                SimpleCheckBox {
                    id: antialiasingCheck
                    checked: selectionToolsOptions.targetToolOptions.antialiasing // qmllint disable missing-property

                    function setChecked(_checked) {
                        selectionToolsOptions.targetToolOptions.antialiasing = _checked;
                    }
                }

                DefaultLabel {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - antialiasingCheck.width - SharedProps.margins
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Anti-aliasing")
                }
            }

            TextSlider {
                id: growSlider
                width: parent.width
                text: qsTr("Grow: %1 px").arg(value)
                from: -40
                to: 40
                enabled: true
                value: selectionToolsOptions.targetToolOptions.grow // qmllint disable missing-property

                onPressedChanged: {
                    if(!pressed) {
                        selectionToolsOptions.targetToolOptions.grow = value;
                        console.log("Set selection Grow value: " + value);
                    }
                }
            }

            TextSlider {
                id: featherSlider
                width: parent.width
                text: qsTr("Feather: %1 px").arg(value)
                from: 0
                to: 40
                enabled: true
                value: selectionToolsOptions.targetToolOptions.feather // qmllint disable missing-property

                onPressedChanged: {
                    if(!pressed) {
                        selectionToolsOptions.targetToolOptions.feather = value;
                        console.log("Set selection Feather value: " + value);
                    }
                }
            }
        }
    }
}
