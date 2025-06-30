/* Krita - HorizontalScrollBar.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Item {
    id: horizontalScrollBar
    width: parent.width
    height: SharedProps.buttonSize

    property alias model: scrollBarRepeater.model
    property alias delegate: scrollBarRepeater.delegate // used when model is not an ObjectModel
    property alias scrollBarRepeater: scrollBarRepeater

    property alias scrollBar: scrollBar

    MouseArea {
        // Mouse Area to extend swipe area of the bar's Flickable, to allow starting a swipe from the side arrows area
        anchors.fill: parent
        enabled: scrollBar.contentWidth > scrollBar.width

        property int initialX: 0
        property int initialBarX: 0
        property Flickable scrollBar: scrollBar

        onPressed: {
            initialX = mouseX;
            initialBarX = scrollBar.contentX;
        }
        onMouseXChanged: {
            scrollBar.contentX = initialBarX + (initialX - mouseX);
        }
        onReleased: {
            scrollBar.returnToBounds();
        }
    }

    Image {
        id: leftArrow
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: Math.floor(SharedProps.buttonSize * 0.5)
        height: SharedProps.buttonSize
        sourceSize.height: height
        fillMode: Image.PreserveAspectFit
        visible: !scrollBar.atXBeginning
        source: "../images/newIcons/" + SharedProps.themePrefix + "scrollArrow.svg"
        mirror: true
    }

    Item {
        id: flickLayout
        anchors {
            left: leftArrow.right
            right: rightArrow.left
            margins: SharedProps.smallMargins
            verticalCenter: parent.verticalCenter
        }
    }

    Flickable {
        id: scrollBar
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(contentWidth, flickLayout.width)
        height: parent.height
        contentWidth: scrollBarContent.width
        contentHeight: scrollBarContent.height
        flickableDirection: Flickable.AutoFlickIfNeeded
        pixelAligned: true
        clip: true

        Row {
            id: scrollBarContent
            width: childrenRect.width
            height: childrenRect.height
            spacing: SharedProps.margins

            Repeater {
                id: scrollBarRepeater
            }
        }
    }

    Image {
        id: rightArrow
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: leftArrow.width
        height: leftArrow.height
        sourceSize.height: height
        fillMode: Image.PreserveAspectFit
        visible: !scrollBar.atXEnd
        source: "../images/newIcons/" + SharedProps.themePrefix + "scrollArrow.svg"
    }
}
