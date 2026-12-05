#!/bin/bash
#
# freetype-static-build.sh
# Downloads, builds, and installs FreeType 2 with minimal modules
# Only enables modules needed for your GUI integration
#

set -e

# Configuration
# FREETYPE_VERSION="2.13.3"
FREETYPE_VERSION="2.15.0"
FREETYPE_DIR="$(pwd)/freetype-${FREETYPE_VERSION}"
BUILD_DIR="${FREETYPE_DIR}/build"
INSTALL_PREFIX="${HOME}/.local/lib/freetype"

echo "=== FreeType Static Library Build Script ==="
echo "Version: ${FREETYPE_VERSION}"
echo "Build directory: ${BUILD_DIR}"
echo "Install prefix: ${INSTALL_PREFIX}"
echo ""

if [ -d "${BUILD_DIR}" ] && [ -f "${BUILD_DIR}/libfreetype.a" ]; then
  echo "FreeType already built. Cleaning and rebuilding..."
  rm -rf "${BUILD_DIR}"
fi

# Step 1: Download FreeType
echo "[1/4] Downloading FreeType ${FREETYPE_VERSION}..."
if [ -d "${FREETYPE_DIR}" ]; then
  rm -rf "${FREETYPE_DIR}"
fi

mkdir -p "$(dirname "${FREETYPE_DIR}")"
if [ ! -f "${FREETYPE_DIR}.tar.xz" ]; then
  wget "https://download.savannah.gnu.org/releases/freetype/freetype-${FREETYPE_VERSION}.tar.xz" -O "${FREETYPE_DIR}.tar.xz"
fi

tar -xf "${FREETYPE_DIR}.tar.xz"
# rm -f "${FREETYPE_DIR}.tar.xz"

echo "  Extracted to: ${FREETYPE_DIR}"
echo ""

# Step 2: Configure with CMake (minimal - only zlib is needed)
echo "[2/4] Configuring build with CMake (minimal)..."
cd "${FREETYPE_DIR}"

cmake -B "${BUILD_DIR}" \
  -DCMAKE_BUILD_TYPE=Release \
  -DBUILD_SHARED_LIBS=OFF \
  -DFT_DISABLE_TESTS=TRUE \
  -DFT_DISABLE_DOCS=TRUE \
  -DFT_DISABLE_EXAMPLES=TRUE \
  -DFT_DISABLE_PNG=TRUE \
  -DFT_DISABLE_BROTLI=TRUE \
  -DFT_DISABLE_BZIP2=TRUE \
  -DFT_DISABLE_HARFBUZZ=TRUE \
  -DFT_DISABLE_ZLIB=TRUE \
  -DCMAKE_INSTALL_PREFIX="${INSTALL_PREFIX}" \
  .

echo ""

# Step 3: Build
echo "[3/4] Building FreeType static library..."
cd "${BUILD_DIR}"

make -j$(nproc)

echo "Built artifacts:"
echo "  - Static library: ${BUILD_DIR}/libfreetype.a"
echo "  - Headers       : ${BUILD_DIR}/include/"
echo "  - pkg-config    : ${BUILD_DIR}/freetype2.pc"
echo ""

# Step 4: (COMMENTED OUT) Install
# echo "[4/4] Install step - COMMENTED OUT (uncomment to install)"
# echo ""
# echo "To install, uncomment the following lines in this script:"
# echo "  cmake --build ${BUILD_DIR} --target install"
# echo ""
# echo "Built artifacts are available at:"
# echo "  Library: ${FREETYPE_DIR}/objs/${TARGET}/libfreetype.a"
# echo "  Headers: ${FREETYPE_DIR}/include/"
# echo "  pkg-config: ${BUILD_DIR}/freetype2.pc"
# echo ""
# echo "=== Build Complete ==="
# echo ""
# echo "Usage in your CMake project:"
# echo ""
# echo "  find_package(Freetype REQUIRED)"
# echo "  target_link_libraries(your_gui PRIVATE Freetype::freetype)"
# echo ""
# echo "Or manually link:"
# echo "  -L${FREETYPE_DIR}/objs/${TARGET}"
# echo "  -lfreetype"
# echo ""
# echo "Dependency: zlib (auto-linked by CMake)"
# echo ""

# Uncomment to install:
cmake --build "${BUILD_DIR}" --target install
