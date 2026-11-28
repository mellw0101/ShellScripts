#!/bin/bash

if [ $USER != "root" ]; then
  echo This script must run as root.
  exit 1
fi

pacman -Syy --needed freetype2

echo Copying newly installed files into global include.

cp -r /usr/include/freetype2/freetype   /usr/include/freetype
cp    /usr/include/freetype2/ft2build.h /usr/include/ft2build.h

