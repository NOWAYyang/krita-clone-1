 #!/bin/sh
# Automate the android builds
#
# SPDX-FileCopyrightText: 2016 Bruno Coudoin <bruno.coudoin@gcompris.net>
# SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
#
#   SPDX-License-Identifier: GPL-3.0-or-later

# Script derived from android_build_all_apk_64.sh from GCompris project.

Qt6_BaseDIR=~/Qt6/6.6.3

# The current version
version=0.1

# The prefix of the build dir, will be suffixed by the arch target
buildprefix=bb-$version

# Param: ANDROID_ABI
f_cmake()
{
    if [ $# != 1 ]
    then
    echo "f_cmake missing parameter"
    return
    fi

    if [ -f CMakeCache.txt ]
    then
    make clean
    rm -f CMakeCache.txt
    rm -f cmake_install.cmake
        rm -f Makefile
        rm -rf CMakeFiles
    fi

    cmake -DCMAKE_TOOLCHAIN_FILE=${ANDROID_NDK}/build/cmake/android.toolchain.cmake \
        -DCMAKE_ANDROID_API=26 \
        -DANDROID_PLATFORM=26 \
        -DCMAKE_SYSTEM_VERSION=33 \
        -DANDROID_SDK_ROOT=/path/to/Android/android-sdk/ \
        -DCMAKE_BUILD_TYPE=Release \
        -DANDROID_ABI=$1 \
        -DCMAKE_FIND_ROOT_PATH=${Qt6_BaseDIR}/${QtTarget}/lib/ \
        -DCMAKE_PREFIX_PATH=${Qt6_BaseDIR}/${QtTarget}/lib/cmake/Qt6 \
        -Wno-dev \
        ${cmake_extra_args} \
        ..
}

# ARM
QtTarget=android_arm64_v8a
builddir=${buildprefix}-${QtTarget}
mkdir -p ${builddir}
cd ${builddir}

# Retrieve the Qt version
if [[ $Qt6_BaseDIR =~ [0-9]+\.[0-9]+\.[0-9]+ ]]; then
    version=${BASH_REMATCH[0]}
fi
n=${version//[!0-9]/ }
a=(${n//\./ })
major=${a[0]}
minor=${a[1]}
patch=${a[2]}

f_cmake arm64-v8a
make -j 16

#  generated apk is not signed, you need to sign it manually...
#  - First, if not done already, create a debug key:
#  keytool -genkey -v -keystore my.keystore -keyalg RSA -keysize 2048 -validity 10000 -alias app
#
#  - Second, align apk:
#  zipalign -p 4 my.apk my-aligned.apk
#
#  - Third, sign apk:
#  apksigner sign --ks-key-alias alias_name --ks my.keystore my-app.apk
#
#  and can be verified with:
#  apksigner verify my-app.apk
