/* Krita - SimpleComboBox.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: comboBoxButton
    height: SharedProps.buttonSize
    text: menuContent[currentIndex]
    opacity: enabled ? 1 : 0.3

    readonly property Item rootItem: Window.contentItem
    readonly property int maxHeight: Window.height
    property list<string> menuContent: []
    property int currentIndex: -1
    // needed to customize when it contains not only text
    property alias menuList: menuList
    property alias textLabel: textLabel

    // override this if you need specific behavior
    function setIndex(_index) {
        if(_index >= 0 && _index < menuList.count) {
            currentIndex = _index;
        } else {
            currentIndex = 0;
        }
    }

    function hideMenu() {
        checked = false;
        menuContainer.x = 0;
        menuContainer.y = 0;
        menuContainer.z = 0;
        menuContainer.parent = comboBoxButton;
    }

    function showMenu() {
        var buttonGlobalPosition = comboBoxButton.mapToItem(rootItem, 0, 0);
        var minY = 0;
        var maxY = rootItem.height - menuList.height;
        var menuGlobalY = Math.max(minY, Math.min(buttonGlobalPosition.y, maxY));
        menuContainer.parent = Window.contentItem;
        // put the menu on top of all other items
        for(var i=0; i < Window.contentItem.children.length; i++) {
            var itemZ = Window.contentItem.children[i].z
            menuContainer.z = Math.max(menuContainer.z, itemZ);
        }
        menuContainer.y = menuGlobalY;
        menuContainer.x = buttonGlobalPosition.x;
        checked = true;
        menuList.forceActiveFocus();
    }

    onVisibleChanged: {
        comboBoxButton.checked = false;
    }

    background: Rectangle {
        width: comboBoxButton.width
        height: comboBoxButton.height
        radius: SharedProps.defaultRadius
        border.color: SharedProps.selectedPalette.accent
        border.width: SharedProps.defaultBorderWidth
        color: comboBoxButton.down || comboBoxButton.checked ? SharedProps.selectedPalette.accent : SharedProps.selectedPalette.base
    }
    Text {
        id: textLabel
        text: comboBoxButton.text
        color: comboBoxButton.down ? SharedProps.selectedPalette.highlightedText : SharedProps.selectedPalette.text
        height: SharedProps.labelHeight
        anchors {
            verticalCenter: parent.verticalCenter
            left: comboBoxButton.left
            right: comboBoxButton.right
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

    Component {
        id: defaultMenuItem

        Rectangle {
            id: menuItem
            width: menuList.width
            height: SharedProps.buttonSize
            color: menuItem.index === menuList.currentIndex || listItemClick.pressed ?
            SharedProps.selectedPalette.highlight : "transparent"

            required property int index
            required property string modelData

            function selectItem() {
                comboBoxButton.setIndex(menuItem.index);
                comboBoxButton.checked = false;
            }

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
                text: menuItem.modelData
                color: menuItem.index === menuList.currentIndex || listItemClick.pressed ?
                SharedProps.selectedPalette.highlightedText :
                SharedProps.selectedPalette.text
            }

            MouseArea {
                id: listItemClick
                anchors.fill: parent
                onClicked: {
                    menuItem.selectItem();
                }
            }
        }
    }

    Rectangle {
        id: menuContainer
        visible: comboBoxButton.checked
        width: comboBoxButton.width
        height: visible ? menuList.height + 2 * SharedProps.defaultBorderWidth : 0
        color: SharedProps.selectedPalette.base
        border.color: SharedProps.selectedPalette.accent
        border.width: SharedProps.defaultBorderWidth

        ListView {
            id: menuList
            x: SharedProps.defaultBorderWidth
            y: SharedProps.defaultBorderWidth
            width: parent.width - 2 * SharedProps.defaultBorderWidth
            height: Math.min(childrenRect.height, comboBoxButton.maxHeight)
            pixelAligned: true
            clip: true
            currentIndex: comboBoxButton.currentIndex
            model: comboBoxButton.menuContent
            delegate: defaultMenuItem

            Keys.onPressed: (event) => {
                if(event.key == Qt.Key_Enter || event.key == Qt.Key_Return) {
                    if(menuList.currentItem) {
                        menuList.currentItem.selectItem(); // qmllint disable missing-property
                    } else {
                        comboBoxButton.checked = false;
                    }
                }
            }

            onActiveFocusChanged: {
                if(!activeFocus) {
                    comboBoxButton.checked = false;
                }
            }
        }
    }
}
