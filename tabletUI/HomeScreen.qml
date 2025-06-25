/* Krita - HomeScreen.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import "coreQML"

Rectangle {
    id: homeScreen
    anchors.fill: parent
    color: SharedProps.isDarkTheme ? "#5d5d5d" : "#808080"

    readonly property bool isHorizontal: width >= height

    onWidthChanged: {
        SharedProps.screenWidth = width;
    }

    onHeightChanged: {
        SharedProps.screenHeight = height;
    }

    Component.onCompleted: {
        SharedProps.pixelDensity = Screen.pixelDensity;
    }

    Image {
        source: "images/home-pattern.svg"
        width: Math.max(parent.width, parent.height)
        height: width
        sourceSize.width: width
        sourceSize.height: height
        anchors.top: titleImage.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: width * 0.12
        opacity: SharedProps.isDarkTheme ? 1 : 0.5
    }

    Image {
        id: titleImage
        source: "images/home-title.png"
        width: height * 3
        height: SharedProps.buttonSize
        mipmap: true
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: SharedProps.fixedBigMargins
    }

    Item {
        id: menuArea
        anchors {
            top: titleImage.bottom
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: SharedProps.fixedBigMargins
        }

        Item {
            id: documentArea
            anchors.left: parent.left
            anchors.top: parent.top

            Item {
                id: buttonsRow
                width: parent.width
                height: SharedProps.buttonSize

                TextButton {
                    id: newButton
                    text: qsTr("New document")
                    width: Math.min((parent.width - SharedProps.fixedMargins) * 0.5, 5 * SharedProps.buttonSize)
                    height: SharedProps.buttonSize
                    anchors.right: parent.horizontalCenter
                    anchors.rightMargin: SharedProps.fixedMargins * 0.5
                    onClicked: {
                        dialogLoader.source = "dialogs/DialogCreate.qml"; // qmllint disable unqualified
                    }
                }

                TextButton {
                    text: qsTr("Open document")
                    width: newButton.width
                    height: SharedProps.buttonSize
                    anchors.left: parent.horizontalCenter
                    anchors.leftMargin: newButton.anchors.rightMargin
                    onClicked: {
                        console.log("Open document"); // TODO open file selector
                        canvasScreenLoader.active = true; // qmllint disable unqualified
                    }
                }
            }

            Rectangle {
                anchors {
                    top: historyText.bottom
                    bottom: documentGrid.bottom
                    left: documentGrid.left
                    right: documentGrid.right
                }
                color: SharedProps.selectedPalette.base
                opacity: 0.2
            }

            DefaultLabel {
                id: historyText
                text: qsTr("Recent documents")
                anchors {
                    top: buttonsRow.bottom
                    left: parent.left
                    right: parent.right
                    topMargin: SharedProps.fixedMargins
                }

                Rectangle {
                    z: -1
                    anchors.fill: parent
                    color: SharedProps.selectedPalette.base
                }
            }

            ListModel {
                id: documentHistoryModel
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder-blablabla.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
                ListElement { filePath: "images/placeholder.png"; fileName: "placeholder.png"; thumbnail: "images/placeholder.png" }
            }

            GridView {
                id: documentGrid
                anchors {
                    top: historyText.bottom
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                    topMargin: SharedProps.fixedSmallMargins
                }
                cellWidth: width / Math.floor(width / (4 * SharedProps.buttonSize))
                cellHeight: cellWidth * 0.66
                pixelAligned: true
                clip: true
                model: documentHistoryModel

                delegate: Item {
                    id: documentButton
                    width: documentGrid.cellWidth
                    height: documentGrid.cellHeight

                    required property string filePath
                    required property string fileName

                    Rectangle {
                        id: buttonBg
                        anchors.fill: parent
                        anchors.margins: SharedProps.fixedSmallMargins
                        color: buttonMouse.pressed ? SharedProps.selectedPalette.accent : SharedProps.selectedPalette.base
                    }

                    MouseArea {
                        id: buttonMouse
                        anchors.fill: parent
                        onClicked: {
                            console.log("Open document") // TODO: open document
                            canvasScreenLoader.active = true; // qmllint disable unqualified
                        }
                    }

                    Image {
                        anchors {
                            top: buttonBg.top
                            left: buttonBg.left
                            right: buttonBg.right
                            bottom: documentName.top
                            margins: SharedProps.fixedSmallMargins
                        }
                        source: documentButton.filePath
                        fillMode: Image.PreserveAspectFit
                        mipmap: true // If it gets too heavy with lots of files, maybe disable mipmap.
                    }

                    DefaultLabel {
                        id: documentName
                        text: documentButton.fileName
                        color: buttonMouse.pressed ? SharedProps.selectedPalette.highlightedText : SharedProps.selectedPalette.text
                        anchors {
                            bottom: buttonBg.bottom
                            left: buttonBg.left
                            right: buttonBg.right
                            margins: SharedProps.fixedSmallMargins
                        }
                    }
                }
            }
        }

        Rectangle {
            id: setupBackground
            color: SharedProps.selectedPalette.base
            radius: SharedProps.defaultRadius
            anchors.right: parent.right
            anchors.bottom: parent.bottom

            DefaultLabel {
                id: setupText
                text: qsTr("Interface Setup")
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                    margins: SharedProps.fixedSmallMargins
                }
            }

            Item {
                id: setupArea
                anchors {
                    top: setupText.bottom
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                    margins: SharedProps.fixedMargins
                }

                Column {
                    id: sideChoice
                    width: parent.width
                    spacing: SharedProps.fixedSmallMargins

                    DefaultLabel {
                        text: qsTr("Panels side")
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                    }

                    Flow {
                        width: parent.width

                        IconRadioButton {
                            id: leftPanelsButton
                            width: Math.floor(parent.width * 0.5)
                            checked: false
                            icon: "../images/newIcons/" + SharedProps.themePrefix + "panelSide.svg"
                            text: qsTr("Left")
                            onCheckedChanged: {
                                SharedProps.panelLeftSide = checked;
                            }
                        }

                        IconRadioButton {
                            width: leftPanelsButton.width
                            checked: true
                            icon: "../images/newIcons/" + SharedProps.themePrefix + "panelSide.svg"
                            mirrorIcon: true
                            text: qsTr("Right")
                        }
                    }

                    // spacer
                    Item {
                        height: SharedProps.fixedSmallMargins
                        width: parent.width
                    }

                    DefaultLabel {
                        text: qsTr("Theme")
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                    }

                    Flow {
                        width: parent.width

                        IconRadioButton {
                            width: leftPanelsButton.width
                            checked: true
                            icon: "../images/newIcons/darkMode.svg"
                            text: qsTr("Dark")
                            onCheckedChanged: {
                                SharedProps.isDarkTheme = checked;
                            }
                        }

                        IconRadioButton {
                            width: leftPanelsButton.width
                            icon: "../images/newIcons/lightMode.svg"
                            text: qsTr("Light")
                        }
                    }
                }

                TextSlider {
                    id: scaleSlider
                    anchors {
                        bottom: parent.bottom
                        left: parent.left
                        right: parent.right
                    }
                    from: 0.5
                    to: SharedProps.maxScaleFactorAllowed
                    value: 1 // Default scale, as set in SharedProps
                    stepSize: 0.1
                    snapMode: Slider.SnapAlways
                    height: SharedProps.baseButtonSize
                    text: qsTr("Interface scale: %1").arg(value)
                    // in case of resizing the window
                    onToChanged: {
                        if(value > to) {
                            value = to;
                            SharedProps.scaleFactor = scaleSlider.value;
                        }
                    }

                    onMoved: {
                        SharedProps.scaleFactor = scaleSlider.value;
                    }
                }
            }
        }

    }

    states: [
        State {
            name: "horizontalLayout"
            when: homeScreen.isHorizontal
            PropertyChanges {
                titleImage {
                    anchors.topMargin: SharedProps.fixedBigMargins
                }
                menuArea {
                    anchors.margins: SharedProps.fixedBigMargins
                }
                documentArea {
                    width: (menuArea.width - SharedProps.fixedMargins) * 0.67
                    height: menuArea.height
                }
                setupBackground {
                    width: Math.round((menuArea.width - SharedProps.fixedMargins) * 0.33)
                    height: Math.max(menuArea.height,
                        SharedProps.baseButtonSize + 5 * SharedProps.buttonSize)
                }
            }
        },
        State {
            name: "verticalLayout"
            when: !homeScreen.isHorizontal
            PropertyChanges {
                titleImage {
                    anchors.topMargin: SharedProps.fixedMargins
                }
                menuArea {
                    anchors.margins: SharedProps.fixedMargins
                }
                documentArea {
                    width: menuArea.width
                    height: menuArea.height - SharedProps.fixedMargins - setupBackground.height
                }
                setupBackground {
                    width: menuArea.width
                    height: Math.max((menuArea.height - SharedProps.fixedMargins) * 0.33,
                        SharedProps.baseButtonSize + 5 * SharedProps.buttonSize)
                }
            }
        }
    ]
}
