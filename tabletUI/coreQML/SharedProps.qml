/* Krita - SharedProps.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma Singleton
import QtQuick

QtObject {

    // Set default screen size and density values, but they are actually fetched on application start.
    property int screenWidth: 1920
    property int screenHeight: 1080
    property real pixelDensity: 5 // per mm
    // Value to make sure we can fit at least 10 buttons, or actully 9 + margins, on any side.
    readonly property real maxButtonSize: Math.min(screenWidth, screenHeight) * 0.1
    // Value for buttons of 1cm according to given screen pixelDensity
    readonly property real idealButtonSize: pixelDensity * 10

    property bool isDarkTheme: true
    readonly property Palette selectedPalette: isDarkTheme ? kritaDark : kritaBright
    readonly property string themePrefix: isDarkTheme ? "light_" : "dark_"

    // max value for scale slider, rounded to first decimal
    readonly property real maxScaleFactorAllowed: Math.max(1,
        Math.round(Math.min(screenWidth, screenHeight) / (idealButtonSize * 10) * 10) / 10)
    property real scaleFactor: 1 // Controled by the scale slider for user customization.
    readonly property int baseButtonSize: Math.min(maxButtonSize, idealButtonSize)
    readonly property int buttonSize: baseButtonSize * scaleFactor
    readonly property int smallMargins: baseButtonSize * 0.125
    readonly property int margins: baseButtonSize * 0.25
    readonly property int mediumMargins: baseButtonSize * 0.5
    readonly property int bigMargins: baseButtonSize

    readonly property int labelHeight: buttonSize * 0.5
    readonly property int defaultRadius: baseButtonSize * 0.125
    readonly property int defaultBorderWidth: Math.ceil(baseButtonSize * 0.03)

    readonly property int panelWidth: screenWidth > buttonSize * 11 ? buttonSize * 10 : screenWidth

    property bool panelLeftSide: false

    // TODO: replace with color managed colors, and update colorsPanelButton...
    property color foregroundColor: "#42a7ff"
    property color backgroundColor: "#000000"

    property real brushPresetOpacity: 100
    property real brushPresetFlow: 100
    property real brushPresetSize: 10
    property string brushPresetBlendingMode: "Normal"

    property string selectedBrushPresetUid: ""
    property string selectedBrushPresetName: ""
    property bool selectedBrushPresetDirty: false

    property string selectedTool: "krita_tool_freehand"
    readonly property url selectedToolIconPath: "../images/tools/" + SharedProps.themePrefix + selectedTool + ".svg"

    readonly property Palette kritaDark: Palette {
        accent: "#4a4a4a"
        alternateBase: "#292929"
        base: "#383838"
        light: "#4a4a4a"
        text: "#C0C0C0"
        highlightedText: "#f2f2f2"
        highlight: "#53728E"
        window: "#7f7f7f"
    }

    readonly property Palette kritaBright: Palette {
        accent: "#979797"
        alternateBase: "#f4f4f4"
        base: "#d4d4d4"
        light: "#f2f2f2"
        text: "#282828"
        highlightedText: "#121212"
        highlight: "#55a1ef"
        window: "#7f7f7f"
    }

    // layers are category 0
    readonly property list<string> layerTypes: [
        "Paint Layer", "Group Layer", "Clone Layer", "Vector Layer", "Filter Layer",
        "Fill Layer", "File Layer"
    ]
    // order kept in sync with layerTypes list for now, until better way to link them...
    readonly property list<string> layerTypeIcons: [
        "paintLayer.svg", "groupLayer.svg", "cloneLayer.svg", "vectorLayer.svg", "filterLayer.svg",
        "fillLayer.svg", "fileLayer.svg"
    ]

    // masks are category 1
    readonly property list<string> maskTypes: [
        "Transparency Mask", "Filter Mask", "Color Overlay Mask", "Colorize Mask",
        "Transform Mask", "Local Selection"
    ]
    // order kept in sync with maskTypes list for now, until better way to link them...
    readonly property list<string> maskTypeIcons: [
        "transparencyMask.svg", "filterMask.svg", "color-overlay.svg", "colorizeMask.svg",
        "transformMask.svg", "selectionMask.svg"
    ]

    property QtObject paintingTools: QtObject {
        property string selectedTool : "krita_tool_freehand"
        readonly property list<string> toolList : [
            "krita_tool_freehand",
            "krita_tool_dyna",
            "krita_tool_multihand"
        ]
    }

    property QtObject geometryTools: QtObject {
        property string selectedTool : "krita_tool_line"
        readonly property list<string> toolList : [
            "krita_tool_line",
            "krita_tool_rectangle",
            "krita_tool_ellipse",
            "krita_tool_polygon",
            "polyline",
            "krita_draw_path",
            "krita_tool_freehandvector"
        ]
    }

    property QtObject vectorTools: QtObject {
        property string selectedTool : "draw-text"
        readonly property list<string> toolList : [
            "select",
            "draw-text",
            "shape_handling",
            "calligraphy"
        ]
    }

    property QtObject manipulationTools: QtObject {
        property string selectedTool : "krita_tool_transform"
        readonly property list<string> toolList : [
            "krita_tool_transform",
            "krita_tool_move",
            "tool_crop"
        ]
    }

    property QtObject colorTools: QtObject {
        property string selectedTool : "krita_tool_color_sampler"
        readonly property list<string> toolList : [
            "krita_tool_gradient",
            "krita_tool_color_sampler",
            "krita_tool_lazybrush",
            "krita_tool_smart_patch",
            "krita_tool_color_fill",
            "krita_tool_enclose_and_fill"
        ]
    }

    property QtObject helpTools: QtObject {
        property string selectedTool : "krita_tool_assistant"
        readonly property list<string> toolList : [
            "krita_tool_assistant",
            "krita_tool_measure",
            "krita_tool_reference_images"
        ]
    }

    property QtObject selectionTools: QtObject {
        property string selectedTool : "tool_outline_selection"
        readonly property list<string> toolList : [
            "tool_rect_selection",
            "tool_elliptical_selection",
            "tool_polygonal_selection",
            "tool_outline_selection",
            "tool_contiguous_selection",
            "tool_similar_selection",
            "tool_path_selection",
            "tool_magnetic_selection"
        ]
    }

    property QtObject viewTools: QtObject {
        property string selectedTool : "tool_pan"
        readonly property list<string> toolList : [
            "tool_zoom",
            "tool_pan"
        ]
    }

    property ListModel barButtonsModel: ListModel {
        ListElement {
            buttonSource: "barButtons/FileButton.qml";
            selected: true;
            checkable: false;
            iconName: "document-new.svg";
            iconFolder: "copies";
            text: qsTr("File menu")
        }
        ListElement { buttonSource: "barButtons/PopUpPaletteButton.qml";
            selected: true;
            checkable: true;
            iconName: "popUpPalette.svg";
            iconFolder: "newIcons";
            text: qsTr("Pop-up palette")
        }
        ListElement { buttonSource: "barButtons/UndoButton.qml";
            selected: true;
            checkable: true;
            iconName: "edit-undo.svg";
            iconFolder: "copies";
            text: qsTr("Undo")
        }
        ListElement { buttonSource: "barButtons/RedoButton.qml";
            selected: true;
            checkable: true;
            iconName: "edit-redo.svg";
            iconFolder: "copies";
            text: qsTr("Redo")
        }
        ListElement { buttonSource: "barButtons/ViewCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "tool_pan.svg";
            iconFolder: "tools";
            text: qsTr("View tools")
        }
        ListElement { buttonSource: "barButtons/EraserModeButton.qml";
            selected: true;
            checkable: true;
            iconName: "draw-eraser.svg";
            iconFolder: "copies";
            text: qsTr("Eraser mode")
        }
        ListElement { buttonSource: "barButtons/LockAlphaButton.qml";
            selected: true;
            checkable: true;
            iconName: "bar-transparency-locked.svg";
            iconFolder: "copies";
            text: qsTr("Global transparency lock")
        }
        ListElement { buttonSource: "barButtons/ReloadPresetButton.qml";
            selected: true;
            checkable: true;
            iconName: "reload-preset.svg";
            iconFolder: "copies";
            text: qsTr("Reload brush preset")
        }
        ListElement { buttonSource: "barButtons/PaintingCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "krita_tool_freehand.svg";
            iconFolder: "tools";
            text: qsTr("Painting tools")
        }
        ListElement { buttonSource: "barButtons/ColorCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "krita_tool_color_sampler.svg";
            iconFolder: "tools";
            text: qsTr("Color tools")
        }
        ListElement { buttonSource: "barButtons/SelectionCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "tool_outline_selection.svg";
            iconFolder: "tools";
            text: qsTr("Selection tools")
        }
        ListElement { buttonSource: "barButtons/GeometryCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "krita_tool_line.svg";
            iconFolder: "tools";
            text: qsTr("Geometry tools")
        }
        ListElement { buttonSource: "barButtons/ManipulationCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "krita_tool_transform.svg";
            iconFolder: "tools";
            text: qsTr("Manipulation tools")
        }
        ListElement { buttonSource: "barButtons/HelpCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "krita_tool_assistant.svg";
            iconFolder: "tools";
            text: qsTr("Help tools")
        }
        ListElement { buttonSource: "barButtons/VectorCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "draw-text.svg";
            iconFolder: "tools";
            text: qsTr("Vector tools")
        }
        ListElement { buttonSource: "barButtons/MirrorViewButton.qml";
            selected: true;
            checkable: true;
            iconName: "mirror-view.svg";
            iconFolder: "copies";
            text: qsTr("Mirror view")
        }
        ListElement { buttonSource: "barButtons/HorizontalMirrorButton.qml";
            selected: true;
            checkable: true;
            iconName: "symmetry-horizontal.svg";
            iconFolder: "copies";
            text: qsTr("Horizontal mirror painting")
        }
        ListElement { buttonSource: "barButtons/VerticalMirrorButton.qml";
            selected: true;
            checkable: true;
            iconName: "symmetry-vertical.svg";
            iconFolder: "copies";
            text: qsTr("Vertical mirror painting")
        }
        ListElement { buttonSource: "barButtons/WraparoundButton.qml";
            selected: true;
            checkable: true;
            iconName: "wraparound.svg";
            iconFolder: "copies";
            text: qsTr("Wraparound mode")
        }
    }

    // copy of default model used to reset it
    property ListModel defaultBarButtonsModel: ListModel {
        ListElement {
            buttonSource: "barButtons/FileButton.qml";
            selected: true;
            checkable: false;
            iconName: "document-new.svg";
            iconFolder: "copies";
            text: qsTr("File menu")
        }
        ListElement { buttonSource: "barButtons/PopUpPaletteButton.qml";
            selected: true;
            checkable: true;
            iconName: "popUpPalette.svg";
            iconFolder: "newIcons";
            text: qsTr("Pop-up palette")
        }
        ListElement { buttonSource: "barButtons/UndoButton.qml";
            selected: true;
            checkable: true;
            iconName: "edit-undo.svg";
            iconFolder: "copies";
            text: qsTr("Undo")
        }
        ListElement { buttonSource: "barButtons/RedoButton.qml";
            selected: true;
            checkable: true;
            iconName: "edit-redo.svg";
            iconFolder: "copies";
            text: qsTr("Redo")
        }
        ListElement { buttonSource: "barButtons/ViewCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "tool_pan.svg";
            iconFolder: "tools";
            text: qsTr("View tools")
        }
        ListElement { buttonSource: "barButtons/EraserModeButton.qml";
            selected: true;
            checkable: true;
            iconName: "draw-eraser.svg";
            iconFolder: "copies";
            text: qsTr("Eraser mode")
        }
        ListElement { buttonSource: "barButtons/LockAlphaButton.qml";
            selected: true;
            checkable: true;
            iconName: "bar-transparency-locked.svg";
            iconFolder: "copies";
            text: qsTr("Global transparency lock")
        }
        ListElement { buttonSource: "barButtons/ReloadPresetButton.qml";
            selected: true;
            checkable: true;
            iconName: "reload-preset.svg";
            iconFolder: "copies";
            text: qsTr("Reload brush preset")
        }
        ListElement { buttonSource: "barButtons/PaintingCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "krita_tool_freehand.svg";
            iconFolder: "tools";
            text: qsTr("Painting tools")
        }
        ListElement { buttonSource: "barButtons/ColorCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "krita_tool_color_sampler.svg";
            iconFolder: "tools";
            text: qsTr("Color tools")
        }
        ListElement { buttonSource: "barButtons/SelectionCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "tool_outline_selection.svg";
            iconFolder: "tools";
            text: qsTr("Selection tools")
        }
        ListElement { buttonSource: "barButtons/GeometryCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "krita_tool_line.svg";
            iconFolder: "tools";
            text: qsTr("Geometry tools")
        }
        ListElement { buttonSource: "barButtons/ManipulationCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "krita_tool_transform.svg";
            iconFolder: "tools";
            text: qsTr("Manipulation tools")
        }
        ListElement { buttonSource: "barButtons/HelpCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "krita_tool_assistant.svg";
            iconFolder: "tools";
            text: qsTr("Help tools")
        }
        ListElement { buttonSource: "barButtons/VectorCategoryButton.qml";
            selected: true;
            checkable: true;
            iconName: "draw-text.svg";
            iconFolder: "tools";
            text: qsTr("Vector tools")
        }
        ListElement { buttonSource: "barButtons/MirrorViewButton.qml";
            selected: true;
            checkable: true;
            iconName: "mirror-view.svg";
            iconFolder: "copies";
            text: qsTr("Mirror view")
        }
        ListElement { buttonSource: "barButtons/HorizontalMirrorButton.qml";
            selected: true;
            checkable: true;
            iconName: "symmetry-horizontal.svg";
            iconFolder: "copies";
            text: qsTr("Horizontal mirror painting")
        }
        ListElement { buttonSource: "barButtons/VerticalMirrorButton.qml";
            selected: true;
            checkable: true;
            iconName: "symmetry-vertical.svg";
            iconFolder: "copies";
            text: qsTr("Vertical mirror painting")
        }
        ListElement { buttonSource: "barButtons/WraparoundButton.qml";
            selected: true;
            checkable: true;
            iconName: "wraparound.svg";
            iconFolder: "copies";
            text: qsTr("Wraparound mode")
        }
    }
}
