/* Krita - FoldableSection.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Item {
    id: foldableSection
    width: parent.width
    height: folded ? sectionButton.height : sectionButton.height + sectionContainer.height
    clip: true

    property bool folded: true
    property alias title: sectionButtonLabel.text
    property alias sectionComponent: sectionContent.sourceComponent

    Rectangle {
        id: sectionButton
        width: parent.width
        height: SharedProps.buttonSize
        border.width: SharedProps.defaultBorderWidth
        border.color: Qt.rgba(borderColor.r, borderColor.g, borderColor.b, 0.5)
        color: SharedProps.selectedPalette.accent

        property color borderColor: foldableSection.folded ? SharedProps.selectedPalette.accent : SharedProps.selectedPalette.text

        MouseArea {
            id: sectionButtonClick
            anchors.fill: parent
            onClicked: {
                foldableSection.folded = !foldableSection.folded;
            }
        }

        DefaultLabel {
            id: sectionButtonLabel
            color: sectionButtonClick.pressed ? SharedProps.selectedPalette.highlightedText : SharedProps.selectedPalette.text
            anchors {
                left: parent.left
                right: sectionButtonIcon.left
                verticalCenter: parent.verticalCenter
            }
        }

        Image {
            id: sectionButtonIcon
            anchors {
                right: parent.right
                top: parent.top
                bottom: parent.bottom
                margins: SharedProps.smallMargins
            }
            width: height
            sourceSize.width: width
            source: "../images/newIcons/" + SharedProps.themePrefix + "dropdownArrow.svg"
            rotation: foldableSection.folded ? 90 : 0
        }
    }

    Rectangle {
        id: sectionContainer
        width: parent.width
        height: sectionContent.item ? sectionContent.item.height + SharedProps.smallMargins : 0 // qmllint disable missing-property
        color: SharedProps.selectedPalette.accent
        opacity: 0.2
        y: sectionButton.height
    }

    Loader {
        id: sectionContent
        width: parent.width - SharedProps.margins
        x: SharedProps.smallMargins
        y: sectionButton.height
    }
}
