/* Krita - GroupLayerItem.qml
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

    // TODO: refactor with not-hardcoded alpha channel index...
    property bool alphaDisabled: !layerItem.channelList.channelActive[3] // qmllint disable missing-property
    property bool passThrough: false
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
                id: passThroughButton
                height: parent.height
                opacity: checked ? 1 : 0.5
                icon.source: checked ?
                    "../images/copies/" + SharedProps.themePrefix + "passthrough-enabled.svg" :
                    "../images/copies/" + SharedProps.themePrefix + "passthrough-disabled.svg"
                Binding {
                    target: passThroughButton
                    property: "checked"
                    value: layerItem.passThrough
                }
                onCheckedChanged: {
                    layerItem.passThrough = checked;
                }
            }
            LayerItemButton {
                id: alphaDisabledButton
                height: parent.height
                opacity: checked ? 1 : 0.5
                icon.source: checked ?
                    "../images/copies/" + SharedProps.themePrefix + "transparency-disabled.svg" :
                    "../images/copies/" + SharedProps.themePrefix + "transparency-enabled.svg"
                Binding {
                    target: alphaDisabledButton
                    property: "checked"
                    value: !layerItem.channelList.channelActive[3] // qmllint disable missing-property
                }
                onCheckedChanged: {
                    layerItem.channelList.channelActive[3] = !checked; // qmllint disable missing-property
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
            LayerItemButton {
                id: layerStyleButton
                visible: layerItem.layerStyles.length > 0
                height: parent.height
                opacity: checked ? 1 : 0.5
                icon.source: checked ?
                    "../images/copies/" + SharedProps.themePrefix + "layer-style-enabled.svg" :
                    "../images/copies/" + SharedProps.themePrefix + "layer-style-disabled.svg"
                Binding {
                    target: layerStyleButton
                    property: "checked"
                    value: layerItem.layerStyleEnabled
                }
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

