/* Krita - PopUpPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Rectangle {
    id: popUpPanel
    color: SharedProps.selectedPalette.base
    width: SharedProps.panelWidth
    border.width: SharedProps.defaultBorderWidth
    border.color: SharedProps.selectedPalette.accent
    visible: false

    property bool isDialogPanel: false

    property string title: ""
    property alias sourceComponent: panelLoader.sourceComponent
    property alias panelItem: panelLoader.item

    // set to true for child/page panels
    property bool isChildPanel: false
    // source to load child panel
    property alias childPanelSource: childPanelLoader.source
    // can be useful to acces those in some cases
    property alias childPanel: childPanelLoader.item
    property alias childPanelLoader: childPanelLoader

    signal previous()
    signal closed()
    signal closeChild()
    signal closeParent()

    // Previous button is only visible for child panels
    onPrevious: {
        parent.parent.childPanelSource = "";
    }

    // Default close panel
    onClosed: {
        if(childPanelSource != "") {
            closeChild();
        } else if(isChildPanel) {
            closeParent();
        } else if(visible && !isDialogPanel) {
            canvasScreen.closeOpenedPanel(); // qmllint disable unqualified
        } else if(visible) {
            dialogLoader.source = "";
        }
    }

    onVisibleChanged: {
        if(!visible) {
            closed();
        }
    }

    onCloseChild: {
        childPanelLoader.item.closed(); // qmllint disable missing-property
    }

    onCloseParent: {
        var parentPanel = parent.parent;
        parentPanel.childPanelSource = "";
        parentPanel.closed();
    }

    states: [
        State {
            name: "leftPanel"
            when: SharedProps.panelLeftSide && !popUpPanel.isDialogPanel
            AnchorChanges {
                target: popUpPanel
                anchors.left: popUpPanel.parent.left // qmllint disable incompatible-type
                anchors.right: undefined
                anchors.horizontalCenter: undefined
            }
        },
        State {
            name: "rightPanel"
            when: !SharedProps.panelLeftSide && !popUpPanel.isDialogPanel
            AnchorChanges {
                target: popUpPanel
                anchors.left: undefined
                anchors.right: popUpPanel.parent.right // qmllint disable incompatible-type
                anchors.horizontalCenter: undefined
            }
        },
        State {
            name: "dialogPanel"
            when: popUpPanel.isDialogPanel
            AnchorChanges {
                target: popUpPanel
                anchors.left: undefined
                anchors.right: undefined
                anchors.horizontalCenter: popUpPanel.parent.horizontalCenter // qmllint disable incompatible-type
            }
        }
    ]

    // click on panel
    MouseArea {
        anchors.fill: parent
        onWheel: (wheel)=> wheel.accepted = true;
        onClicked: parent.forceActiveFocus();
    }

    SimpleButton {
        id: previousButton
        visible: popUpPanel.isChildPanel
        anchors {
            top: parent.top
            left: parent.left
            margins: SharedProps.margins
        }
        icon.source: "../images/newIcons/" + SharedProps.themePrefix + "back.svg"
        onClicked: popUpPanel.previous()
    }

    DefaultLabel {
        id: panelTitle
        text: popUpPanel.title
        anchors {
            left: previousButton.right
            right: closeButton.left
            margins: SharedProps.smallMargins
            verticalCenter: previousButton.verticalCenter
        }
    }

    SimpleButton {
        id: closeButton
        anchors {
            top: parent.top
            right: parent.right
            margins: SharedProps.margins
        }
        icon.source: "../images/newIcons/" + SharedProps.themePrefix + "closePanel.svg"
        onClicked: popUpPanel.closed()
    }

    Loader {
        id: panelLoader
        anchors.top: previousButton.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: SharedProps.margins
        anchors.topMargin: SharedProps.smallMargins
    }

    Loader {
        id: childPanelLoader
        anchors.fill: parent
    }
}
