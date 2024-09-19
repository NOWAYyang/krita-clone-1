add_library(kritatestsdk INTERFACE)

target_link_libraries(kritatestsdk INTERFACE Qt${QT_MAJOR_VERSION}::Test)

target_compile_definitions(kritatestsdk INTERFACE 
    FILES_DEFAULT_DATA_DIR="${CMAKE_CURRENT_SOURCE_DIR}/data/"
    SYSTEM_RESOURCES_DATA_DIR="${CMAKE_SOURCE_DIR}/krita/data/"
)

target_include_directories(kritatestsdk INTERFACE ${CMAKE_CURRENT_SOURCE_DIR})

add_library(kritatransformmaskstubs STATIC
    KisDumbTransformMaskParams.cpp
    KisDumbAnimatedTransformMaskParamsHolder.cpp
    KritaTransformMaskStubs.cpp
)

generate_export_header(kritatransformmaskstubs EXPORT_FILE_NAME ${KRITA_GENERATED_INCLUDES_PATH}/kritatransformmaskstubs_export.h)

target_link_libraries(kritatransformmaskstubs INTERFACE kritatestsdk)
target_link_libraries(kritatransformmaskstubs PUBLIC kritaimage)
