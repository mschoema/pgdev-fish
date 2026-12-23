# File: functions/__pgdev_switch.fish

function __pgdev_switch --description "Helper to switch active pgdev instance"

	# Exit immediately if no instance name is provided.
	if test -z "$argv[1]"
		echo "Usage: pgdev switch <instance_name | default | off>"
		echo "Available instances:"
		ls -1 "$HOME/pgdev/instances"
		return 1
	end

	# Deactivate previous instance
	if set -q PGDEV_INSTANCE
		# A new shell switches to the default instance without a word
		if test "$argv[1]" != "default"
			echo "Deactivating pgdev environment for instance: $PGDEV_INSTANCE"
		end
		set -l old_bin_path "$HOME/pgdev/instances/$PGDEV_INSTANCE/install/bin"
		if set -l index (contains -i -- $old_bin_path $fish_user_paths)
			set -e fish_user_paths[$index]
		end
		set -e PGDEV_INSTANCE PGDATA PGPORT
	end

	if test "$argv[1]" = "off"
		# We're done
		return 0
	end

	set -l instance_name $argv[1]
	# Resolve the instance name if switching to the default one
	if test "$instance_name" = "default"
	    set -l pgsql_symlink "$HOME/pgdev/pgsql"
	    # Check that the symlink exists AND points to a valid directory
	    if test -L "$pgsql_symlink" -a -d (readlink -f "$pgsql_symlink")
	        set instance_name (basename (readlink "$pgsql_symlink"))
	    else
	        echo "Error: The 'default' symlink is missing or invalid." >&2
	        return 1
	    end
	end

	set -l instance_dir "$HOME/pgdev/instances/$instance_name"
	set -l conf_file "$instance_dir/pgdev.conf"

	if not test -d "$instance_dir"
		echo "Error: Instance '$instance_name' not found." >&2
		return 1
	end

	if not test -f "$conf_file"
		echo "Error: Instance '$instance_name' is not fully configured (missing pgdev.conf)." >&2
		return 1
	end

	# Read configuration from the instance's pgdev.conf file.
	set -l port (grep '^port=' "$conf_file" | cut -d'=' -f2)
	set -l install_path "$instance_dir/install"
	set -l data_path "$instance_dir/data"

	# Set the global environment variables. The -g flag makes them available
	# to all functions, and -x exports them to child processes.
	set -gx PGDEV_INSTANCE "$instance_name"
	set -gx PGPORT "$port"
	set -gx PGDATA "$data_path"

	# Use the idiomatic fish_add_path to safely add the bin dir to the PATH.
	fish_add_path -g "$install_path/bin"

	if test "$argv[1]" != "default"
		echo "Activated pgdev environment for instance: $instance_name (port = $port)"
	end
end
