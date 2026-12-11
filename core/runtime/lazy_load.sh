#!/bin/bash

pkg(){
    _C -f pkg_manager &&
    pkg_manager "$@"
}

