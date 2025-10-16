# File: completions/pgdev.fish

# Helper function to find available instance names by listing directories.
function __pgdev_get_instances
  if test -d "$HOME/pgdev/instances"
    ls "$HOME/pgdev/instances"
  end
end

function __pgdev_get_templates
  if test -d "$HOME/pgdev/.core/templates"
    ls "$HOME/pgdev/.core/templates"
  end
end

# --- Command Lists ---

# All primary subcommands. 'help' is added as a good practice.
set -l all_commands create new setup start stop restart list delete build test psql logs conf switch default help

# Commands that take an instance name as their first and only argument.
set -l single_arg_instance_commands setup start stop restart delete psql logs conf default

# Commands that take an instance name and then another argument.
set -l multi_arg_instance_commands build test

# The 'switch' command is special as it takes extra non-instance arguments.
set -l switch_command switch

# --- Completion Rules ---

# 1. Complete the main subcommand if it's the first argument.
complete -c pgdev -n "__fish_is_first_arg" -f -a "$all_commands" -d "Command"

# 2. For commands that take a single instance name, complete it only when it's the second argument.
#    This prevents further completions after the name is provided.
complete -c pgdev -n "__fish_seen_subcommand_from $single_arg_instance_commands; and __fish_is_nth_token 2" -f -a "(__pgdev_get_instances)" -d "Instance Name"
complete -c pgdev -n "__fish_seen_subcommand_from $single_arg_instance_commands; and __fish_is_nth_token 3" -f

# 3. Handle the special 'switch' command arguments.
complete -c pgdev -n "__fish_seen_subcommand_from $switch_command; and __fish_is_nth_token 2" -f -a "(__pgdev_get_instances)" -d "Instance Name"
complete -c pgdev -n "__fish_seen_subcommand_from $switch_command; and __fish_is_nth_token 2" -f -a "default" -d "Default"
complete -c pgdev -n "__fish_seen_subcommand_from $switch_command; and __fish_is_nth_token 2" -f -a "off" -d "Deactivate"
complete -c pgdev -n "__fish_seen_subcommand_from $switch_command; and __fish_is_nth_token 3" -f


# 4. Handle commands that take an instance name first, then another argument.
complete -c pgdev -n "__fish_seen_subcommand_from $multi_arg_instance_commands; and __fish_is_nth_token 2" -f -a "(__pgdev_get_instances)" -d "Instance Name"
complete -c pgdev -n "__fish_seen_subcommand_from $multi_arg_instance_commands; and __fish_is_nth_token 3" -f -d "Component Name"

# 5. Handle options for 'create' and 'new'.
complete -c pgdev -n "__fish_seen_subcommand_from create new; and __fish_is_nth_token 2" -f
complete -c pgdev -n "__fish_seen_subcommand_from create new; and __fish_is_nth_token 3" -f -a "(__pgdev_get_templates)" -d "Template Name"
complete -c pgdev -n "__fish_seen_subcommand_from create new; and __fish_is_nth_token 4" -f
