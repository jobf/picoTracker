#!/usr/bin/env bash
set -euo pipefail

# Build image if not already built
if ! docker image inspect pico-build-env >/dev/null 2>&1; then
    echo "🔨 Building Docker image pico-build-env..."
    docker build -t pico-build-env -f Dockerfile.build .
fi

# Run the builds inside the container
docker run --rm -it \
    -v "$PWD":/workspace \
    -w /workspace \
    pico-build-env bash -c "
        set -e

        echo '📥 Updating submodules...'
        git submodule update --init --recursive

        echo '🛠 Building ILI9341...'
        cmake -E make_directory build-ili9341
        PICO_SDK_PATH=sources/Externals/pico-sdk \
        PICO_TOOLCHAIN_PATH=/opt/arm-gnu-toolchain-13.2.Rel1-x86_64-arm-none-eabi \
        cmake sources -B build-ili9341 -DCMAKE_BUILD_TYPE=Release -DUSE_LCD=LCD_ILI9341
        cmake --build build-ili9341 --parallel $(nproc)

        echo '🛠 Building ST7789...'
        cmake -E make_directory build-st7789
        PICO_SDK_PATH=sources/Externals/pico-sdk \
        PICO_TOOLCHAIN_PATH=/opt/arm-gnu-toolchain-13.2.Rel1-x86_64-arm-none-eabi \
        cmake sources -B build-st7789 -DCMAKE_BUILD_TYPE=Release -DUSE_LCD=LCD_ST7789
        cmake --build build-st7789 --parallel $(nproc)

        echo '🛠 Building Advance...'
        cmake -E make_directory build-advance
        cmake sources -B build-advance -DCMAKE_BUILD_TYPE=Release -DADV=true
        cmake --build build-advance --parallel $(nproc)

        echo '✅ All builds complete!'
    "
