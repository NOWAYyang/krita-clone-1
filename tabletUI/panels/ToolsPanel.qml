/* Krita - ToolsPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

PopUpPanel {
    id: toolsPanel
    anchors.top: topBar.bottom // qmllint disable unqualified
    anchors.bottom: parent.bottom
    title: qsTr("Tools")
    sourceComponent: toolsPanelComponent

    Component {
        id: toolsPanelComponent
        Item {
            TabIconBar {
                id: toolsTabs
                width: parent.width
                tabIconList: [SharedProps.selectedToolIconPath,
                "../images/layerbox/" + SharedProps.themePrefix + "properties.svg"]
            }
            TabPanelContainer {
                id: toolsPanels
                width: parent.width
                anchors.top: toolsTabs.bottom
                anchors.bottom: parent.bottom
                anchors.topMargin: SharedProps.margins
                currentIndex: toolsTabs.currentIndex
                Flickable {
                    id: toolList
                    anchors.fill: parent
                    contentWidth: toolsFlow.width
                    contentHeight: toolsFlow.height
                    clip: true
                    flickableDirection: Flickable.VerticalFlick

                    Flow {
                        id: toolsFlow
                        width: toolsPanels.width
                        height: childrenRect.height
                        Repeater {
                            id: paintingToolsRepeater
                            model: SharedProps.paintingTools.toolList
                            delegate: ToolButton {
                                required property string modelData
                                toolName: modelData
                                toolCategory: SharedProps.paintingTools
                            }
                        }

                        LineSpacer {}

                        Repeater {
                            id: geometryToolsRepeater
                            model: SharedProps.geometryTools.toolList
                            delegate: ToolButton {
                                required property string modelData
                                toolName: modelData
                                toolCategory: SharedProps.geometryTools
                            }
                        }

                        LineSpacer {}

                        Repeater {
                            id: vectorToolsRepeater
                            model: SharedProps.vectorTools.toolList
                            delegate: ToolButton {
                                required property string modelData
                                toolName: modelData
                                toolCategory: SharedProps.vectorTools
                            }
                        }

                        LineSpacer {}

                        Repeater {
                            id: manipulationToolsRepeater
                            model: SharedProps.manipulationTools.toolList
                            delegate: ToolButton {
                                required property string modelData
                                toolName: modelData
                                toolCategory: SharedProps.manipulationTools
                            }
                        }

                        LineSpacer {}

                        Repeater {
                            id: colorToolsRepeater
                            model: SharedProps.colorTools.toolList
                            delegate: ToolButton {
                                required property string modelData
                                toolName: modelData
                                toolCategory: SharedProps.colorTools
                            }
                        }

                        LineSpacer {}

                        Repeater {
                            id: helpToolsRepeater
                            model: SharedProps.helpTools.toolList
                            delegate: ToolButton {
                                required property string modelData
                                toolName: modelData
                                toolCategory: SharedProps.helpTools
                            }
                        }

                        LineSpacer {}

                        Repeater {
                            id: selectionToolsRepeater
                            model: SharedProps.selectionTools.toolList
                            delegate: ToolButton {
                                required property string modelData
                                toolName: modelData
                                toolCategory: SharedProps.selectionTools
                            }
                        }

                        LineSpacer {}

                        Repeater {
                            id: viewToolsRepeater
                            model: SharedProps.viewTools.toolList
                            delegate: ToolButton {
                                required property string modelData
                                toolName: modelData
                                toolCategory: SharedProps.viewTools
                            }
                        }
                    }
                }

                Item {
                    id: toolSettings
                    anchors.fill: parent
                    // TODO
                    DefaultLabel {
                        width: parent.width
                        anchors.centerIn: parent
                        text: "Here will be Tool Settings."
                    }
                }
            }
        }
    }
}
