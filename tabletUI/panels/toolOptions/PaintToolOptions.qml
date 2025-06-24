/* Krita - PaintToolOptions.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
pragma ComponentBehavior: Bound
import QtQuick
import "../../coreQML"

Item {
    id: paintToolOptions
    width: parent.width
    height: childrenRect.height

    property int halfWidth: (width - SharedProps.margins) * 0.5

    Column {
        width: parent.width
        height: childrenRect.height
        spacing: SharedProps.margins

        Row {
            id: smoothingRow
            width: parent.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            DefaultLabel {
                id: smoothingLabel
                width: paintToolOptions.halfWidth
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Brush Smoothing:")
            }

            SimpleComboBox {
                id: smoothingSelector
                width: paintToolOptions.halfWidth
                menuContent: [
                    qsTr("None"),
                    qsTr("Basic"),
                    qsTr("Weighted"),
                    qsTr("Stabilizer"),
                    qsTr("Pixel")
                ]
                menuIndex: 1 // default to Basic smoothing...
            }
        }

        Loader {
            id: smoothingLoader
            width: parent.width
            sourceComponent: componentList[smoothingSelector.menuIndex]

            property var componentList: [
                emptyComponent,
                emptyComponent,
                weightedSettingsComponent,
                stabilizerSettingsComponent,
                emptyComponent
            ]
        }

        Component {
            id: emptyComponent
            Item {
                height: 0
                width: 0
            }
        }

        Component {
            id: weightedSettingsComponent
            Column {
                width: parent.width
                height: childrenRect.height
                spacing: SharedProps.margins

                // TODO: add linked sliders mode for Max/Min Speed Distance sliders
                Row {
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: paintToolOptions.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Max Speed Distance:")
                    }

                    TextSlider {
                        id: maxSpeedDistanceSlider
                        width: paintToolOptions.halfWidth
                        text: maxSpeedDistance
                        from: 1.4 //~Math.pow(3, 1/3), for a max value of 3
                        to: 10 //~Math.pow(1000, 1/3), for a max value of 1000
                        stepSize: 0.001
                        enabled: true
                        value: dividedValue

                        property real maxSpeedDistance: 50
                        property real dividedValue: Math.pow(maxSpeedDistance, 1/3)
                        property real multipliedValue: 1

                        onVisualPositionChanged: {
                            multipliedValue = Math.pow(value, 3).toFixed(1);
                            maxSpeedDistance = Math.min(1000, Math.max(3, multipliedValue));
                        }
                    }
                }

                Row {
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: paintToolOptions.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Min Speed Distance:")
                    }

                    TextSlider {
                        id: minSpeedDistanceSlider
                        width: paintToolOptions.halfWidth
                        text: minSpeedDistance
                        from: 1.4 //~Math.pow(3, 1/3), for a max value of 3
                        to: 10 //~Math.pow(1000, 1/3), for a max value of 1000
                        stepSize: 0.001
                        enabled: true
                        value: dividedValue

                        property real minSpeedDistance: 50
                        property real dividedValue: Math.pow(minSpeedDistance, 1/3)
                        property real multipliedValue: 1

                        onVisualPositionChanged: {
                            multipliedValue = Math.pow(value, 3).toFixed(1);
                            minSpeedDistance = Math.min(1000, Math.max(3, multipliedValue));
                        }
                    }
                }

                Row {
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: paintToolOptions.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Stroke Ending:")
                    }

                    TextSlider {
                        id: strokeEndingSlider
                        width: paintToolOptions.halfWidth
                        text: strokeEndingValue
                        stepSize: 0.01
                        from: 0
                        to: 1
                        value: 1

                        property real strokeEndingValue: value.toFixed(2)
                    }
                }

                Row {
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: paintToolOptions.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Smooth Pressure:")
                    }

                    SimpleCheckBox {
                        id: smoothPressureCheck
                        checked: false
                    }
                }

                Row {
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: paintToolOptions.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Scalable Distance:")
                    }

                    SimpleCheckBox {
                        id: scalableDistanceCheck
                        checked: false
                    }
                }
            }
        }

        Component {
            id: stabilizerSettingsComponent
            Column {
                width: parent.width
                height: childrenRect.height
                spacing: SharedProps.margins

                // TODO: add linked sliders mode for Max/Min Speed Sample sliders
                Row {
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: paintToolOptions.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Max Speed Sample:")
                    }

                    TextSlider {
                        id: maxSpeedSampleSlider
                        width: paintToolOptions.halfWidth
                        text: maxSpeedSample
                        from: 1.4 //~Math.pow(3, 1/3), for a max value of 3
                        to: 10 //~Math.pow(1000, 1/3), for a max value of 1000
                        stepSize: 0.001
                        enabled: true
                        value: dividedValue

                        property real maxSpeedSample: 50
                        property real dividedValue: Math.pow(maxSpeedSample, 1/3)
                        property real multipliedValue: 1

                        onVisualPositionChanged: {
                            multipliedValue = Math.pow(value, 3).toFixed(1);
                            maxSpeedSample = Math.min(1000, Math.max(3, multipliedValue));
                        }
                    }
                }

                Row {
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: paintToolOptions.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Min Speed Sample:")
                    }

                    TextSlider {
                        id: minSpeedSampleSlider
                        width: paintToolOptions.halfWidth
                        text: minSpeedSample
                        from: 1.4 //~Math.pow(3, 1/3), for a max value of 3
                        to: 10 //~Math.pow(1000, 1/3), for a max value of 1000
                        stepSize: 0.001
                        enabled: true
                        value: dividedValue

                        property real minSpeedSample: 50
                        property real dividedValue: Math.pow(minSpeedSample, 1/3)
                        property real multipliedValue: 1

                        onVisualPositionChanged: {
                            multipliedValue = Math.pow(value, 3).toFixed(1);
                            minSpeedSample = Math.min(1000, Math.max(3, multipliedValue));
                        }
                    }
                }

                Row {
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: paintToolOptions.halfWidth - delayCheck.width - SharedProps.margins
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Delay:")
                    }

                    SimpleCheckBox {
                        id: delayCheck
                        checked: false
                    }

                    TextSlider {
                        id: delaySlider
                        enabled: delayCheck.checked
                        width: paintToolOptions.halfWidth
                        //: Stabilizer Delay value in pixels
                        text: qsTr("%1 px").arg(delayValue)
                        from: 0
                        to: 7.94 //~Math.pow(500, 1/3), for a max value of 500
                        stepSize: 0.001
                        value: dividedValue

                        property int delayValue: 0
                        property real dividedValue: Math.pow(delayValue, 1/3)
                        property real multipliedValue: 1

                        onVisualPositionChanged: {
                            multipliedValue = Math.pow(value, 3).toFixed(1);
                            delayValue = Math.min(500, Math.max(0, multipliedValue));
                        }
                    }
                }

                Row {
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: paintToolOptions.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Finish Line:")
                        opacity: finishLineCheck.enabled ? 1 : 0.5
                    }

                    SimpleCheckBox {
                        id: finishLineCheck
                        enabled: !delayCheck.checked
                        checked: false
                    }
                }

                Row {
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    DefaultLabel {
                        width: paintToolOptions.halfWidth
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Stabilize Sensors:")
                    }

                    SimpleCheckBox {
                        id: stabilizeSensorsCheck
                        checked: false
                    }
                }
            }
        }

        Rectangle {
            id: spacer
            width: parent.width
            height: SharedProps.defaultBorderWidth
            color: SharedProps.selectedPalette.accent
        }

        Row {
            id: snapRow
            width: parent.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            SimpleCheckBox {
                id: snapCheckBox
                checked: false
            }

            DefaultLabel {
                id: snapLabel
                width: parent.width - SharedProps.margins - snapCheckBox.width
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Snap to Assistants")
            }
        }

        Column {
            id: snapColumn
            width: parent.width
            height: childrenRect.height
            spacing: SharedProps.margins
            visible: snapCheckBox.checked

            Row {
                width: parent.width
                height: SharedProps.buttonSize
                spacing: SharedProps.margins

                DefaultLabel {
                    width: paintToolOptions.halfWidth
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Magnetism:")
                }

                TextSlider {
                    id: magnetismSlider
                    width: paintToolOptions.halfWidth
                    from: 0
                    to: 1000
                    value: 1000
                }
            }

            Row {
                width: parent.width
                height: SharedProps.buttonSize
                spacing: SharedProps.margins

                DefaultLabel {
                    width: paintToolOptions.halfWidth
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Snap to Single Line:")
                }

                SimpleCheckBox {
                    id: snapSingleLineCheck
                    checked: true
                }
            }

            Row {
                width: parent.width
                height: SharedProps.buttonSize
                spacing: SharedProps.margins

                DefaultLabel {
                    width: paintToolOptions.halfWidth
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Snap Eraser:")
                }

                SimpleCheckBox {
                    id: snapEraserCheck
                    checked: false
                }
            }
        }
    }
}
