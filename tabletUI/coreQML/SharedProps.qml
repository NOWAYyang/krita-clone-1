/* Krita - SharedProps.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma Singleton
import QtQuick
import "../colorTabs/paletteComponents"

QtObject {
    id: sharedProps

    readonly property Palette kritaDark: Palette {
        accent: "#4a4a4a"
        alternateBase: "#292929"
        base: "#383838"
        light: "#4a4a4a"
        text: "#d0d0d0"
        highlightedText: "#f2f2f2"
        highlight: "#53728E"
        window: "#7f7f7f"
    }

    readonly property Palette kritaBright: Palette {
        accent: "#b0b0b0"
        alternateBase: "#f4f4f4"
        base: "#e4e4e4"
        light: "#f2f2f2"
        text: "#272727"
        highlightedText: "#080808"
        highlight: "#55a1ef"
        window: "#7f7f7f"
    }

    readonly property list<color> colorLabels: [
        "#00000000",
        "#5794B8",
        "#84AA41",
        "#CCBE40",
        "#D29241",
        "#975F41",
        "#C53838",
        "#A262AF",
        "#7D7E79"
    ]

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

    property bool showCanvasOnly: false

    // max value for scale slider, rounded to first decimal
    readonly property real maxScaleFactorAllowed: Math.max(1,
        Math.floor(Math.min(screenWidth, screenHeight) / (idealButtonSize * 10) * 10) / 10)
    property real scaleFactor: 1 // Controled by the scale slider for user customization.
    readonly property int baseButtonSize: Math.min(maxButtonSize, idealButtonSize)
    readonly property int buttonSize: baseButtonSize * scaleFactor
    readonly property int smallMargins: buttonSize * 0.125
    readonly property int margins: buttonSize * 0.25
    readonly property int mediumMargins: buttonSize * 0.5
    readonly property int bigMargins: buttonSize

    // fixed values not impacted by scaleFactor, used mostly in HomeScreen to avoid too much jumping while moving scale slider.
    readonly property int fixedSmallMargins: baseButtonSize * 0.125
    readonly property int fixedMargins: baseButtonSize * 0.25
    readonly property int fixedMediumMargins: baseButtonSize * 0.5
    readonly property int fixedBigMargins: baseButtonSize

    readonly property int labelHeight: buttonSize * 0.5
    readonly property int defaultRadius: buttonSize * 0.125
    readonly property int defaultBorderWidth: Math.ceil(buttonSize * 0.03)

    readonly property int panelWidth: screenWidth > buttonSize * 11 ? buttonSize * 10 : screenWidth

    property bool panelLeftSide: false

    // TODO: replace with color managed colors, and update colorsPanelButton and colorTabs...
    property color foregroundColor: "#42a7ff"
    property color backgroundColor: "#ffffff"

    property real brushPresetOpacity: 100
    property real brushPresetFlow: 100
    property real brushPresetSize: 10
    property string brushPresetBlendingMode: "Normal"

    property string selectedBrushPresetUid: "13"
    property string selectedBrushPresetName: "c)_Pencil-1_Hard"
    property bool selectedBrushPresetDirty: false

    property string selectedTool: "krita_tool_freehand"
    readonly property url selectedToolIconPath: "../images/tools/" + SharedProps.themePrefix + selectedTool + ".svg"
    property url selectedToolControls: "PaintToolControls.qml"
    property url selectedToolOptions: "PaintToolOptions.qml"

    onSelectedToolChanged: {
        switch(selectedTool) {
            case "krita_tool_freehand":
                selectedToolControls = "PaintToolControls.qml";
                selectedToolOptions = "PaintToolOptions.qml";
                break;

            // Color tools
            case "krita_tool_color_sampler":
                selectedToolControls = "ColorSamplerControls.qml";
                selectedToolOptions = "ColorSamplerToolOptions.qml";
                break;

            // View tools
            case "tool_pan":
                selectedToolControls = "ViewToolControls.qml";
                selectedToolOptions = "PanToolOptions.qml";
                break;
            case "tool_zoom":
                selectedToolControls = "ZoomToolControls.qml";
                selectedToolOptions = "ZoomToolOptions.qml";
                break;

            // Selection tools
            case "tool_outline_selection":
                selectedToolControls = "SelectionToolControls.qml";
                selectedToolOptions = "SelectionToolsOptions.qml";
                break;
            case "tool_polygonal_selection":
                selectedToolControls = "SelectionToolControls.qml";
                selectedToolOptions = "PolygonalSelectionToolOptions.qml";
                break;
            case "tool_rect_selection":
            case "tool_elliptical_selection":
            case "tool_contiguous_selection":
            case "tool_similar_selection":
            case "tool_path_selection":
            case "tool_magnetic_selection":
                selectedToolControls = "SelectionToolControls.qml";
                selectedToolOptions = "PlaceHolderToolOptions.qml";
                break;

            default:
                selectedToolControls = "PaintToolControls.qml";
                selectedToolOptions = "PlaceHolderToolOptions.qml";
        }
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

    property ToolCategoryObject paintingTools: ToolCategoryObject {
        selectedTool : "krita_tool_freehand"
        toolList : [
            "krita_tool_freehand",
            "krita_tool_dyna",
            "krita_tool_multihand"
        ]
    }

    property ToolCategoryObject geometryTools: ToolCategoryObject {
        selectedTool: "krita_tool_line"
        toolList: [
            "krita_tool_line",
            "krita_tool_rectangle",
            "krita_tool_ellipse",
            "krita_tool_polygon",
            "polyline",
            "krita_draw_path",
            "krita_tool_freehandvector"
        ]
    }

    property ToolCategoryObject vectorTools: ToolCategoryObject {
        selectedTool: "draw-text"
        toolList: [
            "select",
            "draw-text",
            "shape_handling",
            "calligraphy"
        ]
    }

    property ToolCategoryObject manipulationTools: ToolCategoryObject {
        selectedTool: "krita_tool_transform"
        toolList: [
            "krita_tool_transform",
            "krita_tool_move",
            "tool_crop"
        ]
    }

    property ToolCategoryObject colorTools: ToolCategoryObject {
        selectedTool: "krita_tool_color_sampler"
        toolList: [
            "krita_tool_gradient",
            "krita_tool_color_sampler",
            "krita_tool_lazybrush",
            "krita_tool_smart_patch",
            "krita_tool_color_fill",
            "krita_tool_enclose_and_fill"
        ]
    }

    property ToolCategoryObject helpTools: ToolCategoryObject {
        selectedTool: "krita_tool_assistant"
        toolList: [
            "krita_tool_assistant",
            "krita_tool_measure",
            "krita_tool_reference_images"
        ]
    }

    property ToolCategoryObject selectionTools: ToolCategoryObject {
        selectedTool: "tool_outline_selection"
        toolList: [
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

    property ToolCategoryObject viewTools: ToolCategoryObject {
        selectedTool: "tool_pan"
        toolList: [
            "tool_zoom",
            "tool_pan"
        ]
    }

    // Temporary palette list used in ColorSamplerToolOptions
    property list<string> paletteNameList: [
        "Animation Color Set",
        "Concept-cookie",
        "Default",
        "Gradient",
        "Markers",
        "PixelArt 16",
        "PixelArt 32"
    ]

    // Temporary tool options, shared between tool options and tool controls items.
    property QtObject colorSamplerToolOptions: QtObject {
        property int sampleMode: 0 // 0 is current layer, 1 is all layers
        property bool updateColor: true
        property bool addToPalette: false
        property string selectedPaletteName: sharedProps.paletteNameList[selectedPaletteIndex]
        property int selectedPaletteIndex: 0
        property int radius: 1
        property int blend: 100
        property bool asPercentage: false

        property color pickedColor: "#0379FF"

        property list<string> colorValues: asPercentage ?
            [
                parseFloat((pickedColor.r * 100).toFixed(4)),
                parseFloat((pickedColor.g * 100).toFixed(4)),
                parseFloat((pickedColor.b * 100).toFixed(4)),
                parseFloat((pickedColor.a * 100).toFixed(4))
            ] :
            [
                Math.round(pickedColor.r * 255),
                Math.round(pickedColor.g * 255),
                Math.round(pickedColor.b * 255),
                Math.round(pickedColor.a * 255)
            ]
    }

    property QtObject zoomToolOptions: QtObject {
        property bool zoomMode: true // true is Zoom In, false is Zoom Out
    }

    // properties shared by most selection tools
    property QtObject selectionToolsOptions: QtObject {
        property bool mode: false // false is pixel mode, true is vector mode
        property int actionIndex: 0 // 0 to 4 for actions in actionNames list
        property list<string> actionNames: [
            qsTr("Replace"),
            qsTr("Intersect"),
            qsTr("Add"),
            qsTr("Subtract"),
            qsTr("Symmetric difference")
        ]
        property list<string> actionIcons: [
            "../images/copies/" + sharedProps.themePrefix + "selection_replace.svg",
            "../images/copies/" + sharedProps.themePrefix + "selection_intersect.svg",
            "../images/copies/" + sharedProps.themePrefix + "selection_add.svg",
            "../images/copies/" + sharedProps.themePrefix + "selection_subtract.svg",
            "../images/copies/" + sharedProps.themePrefix + "selection_symmetric_difference.svg"
        ]
    }

    property QtObject freehandSelectionToolOptions: QtObject {
        property bool antialiasing: true
        property int grow: 0
        property int feather: 0
    }

    property QtObject polygonalSelectionToolOptions: QtObject {
        property bool antialiasing: true
        property int grow: 0
        property int feather: 0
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

    property PaletteObject selectedColorPalette: testPalette
    property var paletteList: [
        {
            "uid": "1",
            "palette": testPalette,
            "name": testPalette.title,
            "iconSource": "",
            "tags": ["Default Palettes"]
        },
        {
            "uid": "2",
            "palette": testPalette2,
            "name": testPalette2.title,
            "iconSource": "",
            "tags": ["My Palettes"]
        }
    ]

    property PaletteObject testPalette2: PaletteObject {
        title: "An Empty Palette"
        columns: 4
        groups: [
            SwatchGroup {
                rows: 1
                swatches: [
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    }
                ]
            }
        ]
    }

    property PaletteObject testPalette: PaletteObject {
        title: "My Test Palette"
        columns: 12
        groups: [
            SwatchGroup {
                rows: 1
                swatches: [
                    Swatch {
                        swatchId: "1"
                        swatchName: "Color 1"
                        swatchColor: "#000011"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "2"
                        swatchName: "Color 2"
                        swatchColor: "#000022"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "3"
                        swatchName: "Color 3"
                        swatchColor: "#000033"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "4"
                        swatchName: "Color 4"
                        swatchColor: "#000044"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "5"
                        swatchName: "Color 5"
                        swatchColor: "#000055"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "6"
                        swatchName: "Color 6"
                        swatchColor: "#000066"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "7"
                        swatchName: "Color 7"
                        swatchColor: "#000077"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "8"
                        swatchName: "Color 8"
                        swatchColor: "#000088"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "9"
                        swatchName: "Color 9"
                        swatchColor: "#000099"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "10"
                        swatchName: "Color 10"
                        swatchColor: "#0000AA"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "11"
                        swatchName: "Color 11"
                        swatchColor: "#0000BB"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "12"
                        swatchName: "Color 12"
                        swatchColor: "#0000CC"
                        isSpot: false
                    }
                ]
            },
            SwatchGroup {
                groupTitle: "Group 1"
                rows: 2
                swatches: [
                    Swatch {
                        swatchId: "01"
                        swatchName: "Color 01"
                        swatchColor: "#110011"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "02"
                        swatchName: "Color 02"
                        swatchColor: "#220022"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "03"
                        swatchName: "Color 03"
                        swatchColor: "#330033"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "04"
                        swatchName: "Color 04"
                        swatchColor: "#440044"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "05"
                        swatchName: "Color 05"
                        swatchColor: "#550055"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "06"
                        swatchName: "Color 06"
                        swatchColor: "#660066"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "07"
                        swatchName: "Color 07"
                        swatchColor: "#770077"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "08"
                        swatchName: "Color 08"
                        swatchColor: "#880088"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "09"
                        swatchName: "Color 09"
                        swatchColor: "#990099"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "010"
                        swatchName: "Color 010"
                        swatchColor: "#AA00AA"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "011"
                        swatchName: "Color 011"
                        swatchColor: "#BB00BB"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "012"
                        swatchName: "Color 012"
                        swatchColor: "#CC00CC"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    }
                ]
            }
        ]
    }
}
