/* Krita - InfoPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../../coreQML"

Flickable {
    contentWidth: parent.width
    contentHeight: infoColumn.height
    pixelAligned: true
    clip: true
    flickableDirection: Flickable.VerticalFlick

    Column {
        id: infoColumn
        width: parent.width
        height: childrenRect.height
        spacing: SharedProps.margins

        // TODO: get all info from actual file properties and store changes...

        DefaultLabel {
            width: parent.width
            horizontalAlignment: Text.AlignLeft
            text: qsTr("File name: %1").arg(fileName)
            property string fileName: "untitled.kra"
        }

        DefaultLabel {
            width: parent.width
            horizontalAlignment: Text.AlignLeft
            text: qsTr("File path: %1").arg(filePath)
            property string filePath: "/path/to/untitled.kra"
        }

        LineSpacer {}

        DefaultLabel {
            width: parent.width
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Color space: %1").arg(colorSpace)
            property string colorSpace: "RGB/Alpha (8-bit integer/channel)"
        }

        DefaultLabel {
            width: parent.width
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Profile: %1").arg(colorProfile)
            property string colorProfile: "sRGB-elle-V2-srgbtrc.icc"
        }

        DefaultLabel {
            width: parent.width
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Width: %1").arg(fileWidth)
            property string fileWidth: "512"
        }

        DefaultLabel {
            width: parent.width
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Height: %1").arg(fileHeight)
            property string fileHeight: "512"
        }

        DefaultLabel {
            width: parent.width
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Resolution: %1 ppi").arg(resolution)
            property string resolution: "300"
        }

        DefaultLabel {
            width: parent.width
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Number of layers: %1").arg(numberOfLayers)
            property string numberOfLayers: "7"
        }

        LineSpacer {}

        Row {
            width: parent.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            DefaultLabel {
                id: bgColorLabel
                width: (parent.width - SharedProps.margins) * 0.5
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Background Color:")
            }

            Rectangle {
                height: SharedProps.buttonSize
                width: bgColorLabel.width
                border.width: SharedProps.defaultBorderWidth
                border.color: SharedProps.selectedPalette.accent
                color: "#000000"

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        // TODO
                        console.log("Open color selector for Background Color")
                    }
                }
            }
        }

        TextSlider {
            id: bgOpacitySlider
            width: parent.width
            from: 0
            to: 1
            stepSize: 0.01
            value: 0
            text: qsTr("Background Opacity: %1").arg(value)
        }

        LineSpacer {}

        SimpleTextField {
            id: titleField
            width: parent.width
            text: fileTitle
            //: Title: value
            textLabel: qsTr("Title: %1").arg(text)
            dialogTitle: qsTr("Enter Title")
            placeholder: qsTr("title")
            // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
            inputRexExp: "^\\S.*"

            property string fileTitle: "untitled"

            Binding {
                target: titleField
                property: "fileTitle"
                value: titleField.text
            }
        }

        SimpleTextField {
            id: subjectField
            width: parent.width
            text: fileSubject
            //: Subject: value
            textLabel: qsTr("Subject: %1").arg(text)
            dialogTitle: qsTr("Enter Subject")
            placeholder: qsTr("subject")
            // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
            inputRexExp: "^\\S.*"

            property string fileSubject: ""

            Binding {
                target: subjectField
                property: "fileSubject"
                value: subjectField.text
            }
        }

        SimpleTextField {
            id: keywordsField
            width: parent.width
            text: fileKeywords
            //: Keywords: value
            textLabel: qsTr("Keywords: %1").arg(text)
            dialogTitle: qsTr("Enter Keywords")
            placeholder: qsTr("keywords")
            // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
            inputRexExp: "^\\S.*"

            property string fileKeywords: ""

            Binding {
                target: keywordsField
                property: "fileKeywords"
                value: keywordsField.text
            }
        }

        SimpleTextField {
            id: licenseField
            width: parent.width
            text: fileLicense
            //: License/Rights: value
            textLabel: qsTr("License/Rights: %1").arg(text)
            dialogTitle: qsTr("Enter License/Rights")
            placeholder: qsTr("license/rights")
            // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
            inputRexExp: "^\\S.*"

            property string fileLicense: ""

            Binding {
                target: licenseField
                property: "fileLicense"
                value: licenseField.text
            }
        }

        MultiLineTextField {
            id: descriptionField
            width: parent.width
            text: fileDescription
            //: Description: value
            textLabel: qsTr("Description: %1").arg(text)
            dialogTitle: qsTr("Enter Description")
            placeholder: qsTr("description")
            // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
            inputRexExp: "^\\S.*"

            property string fileDescription: ""

            Binding {
                target: descriptionField
                property: "fileDescription"
                value: descriptionField.text
            }
        }


    }
}
