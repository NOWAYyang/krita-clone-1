/* Krita - PopUpMenuPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

Item {
    id: popUpMenuPanel
    x: (-width + parent.width) * 0.5
    y: parent.height + SharedProps.defaultBorderWidth
    width: SharedProps.buttonSize * 5
    height: Math.min(menuListView.childrenRect.height + SharedProps.margins * 2,
                     popUpMenuPanel.maxHeight)
    visible: menuVisible

    readonly property Item rootItem: Window.contentItem
    property int maxHeight: Window.height
    property bool menuVisible: false
    property alias currentIndex: menuListView.currentIndex

    property ListModel menuModel: ListModel {}
    property var menuFunctions: {}

    function hideMenu() {
        popUpMenuPanel.menuVisible = false;
        menuBackground.x = 0;
        menuBackground.y = 0;
        menuBackground.z = 0;
        menuBackground.parent = popUpMenuPanel;
    }

    function showMenu() {
        if(popUpMenuPanel.visible) {
            return;
        }
        popUpMenuPanel.currentIndex = -1;
        var menuGlobalPosition = popUpMenuPanel.mapToItem(rootItem, 0, 0);
        var isOnTop = menuGlobalPosition.y > maxHeight * 0.5
        if(isOnTop) {
            menuGlobalPosition.y -= height + y + SharedProps.defaultBorderWidth;
        }
        var maxX = Window.width - width
        var maxY = Window.height - height;
        var menuGlobalX = Math.max(0, Math.min(menuGlobalPosition.x, maxX))
        var menuGlobalY = Math.max(0, Math.min(menuGlobalPosition.y, maxY));
        menuBackground.parent = Window.contentItem;
        // put the menu on top of all other items
        for(var i = 0; i < Window.contentItem.children.length; i++) {
            var itemZ = Window.contentItem.children[i].z
            menuBackground.z = Math.max(menuBackground.z, itemZ);
        }
        menuBackground.x = menuGlobalX;
        menuBackground.y = menuGlobalY;
        popUpMenuPanel.menuVisible = true;
        menuListView.contentY = 0;
        menuListView.forceActiveFocus();
    }

    Rectangle {
        id: menuBackground
        visible: popUpMenuPanel.menuVisible
        color: SharedProps.selectedPalette.base
        border.color: SharedProps.selectedPalette.accent
        border.width: SharedProps.defaultBorderWidth
        width: popUpMenuPanel.width
        height: popUpMenuPanel.height

        MouseArea {
            anchors.fill: parent
            onWheel: (wheel)=> wheel.accepted = true;
        }

        ListView {
            id: menuListView
            anchors.fill: parent
            anchors.margins: SharedProps.defaultBorderWidth
            anchors.topMargin: SharedProps.margins
            anchors.bottomMargin: SharedProps.margins
            pixelAligned: true
            clip: true
            model: popUpMenuPanel.menuModel
            currentIndex: -1

            delegate: Rectangle {
                id: listItem
                required property bool hasSpacer
                required property string text
                required property string trigger

                width: menuListView.width
                height: hasSpacer ? SharedProps.buttonSize + SharedProps.defaultBorderWidth : SharedProps.buttonSize
                color: menuClick.pressed ? SharedProps.selectedPalette.accent :
                    (ListView.isCurrentItem ? SharedProps.selectedPalette.highlight : "transparent")

                function clicked() {
                    popUpMenuPanel.menuFunctions[listItem.trigger]();
                    popUpMenuPanel.hideMenu();
                }

                MouseArea {
                    id: menuClick
                    anchors.fill: parent
                    onClicked: {
                        listItem.clicked();
                    }
                }

                DefaultLabel {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: SharedProps.margins
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    text: listItem.text
                    color: menuClick.pressed || listItem.ListView.isCurrentItem ? SharedProps.selectedPalette.highlightedText : SharedProps.selectedPalette.text
                }

                Rectangle {
                    id: spacer
                    visible: listItem.hasSpacer
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: SharedProps.defaultBorderWidth
                    color: SharedProps.selectedPalette.accent
                }
            }

            Keys.onPressed: (event) => {
                if(event.key == Qt.Key_Enter || event.key == Qt.Key_Return) {
                    if(menuListView.currentItem) {
                        menuListView.currentItem.clicked(); // qmllint disable missing-property
                    } else {
                        popUpMenuPanel.hideMenu();
                    }
                }
            }

            onActiveFocusChanged: {
                if(!activeFocus && !popUpMenuPanel.parent.activeFocus && popUpMenuPanel.menuVisible) {
                    popUpMenuPanel.hideMenu();
                }
            }
        }
    }
}

