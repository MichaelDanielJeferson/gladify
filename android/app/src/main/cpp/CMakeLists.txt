cmake_minimum_required(VERSION 3.22.1)
project(fvp_patch)

add_library(fvp_patch STATIC dummy.cpp)
target_link_libraries(fvp_patch c++_shared)