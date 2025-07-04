/* Krita - MobileTextArea.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

// A component to enter text blocks on mobile with virtual keyboard.
// The text area is at the top to avoid being overlapped by any kind of android virtual keyboard.
import QtQuick
import QtQuick.Controls.Basic

Item {
    id: mobileTextArea
    anchors.fill: parent
    visible: false

    // close dialog on window size change, same as for panels, as sourceItem might be gone.
    onWidthChanged: closed();
    onHeightChanged: closed();

    property string title: ""
    property alias text: textArea.text
    property alias placeholderText: placeholderText.text
    property Component optionalComponent: null
    property Item sourceItem: null

    property alias closeButton: closeButton
    property alias okButton: okButton

    readonly property bool isHorizontal: width >= height

    signal open(title_: string, text_: string, placeholderText_: string, optionalComponent_: Component, sourceItem_: Item)
    signal accepted()
    signal closed()

    onOpen: (title_, text_, placeholderText_, optionalComponent_, sourceItem_) => {
        mobileTextArea.title = title_;
        mobileTextArea.text = text_;
        mobileTextArea.placeholderText = placeholderText_;
        mobileTextArea.optionalComponent = optionalComponent_;
        mobileTextArea.sourceItem = sourceItem_;
        mobileTextArea.visible = true;
        textArea.forceActiveFocus();
    }

    onAccepted: {
        // send text to source item
        sourceItem.text = textArea.text;
        closed();
    }

    onClosed: {
        // reset all properties
        mobileTextArea.visible = false;
        mobileTextArea.title = "";
        mobileTextArea.text = "";
        mobileTextArea.placeholderText = "";
        mobileTextArea.optionalComponent = null;
        mobileTextArea.sourceItem = null;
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
            when: mobileTextArea.isHorizontal
            PropertyChanges {
                inputArea {
                    width: Math.min(800, mobileTextArea.width - 4 * SharedProps.bigMargins)
                }
            }
        },
        State {
            name: "verticalLayout"
            when: !mobileTextArea.isHorizontal
            PropertyChanges {
                inputArea {
                    width: mobileTextArea.width - 2 * SharedProps.margins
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
            text: mobileTextArea.title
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
        height: SharedProps.buttonSize * 3 + 2 * SharedProps.smallMargins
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
            onClicked: mobileTextArea.closed()
        }
        Rectangle {
            id: inputBg
            anchors {
                top: parent.top
                left: closeButton.right
                right: okButton.left
                margins: SharedProps.smallMargins
            }
            height: SharedProps.buttonSize * 3
            radius: SharedProps.defaultRadius
            color: SharedProps.selectedPalette.alternateBase

            Flickable {
                id: textFlick
                anchors {
                    fill: parent
                    margins: inputBg.radius
                }
                contentWidth: textArea.contentWidth
                contentHeight: textArea.contentHeight
                clip: true
                flickableDirection: Flickable.VerticalFlick

                function ensureVisible(r) {
                    if (contentX >= r.x)
                        contentX = r.x;
                    else if (contentX+width <= r.x+r.width)
                        contentX = r.x+r.width-width;
                    if (contentY >= r.y)
                        contentY = r.y;
                    else if (contentY+height <= r.y+r.height)
                        contentY = r.y+r.height-height;
                }

                TextArea {
                    id: textArea
                    width: textFlick.width
                    color: SharedProps.selectedPalette.text
                    font.pixelSize: SharedProps.labelHeight * 0.7
                    wrapMode: TextEdit.Wrap
                    inputMethodHints: Qt.ImhNoPredictiveText
                    activeFocusOnPress: true
                    onCursorRectangleChanged: textFlick.ensureVisible(cursorRectangle)
                }
            }

            DefaultLabel {
                id: placeholderText
                anchors.centerIn: parent
                width: textArea.width
                visible: textArea.text === ""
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
            enabled: true
            icon.source: "../images/newIcons/" + SharedProps.themePrefix + "ok.svg"
            onClicked: {
                mobileTextArea.accepted();
            }
        }
    }

    Loader {
        id: optionalContent
        sourceComponent: mobileTextArea.optionalComponent
        anchors {
            top: inputArea.bottom
            bottom: parent.verticalCenter
            left: parent.left
            right: parent.right
            margins: SharedProps.margins
            topMargin: SharedProps.smallMargins
            bottomMargin: 0
        }
    }
}
