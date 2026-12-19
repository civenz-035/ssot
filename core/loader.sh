#!/bin/bash
#-- load_maneger.sh
#  -- source orch

# -- block-engine loader
_m(){
	_C -q -f 'm' &&
	m "$@"
}

gt_lazyload(){

	if ! declare -f "gt" &> /dev/null ; then
		  _C -q -f gt && echo "LOADED"
			gt "$@"
	else
			gt "$@"
	fi
}	

fgt(){
	while (( $# > 0 )); do
			case "$1" in
					-a|--all|--update|--synce)
							gt_lazyload sync all --add -m "daily update"
							shift
							;;
				 	*) 
							gt_lazyload "$@"
							break
							;;
			esac
	done		
	(( $# <= 0 )) && gt_lazyload
}

cpl(){
	local project_dir="${1:-$nit}"
	local target="$(dirname "$project_dir")/copilot-worktrees/$(basename "$project_dir")"
	cd "$target" && pwd

}
