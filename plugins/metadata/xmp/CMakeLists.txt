set(kritaxmp_SOURCES
    kis_xmp_io.cpp
    kis_xmp_plugin.cpp
)

kis_add_library(kritaxmp MODULE ${kritaxmp_SOURCES})

generate_export_header(kritaxmp EXPORT_FILE_NAME ${KRITA_GENERATED_INCLUDES_PATH}/kritaxmp_export.h)

target_link_libraries(kritaxmp
    PRIVATE
        kritametadata
        KF${KF_MAJOR}::CoreAddons
        LibExiv2::LibExiv2
)

install(TARGETS kritaxmp DESTINATION ${KRITA_PLUGIN_INSTALL_DIR})
