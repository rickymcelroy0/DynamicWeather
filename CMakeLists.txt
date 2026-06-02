cmake_minimum_required(VERSION 3.20)
project(ModernWeatherApp VERSION 2.6 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 Network)

qt_add_executable(modernweather
    main.cpp
    updatemanager.h
    updatemanager.cpp
    liveweather.h
    liveweather.cpp
    resources.qrc
)

target_link_libraries(modernweather
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::Network
)
