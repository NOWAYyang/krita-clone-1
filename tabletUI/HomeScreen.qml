/* Krita - HomeScreen.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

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
        anchors.topMargin: SharedProps.bigMargins
    }

    Item {
        id: menuArea
        anchors {
            top: titleImage.bottom
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: SharedProps.bigMargins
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
                    width: Math.min((parent.width - SharedProps.margins) * 0.5, 5 * SharedProps.buttonSize)
                    height: SharedProps.buttonSize
                    anchors.right: parent.horizontalCenter
                    anchors.rightMargin: SharedProps.margins * 0.5
                    onClicked: {
                        createDialog.visible = true;
                    }
                }

                TextButton {
                    text: qsTr("Open document")
                    width: newButton.width
                    height: SharedProps.buttonSize
                    anchors.left: parent.horizontalCenter
                    anchors.leftMargin: newButton.anchors.rightMargin
                    onClicked: {
                        console.log("Open document") // TODO open file selector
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

            Text {
                id: historyText
                text: qsTr("Recent documents")
                color: SharedProps.selectedPalette.text
                anchors {
                    top: buttonsRow.bottom
                    left: parent.left
                    right: parent.right
                    topMargin: SharedProps.margins
                }
                height: SharedProps.labelSize
                font.pixelSize: height
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                fontSizeMode: Text.Fit
                elide: Text.ElideRight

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
                    topMargin: SharedProps.smallMargins
                }
                cellWidth: width / Math.floor(width / (4 * SharedProps.buttonSize))
                cellHeight: cellWidth * 0.66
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
                        anchors.margins: SharedProps.smallMargins
                        color: buttonMouse.pressed ? SharedProps.selectedPalette.light : SharedProps.selectedPalette.base
                    }

                    MouseArea {
                        id: buttonMouse
                        anchors.fill: parent
                        onClicked: {
                            console.log("Open document") // TODO: open document
                        }
                    }

                    Image {
                        anchors {
                            top: buttonBg.top
                            left: buttonBg.left
                            right: buttonBg.right
                            bottom: documentName.top
                            margins: SharedProps.smallMargins
                        }
                        source: documentButton.filePath
                        fillMode: Image.PreserveAspectFit
                        mipmap: true // If it gets too heavy with lots of files, maybe disable mipmap.
                    }

                    Text {
                        id: documentName
                        text: documentButton.fileName
                        color: buttonMouse.pressed ? SharedProps.selectedPalette.highlightedText : SharedProps.selectedPalette.text
                        anchors {
                            bottom: buttonBg.bottom
                            left: buttonBg.left
                            right: buttonBg.right
                            margins: SharedProps.smallMargins
                        }
                        height: SharedProps.labelSize
                        font.pixelSize: height
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        fontSizeMode: Text.Fit
                        elide: Text.ElideRight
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

            Text {
                id: setupText
                text: qsTr("Interface Setup")
                color: SharedProps.selectedPalette.text
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                    margins: SharedProps.smallMargins
                }
                height: SharedProps.labelSize
                font.pixelSize: height
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                fontSizeMode: Text.Fit
                elide: Text.ElideRight
            }

            Item {
                id: setupArea
                anchors {
                    top: setupText.bottom
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                    margins: SharedProps.margins
                }

                Column {
                    id: sideChoice
                    width: parent.width
                    spacing: SharedProps.smallMargins
                    Text {
                        text: qsTr("Panels side")
                        color: SharedProps.selectedPalette.text
                        height: SharedProps.labelSize
                        width: parent.width
                        font.pixelSize: height
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        fontSizeMode: Text.Fit
                        elide: Text.ElideRight
                    }

                    Flow {
                        width: parent.width

                        IconRadioButton {
                            width: parent.width * 0.5
                            checked: true
                            icon: "../images/newIcons/" + SharedProps.themePrefix + "panelSide.svg"
                            text: qsTr("Left")
                            onCheckedChanged: {
                                SharedProps.panelLeftside = checked;
                            }
                        }

                        IconRadioButton {
                            width: parent.width * 0.5
                            icon: "../images/newIcons/" + SharedProps.themePrefix + "panelSide.svg"
                            mirrorIcon: true
                            text: qsTr("Right")
                        }
                    }

                    // spacer
                    Item {
                        height: SharedProps.smallMargins
                        width: parent.width
                    }

                    Text {
                        text: qsTr("Theme")
                        color: SharedProps.selectedPalette.text
                        height: SharedProps.labelSize
                        width: parent.width
                        font.pixelSize: height
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        fontSizeMode: Text.Fit
                        elide: Text.ElideRight
                    }

                    Flow {
                        width: parent.width

                        IconRadioButton {
                            width: parent.width * 0.5
                            checked: true
                            icon: "../images/newIcons/darkMode.svg"
                            text: qsTr("Dark")
                            onCheckedChanged: {
                                SharedProps.isDarkTheme = checked;
                            }
                        }

                        IconRadioButton {
                            width: parent.width * 0.5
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

    Rectangle {
        anchors.fill: parent
        color: SharedProps.selectedPalette.highlight
        opacity: 0.3
        visible: createDialog.visible
        MouseArea {
            anchors.fill: parent
            onClicked: {
                createDialog.visible = false;
            }
        }
    }

    DialogCreate {
        id: createDialog
        visible: false
    }

    states: [
        State {
            name: "horizontalLayout"
            when: homeScreen.isHorizontal
            PropertyChanges {
                titleImage {
                    anchors.topMargin: SharedProps.bigMargins
                }
                menuArea {
                    anchors.margins: SharedProps.bigMargins
                }
                documentArea {
                    width: (menuArea.width - SharedProps.margins) * 0.67
                    height: menuArea.height
                }
                setupBackground {
                    width: (menuArea.width - SharedProps.margins) * 0.33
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
                    anchors.topMargin: SharedProps.margins
                }
                menuArea {
                    anchors.margins: SharedProps.margins
                }
                documentArea {
                    width: menuArea.width
                    height: menuArea.height - SharedProps.margins - setupBackground.height
                }
                setupBackground {
                    width: menuArea.width
                    height: Math.max((menuArea.height - SharedProps.margins) * 0.33,
                        SharedProps.baseButtonSize + 5 * SharedProps.buttonSize)
                }
            }
        }
    ]
}
