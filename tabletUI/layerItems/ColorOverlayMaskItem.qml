/* Krita - ColorOverlayMaskItem.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

BaseLayerItem {
    id: layerItem

    property color maskColor: "#ffffff"

    layerPropsButtons: layerButtonsComponent

    Component {
        id: layerButtonsComponent
        Row {
            layoutDirection: Qt.RightToLeft

            Item {
                id: colorOverlayButton
                height: parent.height
                width: SharedProps.buttonSize * 2
                opacity: layerItem.layerVisible ? 1 : 0.5

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: SharedProps.smallMargins
                    border.width: SharedProps.defaultBorderWidth
                    border.color: SharedProps.selectedPalette.text
                    color: layerItem.maskColor
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        console.log("Open color overlay properties?") // TODO
                    }
                }
            }
            LayerItemButton {
                id: lockedButton
                height: parent.height
                opacity: checked ? 1 : 0.5
                icon.source: checked ?
                    "../images/copies/" + SharedProps.themePrefix + "layer-locked.svg" :
                    "../images/copies/" + SharedProps.themePrefix + "layer-unlocked.svg"
                Binding {
                    target: lockedButton
                    property: "checked"
                    value: layerItem.locked
                }
                onCheckedChanged: {
                    layerItem.locked = checked;
                }
            }
        }
    }
}

