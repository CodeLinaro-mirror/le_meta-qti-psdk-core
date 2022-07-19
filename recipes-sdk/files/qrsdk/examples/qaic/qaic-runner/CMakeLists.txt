#############################################
# QAicRunner Example
# Steps to build qaic-runner:
# 1. mkdir build
# 2. cd build
# 3. cmake -DBUILD_EXAMPLE=ON ..
# 4. make
#############################################

project(qaic-runner)
cmake_minimum_required (VERSION 3.10.2)
set(CMAKE_CXX_STANDARD 11)

option(BUILD_EXAMPLE "Build the example" OFF)

#SET(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -Wunused-variable -Wunused-parameter")
#SET(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Wunused-variable -Wunused-parameter")

add_executable(qaic-runner QAicRunnerMain.cpp QAicRunner.cpp)
target_compile_options(qaic-runner PUBLIC -fPIC -Werror -Wall -Wextra -Wunused-variable -Wunused-parameter -Wnon-virtual-dtor)

#For development environment
include_directories(BEFORE ${CMAKE_CURRENT_SOURCE_DIR}/inc/qaic-api)
#For install environment
include_directories("/opt/qti-aic/dev/inc")
include_directories("/opt/qti-aic/dev/inc/qaic-api-common")

target_link_libraries(qaic-runner PUBLIC pthread dl)