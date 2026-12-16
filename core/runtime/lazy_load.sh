#!/bin/bash

pkg(){
    _C -f pkg_manager &&
    pkg_manager "$@"
}

p(){
    unset -f p &&
    echo 'loading p' &&
    _C -f p &&
    p "$@"
}

ssh_(){
    unset -f ssh_
    _C -q -f ssh_ && ssh_ "$@"
}

gg(){

    _C -q -f "gt"
    gt "$@"
}

gt(){
    unset -f gt
    _C -q -f "gt"
    gt "$@"
}