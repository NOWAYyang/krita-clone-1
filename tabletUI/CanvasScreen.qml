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
        canvasScreen.visible = false; // TODO: confirmation dialog if file not saved
    }

    onWidthChanged: {
        closeOpenedPanel();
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

    // Tool specific controls
    ToolControls {
        id: toolControls
        anchors.top: topBar.bottom
        anchors.topMargin: -SharedProps.defaultRadius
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

        SimpleButton {
            id: homeButton
            anchors {
                left: parent.left
                bottom: parent.bottom
                leftMargin: SharedProps.mediumMargins
                bottomMargin: SharedProps.smallMargins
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
            width: Math.floor(SharedProps.buttonSize * 0.25)
            sourceSize.width: width
            sourceSize.height: height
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
            sourceSize.width: width
            sourceSize.height: height
            visible: !buttonsList.atXEnd
            source: "images/newIcons/" + SharedProps.themePrefix + "scrollArrow.svg"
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

        SimpleButton {
            id: barSettingsButton
            anchors {
                right: parent.right
                bottom: parent.bottom
                rightMargin: SharedProps.mediumMargins
                bottomMargin: SharedProps.smallMargins
            }
            icon.source: "../images/newIcons/" + SharedProps.themePrefix + "kebabMenu.svg"
            onClicked: {
                canvasScreen.openPanel(barSettingsPanel);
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
                source: SharedProps.selectedBrushPresetName ? "images/presetIcons/" + SharedProps.selectedBrushPresetName : ""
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

    PopUpMenuPanel {
        id: fileMenuPanel
        anchors.top: topBar.bottom
        anchors.topMargin: -SharedProps.defaultBorderWidth
        maxHeight: SharedProps.screenHeight - 2 * SharedProps.buttonSize
        menuFunctions: {
            "newFile": function() {
                canvasScreen.closeOpenedPanel();
                canvasScreen.openPanel(dialogCreate);
            },
            "openFile": function() {
                canvasScreen.closeOpenedPanel();
                console.log("Open file selector");
            },
            "saveFile": function() {
                canvasScreen.closeOpenedPanel();
                console.log("Save file");
            },
            "saveAsFile": function() {
                canvasScreen.closeOpenedPanel();
                console.log("Open save file dialog");
            },
            "saveIncremental": function() {
                canvasScreen.closeOpenedPanel();
                console.log("Save incremental");
            },
            "closeFile": function() {
                canvasScreen.closeOpenedPanel();
                canvasScreen.closeFile();
            }
        }

        menuModel: ListModel {
            ListElement {
                isSpacer: false
                text: qsTr("New...")
                trigger: "newFile"
            }
            ListElement {
                isSpacer: false
                text: qsTr("Open...")
                trigger: "openFile"
            }
            ListElement {
                isSpacer: true
                text: ""
                trigger: ""
            }
            ListElement {
                isSpacer: false
                text: qsTr("Save")
                trigger: "saveFile"
            }
            ListElement {
                isSpacer: false
                text: qsTr("Save as...")
                trigger: "saveAsFile"
            }
            ListElement {
                isSpacer: false
                text: qsTr("Save incremental")
                trigger: "saveIncremental"
            }
            ListElement {
                isSpacer: true
                text: ""
                trigger: ""
            }
            ListElement {
                isSpacer: false
                text: "Close"
                trigger: "closeFile"
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: SharedProps.selectedPalette.highlight
        opacity: 0.3
        visible: dialogCreate.visible
        MouseArea {
            anchors.fill: parent
            onClicked: {
                canvasScreen.closeOpenedPanel();
            }
        }
    }
    DialogCreate {
        id: dialogCreate
    }
}
