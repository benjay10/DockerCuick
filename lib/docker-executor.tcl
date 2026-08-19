#!/bin/tclsh

package require Tcl 8.6
package provide dockerexecutor 1.0

namespace eval dockerexecutor {
  namespace export run onlyPrint pipe

  variable DOCKER_COMPOSE {docker compose}
  variable SUB_COMMAND_DEFAULT_OPTIONS [dict create \
    up "-d" \
    logs "--tail 1000 -f -t" \
  ]
  variable ONLY_PRINT 0

  proc onlyPrint {} {
    variable ONLY_PRINT
    set ONLY_PRINT 1
  }

  proc run {args} {
    variable ONLY_PRINT
    set command [construct {*}$args]
    puts $command
    if {$ONLY_PRINT ne 1} {
      exec {*}$command 2>@stdout >@stdout <@stdin
    }
  }

  proc pipe {args} {
    variable DOCKER_COMPOSE
    set command [concat $DOCKER_COMPOSE {*}$args]
    puts $command
    exec {*}$command 2>@stdout >@stdout <@stdin
  }

  proc construct {subcommand options services {executables {}}} {
    variable DOCKER_COMPOSE
    set subcommandDefaultOptions [extraOptions $subcommand $services]
    set command [concat $DOCKER_COMPOSE $subcommand $subcommandDefaultOptions $options $services [concat $executables]]
    return $command
  }

  proc extraOptions {subcommand services} {
    variable SUB_COMMAND_DEFAULT_OPTIONS
    set defaults {}
    if {[dict exists $SUB_COMMAND_DEFAULT_OPTIONS $subcommand]} {
      set defaults [concat $defaults [dict get $SUB_COMMAND_DEFAULT_OPTIONS $subcommand]]
    }

    if {$subcommand eq "logs" && [llength $services] eq 1} {
      set defaults [concat $defaults "--no-log-prefix"]
    }

    return $defaults
  }
}
