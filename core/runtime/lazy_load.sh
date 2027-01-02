#!/bin/bash

if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
    _LAZY_LOAD_FILE="${BASH_SOURCE[0]}"
elif [[ -n "${ZSH_VERSION:-}" ]]; then
    _LAZY_LOAD_FILE="${(%):-%x}"
fi

_l() { _C -f --exclude "$_LAZY_LOAD_FILE" "$@"; }

pkg(){
    _C -f pkg_manager &&
    pkg_manager "$@"
}

p(){
    unset -f p &&
    echo 'loading p' &&
    _C -f --exclude "$_LAZY_LOAD_FILE" p &&
    p "$@"
}

ssh_(){
    unset -f ssh_
    _C -q -f --exclude "$_LAZY_LOAD_FILE" ssh_ && ssh_ "$@"
}

gg(){

    _C -q -f "gt"
    gt "$@"
}

gt(){
    unset -f gt
    _C -q -f --exclude "$_LAZY_LOAD_FILE" "gt"
    gt "$@"
}

adb-helper(){
    unset -f adb-helper
    _l adb-helper && adb-helper "$@"
}

wtf(){
    unset -f wtf
    _l wtf && wtf "$@"
}

fm(){
	unset -f fm
	_l "fm" 
	fm "$@"
}

ll() { fm lsa "$@"; }