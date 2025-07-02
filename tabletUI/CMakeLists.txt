cmake_minimum_required(VERSION 3.16)

project(KritaTablet VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Gui Quick QuickControls2Basic)

qt_standard_project_setup(REQUIRES 6.6)

qt_add_executable(kritaTablet
    main.cpp
)

set_source_files_properties(coreQML/SharedProps.qml PROPERTIES
    QT_QML_SINGLETON_TYPE TRUE
)

qt_add_qml_module(kritaTablet
    URI kritaTabletModule
    VERSION 1.0
    QML_FILES
        CanvasScreen.qml
        HomeScreen.qml
        TabletUI.qml
        barButtons/ColorCategoryButton.qml
        barButtons/EraserModeButton.qml
        barButtons/FileButton.qml
        barButtons/GeometryCategoryButton.qml
        barButtons/HelpCategoryButton.qml
        barButtons/HorizontalMirrorButton.qml
        barButtons/LockAlphaButton.qml
        barButtons/ManipulationCategoryButton.qml
        barButtons/MirrorViewButton.qml
        barButtons/PaintingCategoryButton.qml
        barButtons/PopUpPaletteButton.qml
        barButtons/RedoButton.qml
        barButtons/ReloadPresetButton.qml
        barButtons/SelectionCategoryButton.qml
        barButtons/UndoButton.qml
        barButtons/VectorCategoryButton.qml
        barButtons/VerticalMirrorButton.qml
        barButtons/ViewCategoryButton.qml
        barButtons/WraparoundButton.qml
        buttonsMenu/AddLayerMenu.qml
        buttonsMenu/LayerMenu.qml
        colorTabs/ColorHistory.qml
        colorTabs/ColorPalette.qml
        colorTabs/ColorSelector.qml
        colorTabs/ShaderSlider.qml
        colorTabs/SpecificColorSelector.qml
        colorTabs/paletteComponents/PaletteObject.qml
        colorTabs/paletteComponents/PaletteGroupItem.qml
        colorTabs/paletteComponents/Swatch.qml
        colorTabs/paletteComponents/SwatchGroup.qml
        coreQML/BlendingModeBox.qml
        coreQML/BrushPresetButton.qml
        coreQML/DefaultLabel.qml
        coreQML/FoldableSection.qml
        coreQML/HorizontalScrollBar.qml
        coreQML/IconRadioButton.qml
        coreQML/LayerItemButton.qml
        coreQML/LineSpacer.qml
        coreQML/LongPressMenuButton.qml
        coreQML/MultiLineTextField.qml
        coreQML/MobileTextArea.qml
        coreQML/MobileTextField.qml
        coreQML/PopUpGridPanel.qml
        coreQML/PopUpMenuPanel.qml
        coreQML/PopUpPanel.qml
        coreQML/RoundCheckBox.qml
        coreQML/SharedProps.qml
        coreQML/SidePanelButton.qml
        coreQML/SimpleButton.qml
        coreQML/SimpleCheckBox.qml
        coreQML/SimpleComboBox.qml
        coreQML/SimpleMenuButton.qml
        coreQML/SimpleRadioButton.qml
        coreQML/SimpleTextField.qml
        coreQML/TabIconBar.qml
        coreQML/TabIconButton.qml
        coreQML/TabPanelContainer.qml
        coreQML/TextButton.qml
        coreQML/TextIconButton.qml
        coreQML/TextSlider.qml
        coreQML/ToolButton.qml
        coreQML/ToolCategoryButton.qml
        coreQML/ToolCategoryObject.qml
        dialogs/DialogCreate.qml
        layerItems/BaseLayerItem.qml
        layerItems/ColorOverlayMaskItem.qml
        layerItems/GroupLayerItem.qml
        layerItems/LayerItem.qml
        panels/BarSettingsPanel.qml
        panels/BrushPresetsPanel.qml
        panels/BrushPresetTagsPanel.qml
        panels/BundlesManagerPanel.qml
        panels/ColorsPanel.qml
        panels/LayerPropertiesPanel.qml
        panels/LayersPanel.qml
        panels/OthersPanel.qml
        panels/OthersSettingsPanel.qml
        panels/TagsManagerPanel.qml
        panels/ToolCategoryPanel.qml
        panels/ToolsPanel.qml
        panels/otherPanels/InfoPanel.qml
        panels/otherPanels/OptionalPanel.qml
        panels/otherPanels/SettingsPanel.qml
        panels/toolOptions/ColorSamplerToolOptions.qml
        panels/toolOptions/PaintToolOptions.qml
        panels/toolOptions/PanToolOptions.qml
        panels/toolOptions/PlaceHolderToolOptions.qml
        panels/toolOptions/PolygonalSelectionToolOptions.qml
        panels/toolOptions/SelectionToolsOptions.qml
        panels/toolOptions/ZoomToolOptions.qml
        toolControls/ColorSamplerControls.qml
        toolControls/ControlBlendingMode.qml
        toolControls/ControlFlow.qml
        toolControls/ControlOpacity.qml
        toolControls/ControlSize.qml
        toolControls/PaintToolControls.qml
        toolControls/SelectionToolControls.qml
        toolControls/ToolControls.qml
        toolControls/ViewToolControls.qml
        toolControls/ZoomToolControls.qml
    RESOURCES
        coreQML/qmldir
        colorTabs/blueSlider.frag.qsb
        colorTabs/colorSelectorRectangle.frag.qsb
        colorTabs/greenSlider.frag.qsb
        colorTabs/hueSlider.frag.qsb
        colorTabs/redSlider.frag.qsb
        colorTabs/saturationSlider.frag.qsb
        colorTabs/valueSlider.frag.qsb
        images/home-pattern.svg
        images/home-title.png
        images/home-title.svg
        images/krita-3-bundle-preview.png
        images/krita-4-bundle-preview.png
        images/placeholder.png
        images/copies/dark_arrowdown.svg
        images/copies/dark_arrowup.svg
        images/copies/dark_bar-transparency-locked.svg
        images/copies/dark_bar-transparency-unlocked.svg
        images/copies/dark_bookmarks.svg
        images/copies/dark_bundle_archive.svg
        images/copies/dark_configure.svg
        images/copies/dark_document-edit.svg
        images/copies/dark_document-new.svg
        images/copies/dark_draw-eraser.svg
        images/copies/dark_edit-redo.svg
        images/copies/dark_edit-undo.svg
        images/copies/dark_go-home.svg
        images/copies/dark_layer-locked.svg
        images/copies/dark_layer-style-disabled.svg
        images/copies/dark_layer-style-enabled.svg
        images/copies/dark_layer-unlocked.svg
        images/copies/dark_mirror-view.svg
        images/copies/dark_novisible.svg
        images/copies/dark_paintop_settings_02.svg
        images/copies/dark_passthrough-disabled.svg
        images/copies/dark_passthrough-enabled.svg
        images/copies/dark_ratio.svg
        images/copies/dark_reload-preset.svg
        images/copies/dark_rotate-canvas-left.svg
        images/copies/dark_rotate-canvas-right.svg
        images/copies/dark_rotation-reset.svg
        images/copies/dark_select-all.svg
        images/copies/dark_select-clear.svg
        images/copies/dark_select-pixel.svg
        images/copies/dark_select-shape.svg
        images/copies/dark_selection_add.svg
        images/copies/dark_selection_intersect.svg
        images/copies/dark_selection_replace.svg
        images/copies/dark_selection_subtract.svg
        images/copies/dark_selection_symmetric_difference.svg
        images/copies/dark_symmetry-horizontal.svg
        images/copies/dark_symmetry-vertical.svg
        images/copies/dark_transparency-disabled.svg
        images/copies/dark_transparency-enabled.svg
        images/copies/dark_visible.svg
        images/copies/dark_wraparound.svg
        images/copies/dark_zoom-fit.svg
        images/copies/dark_zoom-in.svg
        images/copies/dark_zoom-original.svg
        images/copies/dark_zoom-out.svg
        images/copies/dirty-preset.svg
        images/copies/light_arrowdown.svg
        images/copies/light_arrowup.svg
        images/copies/light_bar-transparency-locked.svg
        images/copies/light_bar-transparency-unlocked.svg
        images/copies/light_bookmarks.svg
        images/copies/light_bundle_archive.svg
        images/copies/light_configure.svg
        images/copies/light_document-edit.svg
        images/copies/light_document-new.svg
        images/copies/light_draw-eraser.svg
        images/copies/light_edit-redo.svg
        images/copies/light_edit-undo.svg
        images/copies/light_go-home.svg
        images/copies/light_layer-locked.svg
        images/copies/light_layer-style-disabled.svg
        images/copies/light_layer-style-enabled.svg
        images/copies/light_layer-unlocked.svg
        images/copies/light_mirror-view.svg
        images/copies/light_novisible.svg
        images/copies/light_paintop_settings_02.svg
        images/copies/light_passthrough-disabled.svg
        images/copies/light_passthrough-enabled.svg
        images/copies/light_ratio.svg
        images/copies/light_reload-preset.svg
        images/copies/light_rotate-canvas-left.svg
        images/copies/light_rotate-canvas-right.svg
        images/copies/light_rotation-reset.svg
        images/copies/light_select-all.svg
        images/copies/light_select-clear.svg
        images/copies/light_selection_add.svg
        images/copies/light_select-pixel.svg
        images/copies/light_select-shape.svg
        images/copies/light_selection_intersect.svg
        images/copies/light_selection_replace.svg
        images/copies/light_selection_subtract.svg
        images/copies/light_selection_symmetric_difference.svg
        images/copies/light_symmetry-horizontal.svg
        images/copies/light_symmetry-vertical.svg
        images/copies/light_transparency-disabled.svg
        images/copies/light_transparency-enabled.svg
        images/copies/light_visible.svg
        images/copies/light_wraparound.svg
        images/copies/light_zoom-fit.svg
        images/copies/light_zoom-in.svg
        images/copies/light_zoom-original.svg
        images/copies/light_zoom-out.svg
        images/layerbox/dark_addlayer.svg
        images/layerbox/dark_arrowdown.svg
        images/layerbox/dark_arrowup.svg
        images/layerbox/dark_deletelayer.svg
        images/layerbox/dark_duplicatelayer.svg
        images/layerbox/dark_properties.svg
        images/layerbox/dark_selectlayer.png
        images/layerbox/light_addlayer.svg
        images/layerbox/light_arrowdown.svg
        images/layerbox/light_arrowup.svg
        images/layerbox/light_deletelayer.svg
        images/layerbox/light_duplicatelayer.svg
        images/layerbox/light_properties.svg
        images/layerbox/light_selectlayer.png
        images/layers/dark_cloneLayer.svg
        images/layers/dark_colorizeMask.svg
        images/layers/dark_color-overlay.svg
        images/layers/dark_fileLayer.svg
        images/layers/dark_fillLayer.svg
        images/layers/dark_filterLayer.svg
        images/layers/dark_filterMask.svg
        images/layers/dark_groupClosed.svg
        images/layers/dark_groupLayer.svg
        images/layers/dark_groupOpened.svg
        images/layers/dark_paintLayer.svg
        images/layers/dark_selectionMask.svg
        images/layers/dark_transformMask.svg
        images/layers/dark_transparencyMask.svg
        images/layers/dark_vectorLayer.svg
        images/layers/light_cloneLayer.svg
        images/layers/light_colorizeMask.svg
        images/layers/light_color-overlay.svg
        images/layers/light_fileLayer.svg
        images/layers/light_fillLayer.svg
        images/layers/light_filterLayer.svg
        images/layers/light_filterMask.svg
        images/layers/light_groupClosed.svg
        images/layers/light_groupLayer.svg
        images/layers/light_groupOpened.svg
        images/layers/light_paintLayer.svg
        images/layers/light_selectionMask.svg
        images/layers/light_transformMask.svg
        images/layers/light_transparencyMask.svg
        images/layers/light_vectorLayer.svg
        images/newIcons/dark_back.svg
        images/newIcons/dark_canvasOnly.svg
        images/newIcons/dark_closePanel.svg
        images/newIcons/dark_colorPalette.svg
        images/newIcons/dark_colorSelector.svg
        images/newIcons/dark_colorSelectorSpecific.svg
        images/newIcons/dark_document-info.svg
        images/newIcons/dark_dropdownArrow.svg
        images/newIcons/dark_history.svg
        images/newIcons/dark_kebabMenu.svg
        images/newIcons/dark_layersPanel.svg
        images/newIcons/dark_menu.svg
        images/newIcons/dark_ok.svg
        images/newIcons/dark_opacityGrid.svg
        images/newIcons/dark_panelSide.svg
        images/newIcons/dark_placeHolder-icon.svg
        images/newIcons/dark_popUpPalette.svg
        images/newIcons/dark_sample-all.svg
        images/newIcons/dark_sample-layer.svg
        images/newIcons/dark_search.svg
        images/newIcons/dark_select-reselect.svg
        images/newIcons/dark_scrollArrow.svg
        images/newIcons/dark_sizeGrid.svg
        images/newIcons/dark_sliderArrow.svg
        images/newIcons/dark_switchValues.svg
        images/newIcons/darkMode.svg
        images/newIcons/light_back.svg
        images/newIcons/light_canvasOnly.svg
        images/newIcons/light_closePanel.svg
        images/newIcons/light_colorPalette.svg
        images/newIcons/light_colorSelector.svg
        images/newIcons/light_colorSelectorSpecific.svg
        images/newIcons/light_document-info.svg
        images/newIcons/light_dropdownArrow.svg
        images/newIcons/light_history.svg
        images/newIcons/light_kebabMenu.svg
        images/newIcons/light_layersPanel.svg
        images/newIcons/light_menu.svg
        images/newIcons/light_ok.svg
        images/newIcons/light_opacityGrid.svg
        images/newIcons/light_panelSide.svg
        images/newIcons/light_placeHolder-icon.svg
        images/newIcons/light_popUpPalette.svg
        images/newIcons/light_sample-all.svg
        images/newIcons/light_sample-layer.svg
        images/newIcons/light_search.svg
        images/newIcons/light_select-reselect.svg
        images/newIcons/light_scrollArrow.svg
        images/newIcons/light_sizeGrid.svg
        images/newIcons/light_sliderArrow.svg
        images/newIcons/light_switchValues.svg
        images/newIcons/lightMode.svg
        "images/presetIcons/a)_Eraser_Circle.kpp"
        "images/presetIcons/a)_Eraser_Small.kpp"
        "images/presetIcons/a)_Eraser_Soft.kpp"
        "images/presetIcons/b)_Airbrush_Soft.kpp"
        "images/presetIcons/b)_Basic-3_Flow.kpp"
        "images/presetIcons/b)_Basic-4_Flow_Opacity.kpp"
        "images/presetIcons/b)_Basic-5_Size_default.kpp"
        "images/presetIcons/b)_Basic-5_Size_Opacity.kpp"
        "images/presetIcons/b)_Basic-6_Details.kpp"
        "images/presetIcons/c)_Pencil-1_Hard.kpp"
        "images/presetIcons/c)_Pencil-2.kpp"
        "images/presetIcons/c)_Pencil-3_Large_4B.kpp"
        "images/presetIcons/d)_Ink-2_Fineliner.kpp"
        "images/presetIcons/d)_Ink-3_Gpen.kpp"
        "images/presetIcons/d)_Ink-4_Pen_Rough.kpp"
        "images/presetIcons/k)_Blender_Basic.kpp"
        "images/presetIcons/k)_Blender_Blur.kpp"
        "images/presetIcons/k)_Blender_Knife_Edge.kpp"
        "images/presetIcons/k)_Blender_Pixelize.kpp"
        "images/presetIcons/k)_Blender_Rake.kpp"
        images/tools/dark_artistic_text.svg
        images/tools/dark_calligraphy.svg
        images/tools/dark_draw-text.svg
        images/tools/dark_format-fill-color.svg
        images/tools/dark_krita_draw_path.svg
        images/tools/dark_krita_tool_assistant.svg
        images/tools/dark_krita_tool_color_fill.svg
        images/tools/dark_krita_tool_color_sampler.svg
        images/tools/dark_krita_tool_dyna.svg
        images/tools/dark_krita_tool_ellipse.svg
        images/tools/dark_krita_tool_enclose_and_fill.svg
        images/tools/dark_krita_tool_freehand.svg
        images/tools/dark_krita_tool_freehandvector.svg
        images/tools/dark_krita_tool_gradient.svg
        images/tools/dark_krita_tool_grid.svg
        images/tools/dark_krita_tool_lazybrush.svg
        images/tools/dark_krita_tool_line.svg
        images/tools/dark_krita_tool_measure.svg
        images/tools/dark_krita_tool_move.svg
        images/tools/dark_krita_tool_multihand.svg
        images/tools/dark_krita_tool_polygon.svg
        images/tools/dark_krita_tool_rectangle.svg
        images/tools/dark_krita_tool_reference_images.svg
        images/tools/dark_krita_tool_smart_patch.svg
        images/tools/dark_krita_tool_transform.svg
        images/tools/dark_pattern.svg
        images/tools/dark_polyline.svg
        images/tools/dark_select.svg
        images/tools/dark_shape_handling.svg
        images/tools/dark_tool_contiguous_selection.svg
        images/tools/dark_tool_crop.svg
        images/tools/dark_tool_elliptical_selection.svg
        images/tools/dark_tool_magnetic_selection.svg
        images/tools/dark_tool_outline_selection.svg
        images/tools/dark_tool_pan.svg
        images/tools/dark_tool_path_selection.svg
        images/tools/dark_tool_perspectivegrid.svg
        images/tools/dark_tool_polygonal_selection.svg
        images/tools/dark_tool_rect_selection.svg
        images/tools/dark_tool_similar_selection.svg
        images/tools/dark_tool_zoom.svg
        images/tools/light_artistic_text.svg
        images/tools/light_calligraphy.svg
        images/tools/light_draw-text.svg
        images/tools/light_format-fill-color.svg
        images/tools/light_krita_draw_path.svg
        images/tools/light_krita_tool_assistant.svg
        images/tools/light_krita_tool_color_fill.svg
        images/tools/light_krita_tool_color_sampler.svg
        images/tools/light_krita_tool_dyna.svg
        images/tools/light_krita_tool_ellipse.svg
        images/tools/light_krita_tool_enclose_and_fill.svg
        images/tools/light_krita_tool_freehand.svg
        images/tools/light_krita_tool_freehandvector.svg
        images/tools/light_krita_tool_gradient.svg
        images/tools/light_krita_tool_grid.svg
        images/tools/light_krita_tool_lazybrush.svg
        images/tools/light_krita_tool_line.svg
        images/tools/light_krita_tool_measure.svg
        images/tools/light_krita_tool_move.svg
        images/tools/light_krita_tool_multihand.svg
        images/tools/light_krita_tool_polygon.svg
        images/tools/light_krita_tool_rectangle.svg
        images/tools/light_krita_tool_reference_images.svg
        images/tools/light_krita_tool_smart_patch.svg
        images/tools/light_krita_tool_transform.svg
        images/tools/light_pattern.svg
        images/tools/light_polyline.svg
        images/tools/light_select.svg
        images/tools/light_shape_handling.svg
        images/tools/light_tool_contiguous_selection.svg
        images/tools/light_tool_crop.svg
        images/tools/light_tool_elliptical_selection.svg
        images/tools/light_tool_magnetic_selection.svg
        images/tools/light_tool_outline_selection.svg
        images/tools/light_tool_pan.svg
        images/tools/light_tool_path_selection.svg
        images/tools/light_tool_perspectivegrid.svg
        images/tools/light_tool_polygonal_selection.svg
        images/tools/light_tool_rect_selection.svg
        images/tools/light_tool_similar_selection.svg
        images/tools/light_tool_zoom.svg
        images/tools/tools-svg-16-icons.qrc
)

