# File: functions/pgdev.fish

function pgdev --description "Manages PostgreSQL development environments"
  # Define the path to the core script for clarity and easy modification.
  set -l core_script_path "$HOME/pgdev/.core/bin/pgdev.sh"

  # --- Core Installation Check ---
  # Verify that the main tool has been installed before proceeding.
  if not test -f "$core_script_path"
    echo "Error: pgdev core script not found at:" >&2
    echo "  $core_script_path" >&2
    echo "" >&2
    echo "Please install the main pgdev tool by running the" >&2
    echo "install.sh script from the git repository first." >&2
    return 1 # Exit with an error status.
  end

  # --- Command Dispatcher ---
  # Check if the first argument is 'switch' to handle it natively.
  if test (count $argv) -gt 0; and [ $argv[1] = "switch" ]
    # The 'switch' command needs to modify the current shell's environment,
    # so we call our native fish helper function.
    __pgdev_switch $argv[2..]
  else
    # For all other commands, we call the portable bash script engine.
    bash "$core_script_path" $argv
  end
end
