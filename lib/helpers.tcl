#!/bin/tclsh

package require Tcl 8.6
package provide helpers 1.0

namespace eval helpers {
  namespace export strictMatchInList compareLengthAlphabetical bracketsUnpaired

  proc strictMatchInList {term list} {
    set matches {}
    set firstCharacter [string index $term 0]
    switch $firstCharacter {
      "+" { ;# 1 match allowed
        set term [string range $term 1 end]
        set matches [lsearch -glob -inline -all $list "*$term*"]
        set matches [lrange $matches end end]
      }
      "-" { ;# 1 match allowed
        set term [string range $term 1 end]
        set matches [lsearch -glob -inline -all $list "*$term*"]
        set matches [lrange $matches 0 0]
      }
      "@" { ;# 1 or more matches allowed
        set term [string range $term 1 end]
        set matches [lsearch -glob -inline -all $list "*$term*"]
      }
      "." { ;# 1 match allowed
        set term [string range $term 1 end]
        set match [lsearch -exact -inline $list "$term"]
        if {[llength $match] < 1} {
           set matches {}
        } else {
          set matches [list $match]
        }
      }
      default { ;# 1 match allowed
        set matches [lsearch -glob -inline -all $list "*$term*"]
      }
    }
    if {$firstCharacter eq "@"} {
      if {[llength $matches] < 1} {
        return -code 1 -errorcode -1 \
          -errorinfo "No matches" \
          "No item matches the search term \"$term\""
      }
    } elseif {[llength $matches] < 1} {
      return -code 1 -errorcode -1 \
        -errorinfo "No matches" \
        "No item matches the search term \"$term\""
    } elseif {[llength $matches] > 1} {
      return -code 1 -errorcode +2 \
        -errorinfo "Too many matches" \
        -options [dict create matches $matches] \
        "Too many items match the search term \"$term\""
    }
    return $matches
  }

  proc compareLengthAlphabetical { a b } {
    set alength [string length $a]
    set blength [string length $b]
    if {$alength < $blength} {
      return -1
    } elseif {$alength > $blength} {
      return 1
    } else {
      string compare $a $b
    }
  }

  proc bracketsUnpaired {tokens} {
    set openCount [regexp -all {\[} $tokens]
    set closeCount [regexp -all {\]} $tokens]
    expr {$openCount - $closeCount}
  }
}
