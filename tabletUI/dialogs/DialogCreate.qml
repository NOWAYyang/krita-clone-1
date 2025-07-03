/* Krita - DialogCreate.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

Item {
    id: dialogCreate

    Rectangle {
        anchors.fill: parent
        color: SharedProps.selectedPalette.highlight
        opacity: 0.3
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            dialogLoader.source = ""; // qmllint disable unqualified
        }
    }

    PopUpPanel {
        id: popUpPanel
        title: qsTr("Create new document")
        height: parent.height
        visible: true
        isDialogPanel: true
        sourceComponent: createDocComponent

        Component {
            id: createDocComponent

            Item {
                id: createDocArea

                Flickable {
                    anchors.fill: parent
                    anchors.bottomMargin: SharedProps.buttonSize + SharedProps.margins
                    contentWidth: width
                    contentHeight: settingsColumn.height
                    pixelAligned: true
                    clip: true

                    Column {
                        id: settingsColumn
                        spacing: SharedProps.margins
                        width: createDocArea.width
                        height: childrenRect.height

                        SimpleTextField {
                            id: documentNameField
                            text: qsTr("Untitled")
                            dialogTitle: qsTr("Enter file name")
                            placeholder: qsTr("File name")
                            // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
                            inputRexExp: "^\\S.*"
                        }

                        FoldableSection {
                            id: sizeSection
                            title: qsTr("Image Size")
                            folded: false

                            sectionComponent: Column {
                                id: sizeSettings
                                y: SharedProps.margins
                                height: childrenRect.height + y
                                spacing: SharedProps.margins
                                clip: true

                                property list<string> sizeList: [
                                    "Custom size",
                                    "A2 (300ppi)",
                                    "A3 (300ppi)",
                                    "A4 (300ppi)",
                                    "A5 (300ppi)",
                                    "A6 (300ppi)",
                                    "Film 16:9 4K",
                                    "Film 16:9 FHD",
                                    "Film 16:9 HD",
                                    "Texture 256x256",
                                    "Texture 512x512",
                                    "Texture 1024x1024",
                                    "Texture 2048x2048"
                                ]

                                SimpleComboBox {
                                    id: sizeComboBox
                                    width: parent.width
                                    enabled: true
                                    currentIndex: 0
                                    menuContent: sizeSettings.sizeList
                                }

                                Item {
                                    width: parent.width
                                    height: widthField.height * 2 + SharedProps.margins

                                    SimpleTextField {
                                        id: widthField
                                        width: parent.width - SharedProps.buttonSize - SharedProps.smallMargins
                                        text: "1920" // the size value
                                        //: Width: value
                                        textLabel: qsTr("Width: %1").arg(text)
                                        dialogTitle: qsTr("Enter width")
                                        placeholder: qsTr("width")
                                        // RegExp: any non-whitespace digit first (^\\d) and any other digit after (+)
                                        inputRexExp: "^\\d+"
                                    }

                                    SimpleTextField {
                                        id: heightField
                                        anchors.top: widthField.bottom
                                        anchors.topMargin: SharedProps.margins
                                        width: widthField.width
                                        text: "1080" // the size value
                                        //: Height: value
                                        textLabel: qsTr("Height: %1").arg(text)
                                        dialogTitle: qsTr("Enter height")
                                        placeholder: qsTr("height")
                                        // RegExp: any non-whitespace digit first (^\\d) and any other digit after (+)
                                        inputRexExp: "^\\d+"
                                    }

                                    SimpleButton {
                                        id: switchValuesButton
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        icon.source: "../images/newIcons/" + SharedProps.themePrefix + "switchValues.svg"
                                        onClicked: {
                                            var widthValue = widthField.text;
                                            widthField.text = heightField.text;
                                            heightField.text = widthValue;
                                        }
                                    }
                                }

                                Row {
                                    width: parent.width
                                    height: SharedProps.buttonSize
                                    spacing: SharedProps.smallMargins

                                    SimpleComboBox {
                                        id: unitComboBox
                                        width: (parent.width - SharedProps.smallMargins) * 0.5
                                        enabled: true
                                        currentIndex: 4
                                        menuContent: [
                                            qsTr("Millimeters (mm)"),
                                            qsTr("Centimeters (cm)"),
                                            qsTr("Inches (in)"),
                                            qsTr("Points (pt)"),
                                            qsTr("Pixels (px)")
                                        ]
                                    }

                                    TextButton {
                                        id: saveSizeButton
                                        text: qsTr("Save size")
                                        width: unitComboBox.width
                                        onClicked: {
                                            console.log("Enter size name...");
                                            // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
                                            mobileTextField.open(qsTr("Enter size name"), "", qsTr("Size name"), "^\\S.*", null, sizeNameReceiver) // qmllint disable unqualified
                                        }

                                        Item {
                                            id: sizeNameReceiver
                                            property string text: ""
                                            onTextChanged: {
                                                console.log("Save new size name: " + text); // TODO...
                                            }
                                        }
                                    }
                                }

                                Row {
                                    width: parent.width
                                    height: SharedProps.buttonSize
                                    spacing: SharedProps.smallMargins

                                    SimpleTextField {
                                        id: resolutionField
                                        width: unitComboBox.width
                                        text: "300" // the size value
                                        //: Resolution: value
                                        textLabel: qsTr("Resolution: %1").arg(text)
                                        dialogTitle: qsTr("Enter resolution")
                                        placeholder: qsTr("resolution")
                                        // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
                                        inputRexExp: "^\\d+"
                                    }

                                    SimpleComboBox {
                                        id: resUnitComboBox
                                        width: unitComboBox.width
                                        enabled: true
                                        currentIndex: 0
                                        menuContent: [
                                            qsTr("Pixels/Inch"),
                                            qsTr("Pixels/Centimeter")
                                        ]
                                    }
                                }
                            }
                        }

                        FoldableSection {
                            id: colorSection
                            title: qsTr("Image Color")

                            sectionComponent: Column {
                                id: colorSettings
                                y: SharedProps.margins
                                height: childrenRect.height + y
                                spacing: SharedProps.margins
                                clip: true

                                Row {
                                    id: colorRow
                                    width: parent.width
                                    spacing: SharedProps.smallMargins
                                    Column {
                                        id: colorLabels
                                        spacing: SharedProps.smallMargins
                                        width: childrenRect.width

                                        Item {
                                            width: modelLabel.contentWidth
                                            height: SharedProps.buttonSize

                                            DefaultLabel {
                                                id: modelLabel
                                                //: color model
                                                text: qsTr("Model:")
                                                width: (colorRow.width - SharedProps.smallMargins) * 0.3
                                                horizontalAlignment: Text.AlignLeft
                                                anchors.verticalCenter: parent.verticalCenter
                                            }
                                        }

                                        Item {
                                            width: depthLabel.contentWidth
                                            height: SharedProps.buttonSize

                                            DefaultLabel {
                                                id: depthLabel
                                                //: color depth
                                                text: qsTr("Depth:")
                                                width: modelLabel.width
                                                horizontalAlignment: Text.AlignLeft
                                                anchors.verticalCenter: parent.verticalCenter
                                            }
                                        }

                                        Item {
                                            width: profileLabel.contentWidth
                                            height: SharedProps.buttonSize

                                            DefaultLabel {
                                                id: profileLabel
                                                //: color profile
                                                text: qsTr("Profile:")
                                                width: modelLabel.width
                                                horizontalAlignment: Text.AlignLeft
                                                anchors.verticalCenter: parent.verticalCenter
                                            }
                                        }
                                    }

                                    Column {
                                        spacing: SharedProps.smallMargins
                                        width: parent.width - colorLabels.width - SharedProps.smallMargins

                                        SimpleComboBox {
                                            id: modelComboBox
                                            width: parent.width
                                            enabled: true
                                            currentIndex: 3
                                            menuContent: [
                                                qsTr("CMYK/Alpha"),
                                                qsTr("Grayscale/Alpha"),
                                                qsTr("L*A*B*/Alpha"),
                                                qsTr("RGB/Alpha"),
                                                qsTr("XYZ/Alpha"),
                                                qsTr("YCbCr/Alpha")
                                            ]
                                        }

                                        SimpleComboBox {
                                            id: depthComboBox
                                            width: parent.width
                                            enabled: true
                                            currentIndex: 0
                                            menuContent: [
                                                qsTr("8-bit integer/channel"),
                                                qsTr("16-bit integer/channel"),
                                                qsTr("16-bit float/channel"),
                                                qsTr("32-bit float/channel")
                                            ]
                                        }

                                        SimpleComboBox {
                                            id: profileComboBox
                                            width: parent.width
                                            enabled: true
                                            currentIndex: 0
                                            menuContent: [
                                                qsTr("sRGB-elle-V2-srgbtrc.icc (Default)"),
                                                qsTr("sRGB-elle-V2-g10.icc"),
                                                qsTr("scRGB (linear)")
                                                // TODO real complete profile list...
                                            ]
                                        }
                                    }
                                }

                                TextButton {
                                    id: importProfileButton
                                    text: qsTr("Import color profile")
                                    width: parent.width
                                    onClicked: {
                                        console.log("Open file selector to import .icc color profile...");
                                    }
                                }
                            }
                        }
                    }
                }

                TextIconButton {
                    id: createButton
                    text: qsTr("Create document")
                    width: parent.width
                    icon.source: "../images/newIcons/" + SharedProps.themePrefix + "ok.svg"
                    anchors.bottom: parent.bottom
                    onClicked: {
                        console.log("Create document..."); // TODO
                        if(!canvasScreenLoader.active) { // qmllint disable unqualified
                            canvasScreenLoader.active = true;
                        }
                        dialogLoader.source = "";
                    }
                }
            }
        }
    }
}
