/* Krita - LayerItem.qml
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

    property bool alphaDisabled: false
    property bool alphaLocked: false
    property bool layerStyleEnabled: false
    property var layerStyles: []
    property string blendingMode: "Normal"
    property real layerOpacity: 100

    property int colorOverlayMaskIndex: -1

    layerPropsButtons: layerButtonsComponent

    Component {
        id: layerButtonsComponent
        Row {
            layoutDirection: Qt.RightToLeft

            LayerItemButton {
                id: alphaLockButton
                height: parent.height
                checked: layerItem.alphaLocked
                opacity: layerItem.layerVisible && checked ? 1 : 0.5
                icon.source: checked ?
                    "../images/copies/" + SharedProps.themePrefix + "bar-transparency-locked.svg" :
                    "../images/copies/" + SharedProps.themePrefix + "bar-transparency-unlocked.svg"
                onCheckedChanged: {
                    layerItem.alphaLocked = checked;
                }
            }
            LayerItemButton {
                id: alphaDisabledButton
                height: parent.height
                checked: layerItem.alphaDisabled
                opacity: layerItem.layerVisible && checked ? 1 : 0.5
                icon.source: checked ?
                    "../images/copies/" + SharedProps.themePrefix + "transparency-disabled.svg" :
                    "../images/copies/" + SharedProps.themePrefix + "transparency-enabled.svg"
                onCheckedChanged: {
                    layerItem.alphaDisabled = checked;
                }
            }
            LayerItemButton {
                id: lockedButton
                height: parent.height
                checked: layerItem.locked
                opacity: layerItem.layerVisible && checked ? 1 : 0.5
                icon.source: checked ?
                    "../images/copies/" + SharedProps.themePrefix + "layer-locked.svg" :
                    "../images/copies/" + SharedProps.themePrefix + "layer-unlocked.svg"
                onCheckedChanged: {
                    layerItem.locked = checked;
                }
            }
            LayerItemButton {
                id: layerStyleButton
                visible: layerItem.layerStyles.length > 0
                height: parent.height
                checked: layerItem.layerStyleEnabled
                opacity: layerItem.layerVisible && checked ? 1 : 0.5
                icon.source: checked ?
                    "../images/copies/" + SharedProps.themePrefix + "layer-style-enabled.svg" :
                    "../images/copies/" + SharedProps.themePrefix + "layer-style-disabled.svg"
                onCheckedChanged: {
                    layerItem.layerStyleEnabled = checked;
                }
            }
            Item {
                id: colorOverlayButton
                visible: (layerItem.colorOverlayMaskIndex > -1 &&
                    layerItem.layerList.count > layerItem.colorOverlayMaskIndex) ?
                        layerItem.layerList.get(layerItem.colorOverlayMaskIndex).layerVisible : // qmllint disable missing-property
                        false
                height: parent.height
                width: SharedProps.buttonSize
                opacity: layerItem.layerVisible ? 1 : 0.5

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: SharedProps.smallMargins
                    border.width: SharedProps.defaultBorderWidth
                    border.color: SharedProps.selectedPalette.text
                    color: colorOverlayButton.visible ?
                        layerItem.layerList.get(layerItem.colorOverlayMaskIndex).maskColor : // qmllint disable missing-property
                        "transparent"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        console.log("Open color overlay properties") // TODO
                    }
                }
            }
        }
    }
}
