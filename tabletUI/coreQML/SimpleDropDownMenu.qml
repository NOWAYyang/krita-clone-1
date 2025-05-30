/* Krita - SimpleDropDownMenu.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: dropDownButton
    height: SharedProps.buttonSize
    text: menuContent[menuIndex]
    opacity: enabled ? 1 : 0.3

    property int maxHeight: SharedProps.screenHeight - SharedProps.bigMargins
    property list<string> menuContent: []
    property alias menuIndex: menuList.currentIndex

    function hideMenu() {
        checked = false;
        menuContainer.y = 0;
        z = 0;
    }

    function showMenu() {
        z = 100;
        var buttonGlobalPosition = dropDownButton.mapToGlobal(0, 0);
        var minY = SharedProps.mediumMargins;
        var maxY = Screen.height - SharedProps.mediumMargins - menuList.height;
        var menuGlobalY = Math.max(minY, Math.min(buttonGlobalPosition.y, maxY));
        menuContainer.y = dropDownButton.mapFromGlobal(0, menuGlobalY).y;
        checked = true;
        menuList.forceActiveFocus();

    }

    background: Rectangle {
        width: dropDownButton.width
        height: dropDownButton.height
        radius: SharedProps.defaultRadius
        border.color: SharedProps.selectedPalette.accent
        border.width: SharedProps.defaultBorderWidth
        color: dropDownButton.down || dropDownButton.checked ? SharedProps.selectedPalette.accent : SharedProps.selectedPalette.base
    }
    Text {
        text: dropDownButton.text
        color: dropDownButton.down ? SharedProps.selectedPalette.highlightedText : SharedProps.selectedPalette.text
        height: SharedProps.labelHeight
        anchors {
            verticalCenter: parent.verticalCenter
            left: dropDownButton.left
            right: dropDownButton.right
            leftMargin: SharedProps.margins
            rightMargin: SharedProps.buttonSize + SharedProps.smallMargins * 2
        }
        font.pixelSize: height
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        fontSizeMode: Text.Fit
        elide: Text.ElideRight
    }

    Image {
        anchors {
            right: parent.right
            top: parent.top
            bottom: parent.bottom
            margins: SharedProps.smallMargins
        }
        width: height
        source: "../images/newIcons/" + SharedProps.themePrefix + "dropdownArrow.svg"
        sourceSize.width: width
    }

    onClicked: {
        if(checked) {
            hideMenu();
        } else {
            showMenu();
        }
    }

    Rectangle {
        id: menuContainer
        visible: dropDownButton.checked
        width: parent.width
        height: visible ? menuList.height + 2 * SharedProps.defaultBorderWidth : 0
        color: SharedProps.selectedPalette.base
        border.color: SharedProps.selectedPalette.accent
        border.width: SharedProps.defaultBorderWidth

        ListView {
            id: menuList
            x: SharedProps.defaultBorderWidth
            y: SharedProps.defaultBorderWidth
            width: parent.width - 2 * SharedProps.defaultBorderWidth
            height: Math.min(childrenRect.height, dropDownButton.maxHeight)
            clip: true
            model: dropDownButton.menuContent
            delegate: Rectangle {
                id: menuItem
                width: menuList.width
                height: SharedProps.buttonSize
                color: menuItem.index === menuList.currentIndex || listItemClick.pressed ?
                    SharedProps.selectedPalette.highlight : "transparent"

                required property int index

                DefaultLabel {
                    anchors {
                        verticalCenter: parent.verticalCenter
                        right: parent.right
                        left: parent.left
                        margins: SharedProps.smallMargins
                        leftMargin: SharedProps.margins
                        rightMargin: SharedProps.margins
                    }
                    horizontalAlignment: Text.AlignLeft
                    text: dropDownButton.menuContent[menuItem.index]
                    color: menuItem.index === menuList.currentIndex || listItemClick.pressed ?
                        SharedProps.selectedPalette.highlightedText :
                        SharedProps.selectedPalette.text
                }

                MouseArea {
                    id: listItemClick
                    anchors.fill: parent
                    onClicked: {
                        menuList.currentIndex = menuItem.index;
                        dropDownButton.checked = false;
                    }
                }
            }

            Keys.onPressed: (event) => {
                if(event.key == Qt.Key_Enter || event.key == Qt.Key_Return) {
                    dropDownButton.hideMenu();
                }
            }

            onActiveFocusChanged: {
                if(!activeFocus) {
                    dropDownButton.hideMenu();
                }
            }
        }
    }
}
