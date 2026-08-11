#!/bin/tclsh

package require Tcl 8.6
package require tclyaml 0.6
package require helpers 1.0

package provide servicereader 1.0

namespace eval servicereader {
  namespace export services
  namespace import ::tclyaml
  namespace import ::helpers::compareLengthAlphabetical

  variable ENV_FILE ".env"
  variable serviceNames {}

  proc dcFilesFromEnv {} {
    variable ENV_FILE
    set dcFiles {docker-compose.yml}
    if {[file exists $ENV_FILE]} {
      set fl [open $ENV_FILE r]
      try {
        while {[gets $fl l] >= 0} {
          if {[string match "COMPOSE_FILE=*" $l]} {
            set separatorIndex [string first = $l]
            set files [string range $l $separatorIndex+1 end]
            set files [split $files ":"]
            set dcFiles [concat $dcFiles $files]
          }
        }
        set dcFiles [lsort -unique $dcFiles]
      } finally {
        close $fl
      }
    }
    return $dcFiles
  }
  
  proc readDcFiles {} {
    variable serviceNames
    set files [dcFilesFromEnv]
    set channels [lmap file $files {
      open "|cat $file | sed -e {s/\*/ASTERISK/g} | sed -e {s/\".*&.*\"/\"\"/g} | sed -e {s/&\[^\s\]*//g}" r
    }]
    foreach channel $channels {
      set yamlDocuments [tclyaml read channel $channel]
      foreach yamlDocument $yamlDocuments {
        set documentContent [lindex $yamlDocument 0]
        set documentDict [dict create {*}$documentContent]
        set services [dict get $documentDict "services"]
        set serviceNames [concat $serviceNames [dict keys $services]]
      }
    }
    set serviceNames [lsort -command compareLengthAlphabetical -unique $serviceNames]
  }

  proc services {} {
    variable serviceNames
    if {[llength $serviceNames] < 1} {
      readDcFiles
    }
    return $serviceNames
  }
}