target_link_libraries(kritaTablet PRIVATE Qt6::Gui Qt6::Quick Qt6::QuickControls2Basic)

# For Android

if(CMAKE_SYSTEM_NAME STREQUAL Android)
  set(ANDROID 1)
  # Require ndk minimum version to 25
  if(ANDROID_NDK_REVISION VERSION_LESS "25.0.0")
    message(FATAL_ERROR "android ndk 25 minimal required, actually using ${ANDROID_NDK_REVISION}")
  endif()

  list(APPEND JAVA_SRCS "android/src/KritaTabletActivity.java")

  foreach(JavaSource ${JAVA_SRCS})
    add_custom_command(
      OUTPUT ${CMAKE_BINARY_DIR}/android-build/${JavaSource}
      COMMAND ${CMAKE_COMMAND} -E copy ${CMAKE_CURRENT_SOURCE_DIR}/${JavaSource} ${CMAKE_BINARY_DIR}/android-build/${JavaSource}
      DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/${JavaSource}
      )
    list(APPEND TARGET_JAVA_FILES ${CMAKE_BINARY_DIR}/android-build/${JavaSource})
  endforeach()

  add_custom_target(java_src ALL DEPENDS ${TARGET_JAVA_FILES})

  set_property(TARGET kritaTablet APPEND PROPERTY QT_ANDROID_PACKAGE_SOURCE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/android)

  find_program(ANDROID_DEPLOY_QT NAMES androiddeployqt PATHS ${QT_HOST_PATH}/${QT6_HOST_INFO_BINDIR})

  # Look for androiddeployqt program
  if(NOT ANDROID_DEPLOY_QT)
    message(FATAL_ERROR "Could not find androiddeployqt. Make sure you set all the Qt6_* paths to the Qt for android compiled version.")
  endif()

endif()


