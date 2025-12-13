#!/bin/sh

# This script tries to build Goblins' Lot and look for Python deprecation warnings
# This will help us find and fix python related warnings before it became an error
# They remove deprecated stuff really fast.

mkdir ___build

cd ___build

cmake ../../ 2>1 >/dev/null

make -j16 2>&1 | grep Py_

cd ..

rm -rf ___build
