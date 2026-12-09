#>-=>
# Source library facilities
#>-=>
set tcl_pkgPath {} 
set gameType deathmatch

set env(TK_LIBRARY)  [file join [pwd] lib/tk8.0]
set env(TCL_LIBRARY) [file join [pwd] lib/tcl8.0]
set env(SOAR_LIBRARY) [file join [pwd] soar_lib]
set env(TSI_LIBRARY) [file join [pwd] soar_lib/tsi31]

#>-=>
# Set up paths to library then start up game environment
#>-=>

set tcl_library $env(TCL_LIBRARY)
set tk_library $env(TK_LIBRARY)
set soar_library $env(SOAR_LIBRARY)
set tsi_library $env(TSI_LIBRARY)
set soar_doc_dir [file join $soar_library .. doc]
#set socketio_library [file join $env(SOAR_DIR) socketio1.9]

set auto_path [list $tcl_library $tk_library $soar_library $tsi_library [file join [pwd] lib/bwidget]]

cd tcl_code
source main.tcl