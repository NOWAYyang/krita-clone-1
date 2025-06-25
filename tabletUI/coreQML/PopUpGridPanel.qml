/* Krita - PopUpGridPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

Item {
    id: popUpGridPanel
    x: (-width + parent.width) * 0.5
    y: parent.height + SharedProps.defaultBorderWidth
    visible: menuVisible

    readonly property Item rootItem: Window.contentItem
    property int maxHeight: Window.height
    property bool menuVisible: false
    property alias currentIndex: menuGridView.currentIndex
    property alias menuGridView: menuGridView // When using it, set menuGridView delegate and cellWidth/cellHeight

    property ListModel menuModel: ListModel {}
    property var menuFunctions: {}

    function hideMenu() {
        popUpGridPanel.menuVisible = false;
        menuBackground.x = 0;
        menuBackground.y = 0;
        menuBackground.z = 0;
        menuBackground.parent = popUpGridPanel;
    }

    function showMenu() {
        if(popUpGridPanel.visible) {
            return;
        }
        popUpGridPanel.currentIndex = -1;
        var menuGlobalPosition = popUpGridPanel.mapToItem(rootItem, 0, 0);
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
        popUpGridPanel.menuVisible = true;
        menuGridView.contentY = 0;
        menuGridView.forceActiveFocus();
    }

    Rectangle {
        id: menuBackground
        visible: popUpGridPanel.menuVisible
        color: SharedProps.selectedPalette.base
        border.color: SharedProps.selectedPalette.accent
        border.width: SharedProps.defaultBorderWidth
        width: popUpGridPanel.width
        height: popUpGridPanel.height

        MouseArea {
            anchors.fill: parent
            onWheel: (wheel)=> wheel.accepted = true;
        }

        GridView {
            id: menuGridView
            anchors.fill: parent
            anchors.margins: SharedProps.smallMargins
            pixelAligned: true
            clip: true
            model: popUpGridPanel.menuModel
            currentIndex: -1

            Keys.onPressed: (event) => {
                if(event.key == Qt.Key_Enter || event.key == Qt.Key_Return) {
                    if(menuGridView.currentItem) {
                        menuGridView.currentItem.clicked(); // qmllint disable missing-property
                    } else {
                        popUpGridPanel.hideMenu();
                    }
                }
            }

            onActiveFocusChanged: {
                if(!activeFocus && !popUpGridPanel.parent.activeFocus && popUpGridPanel.menuVisible) {
                    popUpGridPanel.hideMenu();
                }
            }
        }
    }
}


