/* Krita - RoundCheckBox.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

// Used only for the Controls bar switch. In all other places, use SimpleCheckBox instead.
MouseArea {
    id: roundCheckBox
    height: SharedProps.buttonSize
    width: SharedProps.buttonSize

    property bool checked: false

    // default switch
    onClicked: {
        setChecked(!checked);
    }

    // override this if you need specific behavior
    function setChecked(_checked) {
        checked = _checked;
    }

    Rectangle {
        id: outlineRect
        anchors.fill: parent
        anchors.margins: SharedProps.margins
        radius: width
        opacity: roundCheckBox.enabled ? 1 : 0.3
        color: "transparent"
        border.width: SharedProps.defaultBorderWidth
        border.color: SharedProps.selectedPalette.text
    }

    Rectangle {
        id: checkedRect
        visible: roundCheckBox.checked
        opacity: outlineRect.opacity
        anchors.fill: parent
        anchors.margins: SharedProps.margins + SharedProps.defaultBorderWidth * 2
        radius: width
        color: SharedProps.selectedPalette.text
    }
}
