/* Krita - MobileTextField.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

// A component to enter text on mobile with virtual keyboard.
// The text input is at the top to avoid being overlapped by any kind of android virtual keyboard.
import QtQuick

Item {
    id: mobileTextField
    anchors.fill: parent
    visible: false

    // close dialog on window size change, same as for panels, as sourceItem might be gone.
    onWidthChanged: closed();
    onHeightChanged: closed();

    property string title: ""
    property alias text: textInput.text
    property alias placeholderText: placeholderText.text
    property string inputRegExp: ""
    property Component optionalComponent: null
    property Item sourceItem: null

    property alias closeButton: closeButton
    property alias okButton: okButton

    readonly property bool isHorizontal: width >= height

    signal open(title_: string, text_: string, placeholderText_: string, inputRegExp_: string, optionalComponent_: Component, sourceItem_: Item)
    signal accepted()
    signal closed()

    Component.onCompleted: {
        textInput.accepted.connect(accepted);
    }

    onOpen: (title_, text_, placeholderText_, inputRegExp_, optionalComponent_, sourceItem_) => {
        mobileTextField.title = title_;
        mobileTextField.text = text_;
        mobileTextField.placeholderText = placeholderText_;
        mobileTextField.inputRegExp = inputRegExp_;
        mobileTextField.optionalComponent = optionalComponent_;
        mobileTextField.sourceItem = sourceItem_;
        mobileTextField.visible = true;
        textInput.forceActiveFocus();
    }

    onAccepted: {
        // send text to source item
        sourceItem.text = textInput.displayText;
        closed();
    }

    onClosed: {
        // reset all properties
        mobileTextField.visible = false;
        mobileTextField.title = "";
        mobileTextField.text = "";
        mobileTextField.placeholderText = "";
        mobileTextField.inputRegExp = "";
        mobileTextField.optionalComponent = null;
        mobileTextField.sourceItem = null;
        // reset both buttons visible in case they've been hidden
        closeButton.visible = true;
        okButton.visible = true;
    }

    Rectangle {
        anchors.fill: parent
        color: SharedProps.selectedPalette.base
        opacity: 0.75
    }

    MouseArea {
        anchors.fill: parent
    }

    states: [
        State {
            name: "horizontalLayout"
            when: mobileTextField.isHorizontal
            PropertyChanges {
                inputArea {
                    width: Math.min(600, mobileTextField.width - 4 * SharedProps.bigMargins)
                }
            }
        },
        State {
            name: "verticalLayout"
            when: !mobileTextField.isHorizontal
            PropertyChanges {
                inputArea {
                    width: mobileTextField.width - 2 * SharedProps.margins
                }
            }
        }
    ]

    Rectangle {
        id: titleArea
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        height: SharedProps.buttonSize
        color: SharedProps.selectedPalette.base

        DefaultLabel {
            id: panelTitle
            text: mobileTextField.title
            anchors {
                left: parent.left
                right: parent.right
                margins: SharedProps.margins
                verticalCenter: parent.verticalCenter
            }
        }
    }

    Rectangle {
        id: inputArea
        anchors.top: titleArea.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        height: SharedProps.buttonSize + 2 * SharedProps.smallMargins
        radius: SharedProps.defaultRadius
        color: SharedProps.selectedPalette.base
        border.width: SharedProps.defaultBorderWidth
        border.color: SharedProps.selectedPalette.accent

        SimpleButton {
            id: closeButton
            anchors {
                top: parent.top
                left: parent.left
                margins: SharedProps.smallMargins
            }
            icon.source: "../images/newIcons/" + SharedProps.themePrefix + "closePanel.svg"
            onClicked: mobileTextField.closed()
        }
        Rectangle {
            id: inputBg
            anchors {
                top: parent.top
                left: closeButton.right
                right: okButton.left
                margins: SharedProps.smallMargins
            }
            height: SharedProps.buttonSize
            radius: height
            color: SharedProps.selectedPalette.alternateBase

            TextInput {
                id: textInput
                anchors {
                    fill: parent
                    leftMargin: inputBg.radius
                    rightMargin: inputBg.radius
                }
                clip: true
                color: SharedProps.selectedPalette.text
                font.pixelSize: height * 0.5
                font.bold: true
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                inputMethodHints: Qt.ImhNoPredictiveText
                activeFocusOnPress: true
                validator: RegularExpressionValidator { regularExpression: RegExp(mobileTextField.inputRegExp) }


            }
            DefaultLabel {
                id: placeholderText
                anchors.centerIn: parent
                width: textInput.width
                visible: textInput.text === ""
                opacity: 0.5
                font.bold: true
            }
        }
        SimpleButton {
            id: okButton
            anchors {
                top: parent.top
                right: parent.right
                margins: SharedProps.smallMargins
            }
            enabled: textInput.acceptableInput
            icon.source: "../images/newIcons/" + SharedProps.themePrefix + "ok.svg"
            onClicked: {
                textInput.accepted();
            }
        }
    }

    Loader {
        id: optionalContent
        sourceComponent: mobileTextField.optionalComponent
        width: inputArea.width
        anchors {
            top: inputArea.bottom
            bottom: parent.verticalCenter
            margins: SharedProps.margins
            topMargin: SharedProps.smallMargins
            bottomMargin: 0
            horizontalCenter: parent.horizontalCenter
        }
    }
}
