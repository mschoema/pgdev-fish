status is-interactive; or return

# Activate the default pgdev environment if it exists
if test -L "$HOME/pgdev/pgsql"
    __pgdev_switch default
end

abbr -a pg pgdev switch

abbr -a plist pgdev list
abbr -a pstart pgdev start
abbr -a prestart pgdev restart
abbr -a pstop pgdev stop
abbr -a pstatus pgdev status

abbr -a ppsql pgdev psql
abbr -a plog pgdev logs -f
abbr -a pconf pgdev conf
