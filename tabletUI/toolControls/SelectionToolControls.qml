/* Krita - SelectionToolControls.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

Item {
    id: controlsArea
    HorizontalScrollBar {
        model: ObjectModel {

            SimpleMenuButton {
                id: selectionMenu
                icon.source: "../images/newIcons/" + SharedProps.themePrefix + "menu.svg"
                menuComponent: selectionMenuComponent

                Component {
                    id: selectionMenuComponent

                    PopUpMenuPanel {
                        id: fileMenuPanel
                        menuFunctions: {
                            "menuClicked": function() {
                                console.log("Selection menu entry clicked...") // TODO add real functions for all entries...
                            }
                        }

                        menuModel: ListModel {
                            ListElement {
                                hasSpacer: true
                                text: qsTr("Invert Selection")
                                trigger: "menuClicked"
                            }
                            ListElement {
                                hasSpacer: false
                                text: qsTr("Edit Selection")
                                trigger: "menuClicked"
                            }
                            ListElement {
                                hasSpacer: false
                                text: qsTr("Convert to Vector Selection")
                                trigger: "menuClicked"
                            }
                            ListElement {
                                hasSpacer: false
                                text: qsTr("Convert to Raster Selection")
                                trigger: "menuClicked"
                            }
                            ListElement {
                                hasSpacer: true
                                text: qsTr("Convert to Shape")
                                trigger: "menuClicked"
                            }
                            ListElement {
                                hasSpacer: true
                                text: "Scale..."
                                trigger: "menuClicked"
                            }
                            ListElement {
                                hasSpacer: false
                                text: "Select from Color Range..."
                                trigger: "menuClicked"
                            }
                            ListElement {
                                hasSpacer: true
                                text: "Select Opaque"
                                trigger: "menuClicked"
                            }
                            ListElement {
                                hasSpacer: false
                                text: "Feather Selection..."
                                trigger: "menuClicked"
                            }
                            ListElement {
                                hasSpacer: false
                                text: "Grow Selection..."
                                trigger: "menuClicked"
                            }
                            ListElement {
                                hasSpacer: false
                                text: "Shrink Selection..."
                                trigger: "menuClicked"
                            }
                            ListElement {
                                hasSpacer: false
                                text: "Border Selection..."
                                trigger: "menuClicked"
                            }
                            ListElement {
                                hasSpacer: false
                                text: "Smooth"
                                trigger: "menuClicked"
                            }
                        }
                    }
                }
            }

            SimpleButton {
                id: deselectButton
                icon.source: "../images/copies/" + SharedProps.themePrefix + "select-clear.svg"
                onClicked: {
                    console.log("Deselect..."); // TODO...
                }
            }

            SimpleButton {
                id: reselectButton
                icon.source: "../images/newIcons/" + SharedProps.themePrefix + "select-reselect.svg"
                onClicked: {
                    console.log("Reselect..."); // TODO...
                }
            }

            SimpleButton {
                id: selectAllButton
                icon.source: "../images/copies/" + SharedProps.themePrefix + "select-all.svg"
                onClicked: {
                    console.log("Select All..."); // TODO...
                }
            }

            Item {
                id: selectionModeContainer
                width: modeBar.width
                height: modeBar.height

                TabIconBar {
                    id: modeBar
                    anchors.centerIn: parent
                    width: tabIconList.length * (SharedProps.buttonSize + SharedProps.smallMargins)
                    spacing: SharedProps.smallMargins

                    onCurrentIndexChanged: {
                        console.log("Selection mode changed to " + tabIconList[currentIndex]); // TODO...
                    }

                    tabIconList: [
                        "../images/copies/" + SharedProps.themePrefix + "selection_add.svg",
                        "../images/copies/" + SharedProps.themePrefix + "selection_intersect.svg",
                        "../images/copies/" + SharedProps.themePrefix + "selection_replace.svg",
                        "../images/copies/" + SharedProps.themePrefix + "selection_subtract.svg",
                        "../images/copies/" + SharedProps.themePrefix + "selection_symmetric_difference.svg"
                    ]
                }

            }
        }
    }
}
