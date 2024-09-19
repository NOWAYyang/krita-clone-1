# generate kritaversion.h
configure_file(kritaversion.h.cmake ${KRITA_GENERATED_INCLUDES_PATH}/kritaversion.h)

# generate kritagitversion.h
configure_file(kritagitversion.h.cmake ${KRITA_GENERATED_INCLUDES_PATH}/kritagitversion.h)

set(kritaversion_LIB_SRCS
    KritaVersionWrapper.cpp
)

kis_add_library(kritaversion SHARED ${kritaversion_LIB_SRCS})
target_link_libraries(kritaversion Qt${QT_MAJOR_VERSION}::Core)
generate_export_header(kritaversion EXPORT_FILE_NAME ${KRITA_GENERATED_INCLUDES_PATH}/kritaversion_export.h)

set_target_properties(kritaversion PROPERTIES
    VERSION ${GENERIC_KRITA_LIB_VERSION} SOVERSION ${GENERIC_KRITA_LIB_SOVERSION}
)
install(TARGETS kritaversion ${INSTALL_TARGETS_DEFAULT_ARGS} )

