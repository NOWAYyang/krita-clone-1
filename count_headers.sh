# !/bin/zsh
source=$PWD; grep -rho "^#include .*" $source/**/*.{h,hpp} | sort | uniq -c | sort -r
