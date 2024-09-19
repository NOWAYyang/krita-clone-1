set(kritaiptc_SOURCES
    kis_iptc_io.cpp
    kis_iptc_plugin.cpp
)

kis_add_library(kritaiptc MODULE ${kritaiptc_SOURCES})

generate_export_header(kritaiptc EXPORT_FILE_NAME ${KRITA_GENERATED_INCLUDES_PATH}/kritaiptc_export.h)

target_link_libraries(kritaiptc
    PRIVATE
        kritametadata
        KF${KF_MAJOR}::CoreAddons
        LibExiv2::LibExiv2
)

install(TARGETS kritaiptc DESTINATION ${KRITA_PLUGIN_INSTALL_DIR})
