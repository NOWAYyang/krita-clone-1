/* Krita - ManipToolControls.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

Item {
    id: controlsArea

    property bool isZoomTool: false

    HorizontalScrollBar {
        model: ObjectModel {
            Row {
                visible: controlsArea.isZoomTool
                width: Math.ceil(childrenRect.width)
                height: SharedProps.buttonSize
                SimpleCheckBox {
                    id: zoomToolMode
                    checked: SharedProps.zoomToolOptions.zoomMode // qmllint disable missing-property

                    function setChecked(_checked) {
                        SharedProps.zoomToolOptions.zoomMode = _checked;
                    }
                }
                Item {
                    // use an Item with 2 labels to always keep width of longest lable
                    height: SharedProps.labelHeight
                    width: Math.max(inLabel.contentWidth, outLabel.contentWidth)
                    anchors.verticalCenter: parent.verticalCenter

                    DefaultLabel {
                        id: inLabel
                        fontSizeMode: Text.VerticalFit
                        horizontalAlignment: Text.AlignLeft
                        visible: zoomToolMode.checked
                        text: qsTr("Zoom In")
                    }
                    DefaultLabel {
                        id: outLabel
                        fontSizeMode: Text.VerticalFit
                        horizontalAlignment: Text.AlignLeft
                        visible: !zoomToolMode.checked
                        text: qsTr("Zoom Out")
                    }
                }
            }

            SimpleButton {
                id: zoomInButton
                icon.source: "../images/copies/" + SharedProps.themePrefix + "zoom-in.svg"
                onClicked: {
                    console.log("Zoom in..."); // TODO...
                }
            }

            SimpleButton {
                id: zoomOutButton
                icon.source: "../images/copies/" + SharedProps.themePrefix + "zoom-out.svg"
                onClicked: {
                    console.log("Zoom out..."); // TODO...
                }
            }

            SimpleButton {
                id: zoomOriginalButton
                icon.source: "../images/copies/" + SharedProps.themePrefix + "zoom-original.svg"
                onClicked: {
                    console.log("Zoom 100%..."); // TODO...
                }
            }

            SimpleButton {
                id: zoomFitButton
                icon.source: "../images/copies/" + SharedProps.themePrefix + "zoom-fit.svg"
                onClicked: {
                    console.log("Zoom fit..."); // TODO...
                }
            }

            SimpleButton {
                id: rotateRightButton
                icon.source: "../images/copies/" + SharedProps.themePrefix + "rotate-canvas-right.svg"
                onClicked: {
                    console.log("Rotate right..."); // TODO...
                }
            }

            SimpleButton {
                id: rotateLeftButton
                icon.source: "../images/copies/" + SharedProps.themePrefix + "rotate-canvas-left.svg"
                onClicked: {
                    console.log("Rotate left..."); // TODO...
                }
            }

            SimpleButton {
                id: resetRotationButton
                icon.source: "../images/copies/" + SharedProps.themePrefix + "rotation-reset.svg"
                onClicked: {
                    console.log("Reset canvas rotation..."); // TODO...
                }
            }
        }
    }
}
