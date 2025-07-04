/* Krita - CanvasScreen.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "coreQML"
import "panels"
import "toolControls"

Rectangle {
    id: canvasScreen
    anchors.fill: parent
    color: SharedProps.selectedPalette.window

    property Item openedPanel: null

    function openPanel(panel) {
        if(openedPanel) {
            openedPanel.visible = false;
            if(openedPanel === panel) {
                openedPanel = null;
                return;
            }
        }
        panel.visible = true;
        openedPanel = panel;
    }

    function closeOpenedPanel() {
        if(openedPanel) {
            openedPanel.visible = false;
            openedPanel = null;
        }
    }

    function closeFile() {
        canvasScreen.closeOpenedPanel();
        // TODO: confirmation dialog if file not saved
        canvasScreenLoader.active = false; // qmllint disable unqualified
    }

    onWidthChanged: {
        closeOpenedPanel();
        forceActiveFocus();
    }

    onHeightChanged: {
        closeOpenedPanel();
        forceActiveFocus();
    }

    // Click on canvas area
    MouseArea {
        anchors.fill: parent
    }

    // TODO: remove fake canvas area after adding real one...
    Rectangle {
        id: fakeCanvas
        anchors.fill: parent
        anchors.margins: SharedProps.mediumMargins
        color: "#ffffff"
        Image {
            mipmap: true
            anchors.fill: parent
            anchors.margins: 2 * SharedProps.bigMargins
            source: "images/home-title.png"
            fillMode: Image.PreserveAspectFit
        }
    }

    // Tool specific controls (before Top bar as behind it)
    ToolControls {
        id: toolControls
        anchors.top: topBar.bottom
        anchors.topMargin: -SharedProps.defaultRadius
        visible: !SharedProps.showCanvasOnly
    }

    // Top Quick-Access bar
    Rectangle {
        id: topBar
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: -SharedProps.defaultBorderWidth
        }
        height: SharedProps.buttonSize + SharedProps.smallMargins * 2 + SharedProps.defaultBorderWidth
        color: SharedProps.selectedPalette.base
        border.color: SharedProps.selectedPalette.accent
        border.width: SharedProps.defaultBorderWidth
        visible: !SharedProps.showCanvasOnly

        SimpleButton {
            id: homeButton
            anchors {
                left: parent.left
                bottom: parent.bottom
                margins: SharedProps.smallMargins
            }
            icon.source: "../images/copies/" + SharedProps.themePrefix + "go-home.svg"
            onClicked: {
                canvasScreen.closeFile()
            }
        }

        Image {
            id: listLeftArrow
            anchors {
                top: homeButton.top
                left: homeButton.right
                bottom: homeButton.bottom
                leftMargin: SharedProps.smallMargins
            }
            width: Math.floor(SharedProps.buttonSize * 0.5)
            sourceSize.height: height
            fillMode: Image.PreserveAspectFit
            visible: !buttonsList.atXBeginning
            source: "images/newIcons/" + SharedProps.themePrefix + "scrollArrow.svg"
            mirror: true
        }


        Image {
            id: listRightArrow
            anchors {
                top: barSettingsButton.top
                right: barSettingsButton.left
                bottom: barSettingsButton.bottom
                rightMargin: SharedProps.smallMargins
            }
            width: listLeftArrow.width
            sourceSize.height: height
            fillMode: Image.PreserveAspectFit
            visible: !buttonsList.atXEnd
            source: "images/newIcons/" + SharedProps.themePrefix + "scrollArrow.svg"
        }

        SimpleButton {
            id: barSettingsButton
            anchors {
                right: parent.right
                bottom: parent.bottom
                margins: SharedProps.smallMargins
            }
            icon.source: "../images/newIcons/" + SharedProps.themePrefix + "kebabMenu.svg"
            onClicked: {
                canvasScreen.openPanel(barSettingsPanel);
            }
            onPressed: console.log("settings pressed")
        }

        MouseArea {
            // Mouse Area to extend swipe area of the bar's Flickable, to allow starting a swipe from the side arrows
            anchors {
                left: listLeftArrow.left
                right: listRightArrow.right
                top: parent.top
                bottom: parent.bottom
            }
            enabled: buttonsList.contentWidth > buttonsList.width

            property int initialX: 0
            property int initialBarX: 0

            onPressed: (mouse)=> {
                initialX = mouseX;
                initialBarX = buttonsList.contentX;
            }
            onMouseXChanged: {
                buttonsList.contentX = initialBarX + (initialX - mouseX);
            }
            onReleased: {
                buttonsList.returnToBounds();
            }
        }

        ListView {
            id: buttonsList
            anchors {
                top: homeButton.top
                left: listLeftArrow.right
                bottom: homeButton.bottom
                right: listRightArrow.left
                leftMargin: SharedProps.smallMargins
                rightMargin: SharedProps.smallMargins
            }
            spacing: SharedProps.smallMargins
            orientation: ListView.Horizontal
            pixelAligned: true
            clip: true
            delegate: Loader {
                required property string buttonSource
                required property bool selected
                required property bool checkable
                required property string iconName
                required property string iconFolder
                required property string text

                source: buttonSource
                visible: selected
                width: selected ? SharedProps.buttonSize : -buttonsList.spacing
            }
            model: SharedProps.barButtonsModel

            onDragStarted: {
                console.log("list drag")
            }

            onDraggingChanged: {
                if(dragging && toolCategoryPanel.visible) {
                    canvasScreen.closeOpenedPanel();
                }
            }
            // avoid poping-up toolCategoryPanel while dragging the bar
            onContentXChanged: {
                toolCategoryPanel.panelTimer.stop();
            }
        }
    }

    Column {
        id: panelButtonsColumn
        width: toolsPanelButton.width
        spacing: 0
        anchors.margins: -SharedProps.defaultRadius
        anchors.top: toolControls.bottom
        anchors.topMargin: 0
        visible: !SharedProps.showCanvasOnly

        states: [
            State {
                name: "leftPanel"
                when: SharedProps.panelLeftSide
                AnchorChanges {
                    target: panelButtonsColumn
                    anchors.left: canvasScreen.left // qmllint disable incompatible-type
                    anchors.right: undefined
                }
                AnchorChanges {
                    target: toolControls
                    anchors.left: canvasScreen.left // qmllint disable incompatible-type
                    anchors.right: undefined
                }
                AnchorChanges {
                    target: canvasOnlyButton
                    anchors.left: canvasScreen.left // qmllint disable incompatible-type
                    anchors.right: undefined
                }
            },
            State {
                name: "rightPanel"
                when: !SharedProps.panelLeftSide
                AnchorChanges {
                    target: panelButtonsColumn
                    anchors.left: undefined
                    anchors.right: canvasScreen.right // qmllint disable incompatible-type
                }
                AnchorChanges {
                    target: toolControls
                    anchors.left: undefined
                    anchors.right: canvasScreen.right // qmllint disable incompatible-type
                }
                AnchorChanges {
                    target: canvasOnlyButton
                    anchors.left: undefined
                    anchors.right: canvasScreen.right // qmllint disable incompatible-type
                }
            }
        ]

        SidePanelButton {
            id: toolsPanelButton
            icon.source: SharedProps.selectedToolIconPath
            onClicked: {
                canvasScreen.openPanel(toolsPanel);
            }
        }
        SidePanelButton {
            id: presetsPanelButton
            Rectangle {
                anchors.fill: presetsPanelButton.contentItem
                anchors.margins: -SharedProps.defaultBorderWidth
                color: SharedProps.selectedPalette.accent
            }
            Image {
                anchors.fill: presetsPanelButton.contentItem
                source: SharedProps.selectedBrushPresetName ? "images/presetIcons/" + SharedProps.selectedBrushPresetName + ".kpp" : ""
                fillMode: Image.PreserveAspectFit

                // Modified preset icon
                Image {
                    z: 10
                    sourceSize.width: Math.floor(parent.width * 0.3)
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: Math.floor(parent.width * 0.1)
                    source: "images/copies/dirty-preset.svg"
                    visible: SharedProps.selectedBrushPresetDirty
                }
            }
            onClicked: {
                canvasScreen.openPanel(brushPresetsPanel);
            }
        }
        SidePanelButton {
            id: layersPanelButton
            icon.source: "../images/newIcons/" + SharedProps.themePrefix + "layersPanel.svg"
            onClicked: {
                canvasScreen.openPanel(layersPanel);
            }
        }
        SidePanelButton {
            id: colorsPanelButton
            Item {
                anchors.fill: colorsPanelButton.contentItem
                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.right: parent.right
                    border.width: SharedProps.defaultBorderWidth
                    border.color: SharedProps.selectedPalette.accent
                    width: parent.width * 0.7
                    height: width
                    color: SharedProps.backgroundColor
                }
                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    border.width: SharedProps.defaultBorderWidth
                    border.color: SharedProps.selectedPalette.accent
                    width: parent.width * 0.7
                    height: width
                    color: SharedProps.foregroundColor
                }
            }
            onClicked: {
                canvasScreen.openPanel(colorsPanel);
            }
        }
        SidePanelButton {
            id: othersPanelButton
            icon.source: "../images/newIcons/" + SharedProps.themePrefix + "kebabMenu.svg"
            contentItem.rotation: 90
            onClicked: {
                canvasScreen.openPanel(othersPanel);
            }
        }
    }

    SidePanelButton {
        id: canvasOnlyButton
        anchors.bottom: parent.bottom
        anchors.margins: -SharedProps.defaultRadius
        width: height
        height: SharedProps.buttonSize + SharedProps.margins + SharedProps.defaultRadius
        contentItem.anchors.bottomMargin: SharedProps.margins + SharedProps.defaultRadius
        opacity: 0.7
        icon.source: "../images/newIcons/" + SharedProps.themePrefix + "canvasOnly.svg"
        onClicked: {
            canvasScreen.forceActiveFocus();
            canvasScreen.closeOpenedPanel();
            SharedProps.showCanvasOnly = !SharedProps.showCanvasOnly;
        }
    }

    // Place panels above bar and side buttons!
    BarSettingsPanel{
        id: barSettingsPanel
    }

    ToolsPanel {
        id: toolsPanel
    }

    BrushPresetsPanel {
        id: brushPresetsPanel
    }

    LayersPanel {
        id: layersPanel
    }

    ColorsPanel {
        id: colorsPanel
    }

    OthersPanel {
        id: othersPanel
    }

    ToolCategoryPanel {
        id: toolCategoryPanel
    }
}
