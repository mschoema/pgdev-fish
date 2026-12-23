# File: completions/pgdev.fish

function __pgdev_get_instances
  command ls "$HOME/pgdev/instances" 2>/dev/null
end

function __pgdev_get_templates
  for dir in "$HOME/pgdev/templates" "$HOME/pgdev/.core/templates"
    test -d "$dir"; and command ls "$dir"
  end | sort -u
end

# The components of the instance on the command line: those in its list, and those
# it has scripts for, as 'mobilitydb' for 03_mobilitydb.build.sh.
function __pgdev_get_components
  set -l tokens (commandline -opc)
  test (count $tokens) -ge 3; or return
  set -l dir "$HOME/pgdev/instances/$tokens[3]"
  begin
    test -f "$dir/pgdev.components"
    and string replace -r '#.*' '' <"$dir/pgdev.components" | string trim | string match -rv '^$'
    command ls "$dir" 2>/dev/null \
      | string match -r '^(?:\d+[a-z]?_)?(.+)\.(?:configure|build)\.sh$' -g
  end | sort -u
end

# Succeeds if the command line has one of the commands, and is at that argument:
# 2 for the first after the command.
function __pgdev_at
  set -l tokens (commandline -opc)
  test (count $tokens) -eq $argv[1]; and contains -- "$tokens[2]" $argv[2..]
end

function __pgdev_after
  set -l tokens (commandline -opc)
  test (count $tokens) -ge $argv[1]; and contains -- "$tokens[2]" $argv[2..]
end

complete -c pgdev -f

# --- Commands ---
for line in \
  "create	Scaffold, build, initialize and start an instance" \
  "new	Make the directory of an instance from a template" \
  "setup	Configure and build all components" \
  "init	Create the cluster" \
  "reinit	Wipe the cluster and create it again" \
  "clone	Copy an instance" \
  "delete	Stop and remove instances" \
  "list	List the instances" \
  "info	Show paths, settings and which code was built" \
  "start	Start the server" \
  "stop	Stop the server" \
  "restart	Restart the server" \
  "status	Say if the server runs" \
  "psql	Connect with psql" \
  "exec	Run a command with the environment of an instance" \
  "logs	Show the server log" \
  "conf	Show or change server settings" \
  "switch	Activate an instance in this shell" \
  "env	Print what activates an instance" \
  "default	Set the instance that new shells activate" \
  "configure	Configure components" \
  "build	Compile and install components" \
  "test	Run the tests of a component" \
  "settings	List the build settings" \
  "scripts	Show or change which scripts an instance uses" \
  "help	Show the help"
  set -l parts (string split \t -- $line)
  complete -c pgdev -n "test (count (commandline -opc)) -eq 1" -a $parts[1] -d $parts[2]
end

# --- Arguments ---
complete -c pgdev -n "__pgdev_at 2 setup init reinit clone info start stop restart status psql exec logs conf env default configure build test settings scripts switch" -a "(__pgdev_get_instances)" -d "Instance"
complete -c pgdev -n "__pgdev_after 2 delete" -a "(__pgdev_get_instances)" -d "Instance"
complete -c pgdev -n "__pgdev_at 2 switch" -a "default" -d "The default instance"
complete -c pgdev -n "__pgdev_at 2 switch" -a "off" -d "Deactivate"
complete -c pgdev -n "__pgdev_at 3 create new" -a "(__pgdev_get_templates)" -d "Template"
complete -c pgdev -n "__pgdev_after 3 configure build" -a "(__pgdev_get_components)" -d "Component"
complete -c pgdev -n "__pgdev_at 3 test settings scripts" -a "(__pgdev_get_components)" -d "Component"
complete -c pgdev -n "__pgdev_at 4 scripts" -a "configure build test clean" -d "Script"
complete -c pgdev -n "__pgdev_after 2 settings; and __fish_seen_argument -l template" -a "(__pgdev_get_templates)" -d "Template"
complete -c pgdev -n "__pgdev_at 3 exec" -a "(__fish_complete_command)"

# --- Options ---
complete -c pgdev -n "__pgdev_after 2 setup configure build test" -s v -d "Show all output"
complete -c pgdev -n "__pgdev_after 2 setup configure build test" -s q -d "Show only the result"
complete -c pgdev -n "__pgdev_after 2 setup configure build test" -s j -x -d "Jobs at the same time"
complete -c pgdev -n "__pgdev_after 2 setup configure build test" -l cpus -x -d "Processors to use, as 0-3"
complete -c pgdev -n "__pgdev_after 2 build" -l clean -d "Compile all of it again"
complete -c pgdev -n "__pgdev_after 2 settings" -l template -d "The settings of a template"
complete -c pgdev -n "__pgdev_after 2 scripts" -l own -d "Copy a script to the instance"
complete -c pgdev -n "__pgdev_after 2 scripts" -l shared -d "Use the shared scripts again"
complete -c pgdev -n "__pgdev_after 2 test" -l name -x -d "Name of the test run"
complete -c pgdev -n "__pgdev_after 2 clone" -l with-data -d "Copy the data too"
complete -c pgdev -n "__pgdev_after 2 delete" -l force -d "Also with unsaved work in a source tree"
complete -c pgdev -n "__pgdev_after 2 list info" -l json -d "For programs"
complete -c pgdev -n "__pgdev_after 2 logs" -s f -d "Follow the log"
complete -c pgdev -n "__pgdev_after 2 logs" -s n -x -d "Number of lines"
