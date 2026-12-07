# Nushell Environment Config File
# https://github.com/nushell/nushell/blob/main/crates/nu-utils/src/sample_config/default_env.nu
#
# version = "0.99.2"

def create_left_prompt [] {
	# FIXME: Update this to the latest.
	# --ignore-shell-errors throws a warning. -i works.
    let dir = match (do -i { $env.PWD | path relative-to $nu.home-dir }) {
        null => $env.PWD
        '' => '~'
        $relative_pwd => ([~ $relative_pwd] | path join)
    }

	let path_color = (if (is-admin) { ansi red_bold } else { ansi green_bold })
	let separator_color = (if (is-admin) { ansi light_red_bold } else { ansi light_green_bold })
    let path_segment = $"($path_color)($dir)(ansi reset)"

    $path_segment | str replace --all (char path_sep) $"($separator_color)(char path_sep)($path_color)"
}

def create_right_prompt [] {
	# create a right prompt in magenta with green separators and am/pm underlined
	let time_segment = ([
		(ansi reset)
		(ansi magenta)
		(date now | format date '%Y-%m-%d %H:%M:%S')
	] | str join | str replace --regex --all "([/:])" $"(ansi green)${1}(ansi magenta)" |
		str replace --regex --all "([AP]M)" $"(ansi magenta_underline)${1}")

	let last_exit_code = if ($env.LAST_EXIT_CODE != 0) {([
		(ansi rb)
		($env.LAST_EXIT_CODE)
	] | str join)
	} else { "" }

	([$last_exit_code, (char space), $time_segment] | str join)
}

# Note: PROMPT_COMMAND and PROMPT_COMMAND_RIGHT are overwritten by the Starship config.
# Use nushell functions to define your right and left prompt
$env.PROMPT_COMMAND = {|| create_left_prompt }
# FIXME: This default is not implemented in rust code as of 2023-09-08.
$env.PROMPT_COMMAND_RIGHT = {|| create_right_prompt }

# The prompt indicators are environmental variables that represent
# the state of the prompt
$env.PROMPT_INDICATOR = {|| "# " }
$env.PROMPT_INDICATOR_VI_INSERT = {|| ": " }
$env.PROMPT_INDICATOR_VI_NORMAL = {|| "# " }
$env.PROMPT_MULTILINE_INDICATOR = {|| "::: " }

# If you want previously entered commands to have a different prompt from the usual one,
# you can uncomment one or more of the following lines.
# This can be useful if you have a 2-line prompt and it's taking up a lot of space
# because every command entered takes up 2 lines instead of 1. You can then uncomment
# the line below so that previously entered commands show with a single `🚀`.
# $env.TRANSIENT_PROMPT_COMMAND = {|| "🚀 " }
# $env.TRANSIENT_PROMPT_INDICATOR = {|| "" }
# $env.TRANSIENT_PROMPT_INDICATOR_VI_INSERT = {|| "" }
# $env.TRANSIENT_PROMPT_INDICATOR_VI_NORMAL = {|| "" }
# $env.TRANSIENT_PROMPT_MULTILINE_INDICATOR = {|| "" }
# $env.TRANSIENT_PROMPT_COMMAND_RIGHT = {|| "" }

# Specifies how environment variables are:
# - converted from a string to a value on Nushell startup (from_string)
# - converted from a value back to a string when running external commands (to_string)
# Note: The conversions happen *after* config.nu is loaded
$env.ENV_CONVERSIONS = {
    "PATH": {
        from_string: { |s| $s | split row (char esep) | path expand --no-symlink }
        to_string: { |v| $v | path expand --no-symlink | str join (char esep) }
    }
    "Path": {
        from_string: { |s| $s | split row (char esep) | path expand --no-symlink }
        to_string: { |v| $v | path expand --no-symlink | str join (char esep) }
    }
}

# const STARSHIP_CACHE = ("~/.cache/starship" | path expand)
# Directories to search for scripts when calling source or use
$env.NU_LIB_DIRS = [
	($nu.default-config-dir | path join 'scripts')			# add <nushell-config-dir>/scripts
    ($nu.data-dir | path join 'completions')				# default home for nushell completions

	# Work towards moving all Nu modules to the 'nu-modules' repo.
	($nu.default-config-dir | path join 'modules')			# add <nushell-config-dir>/modules
	($env.HOME | path join 'projects/nu-modules')			# Custom modules
]

const NU_LIB_DIRS = [
	($nu.default-config-dir | path join 'scripts')			# add <nushell-config-dir>/scripts
    ($nu.data-dir | path join 'completions')				# default home for nushell completions

	# Work towards moving all Nu modules to the 'nu-modules' repo.
	# Note: Nu allows ('~' | path expand) but not ($env.HOME) in a CONST.
	($nu.default-config-dir | path join 'modules')			# add <nushell-config-dir>/modules
	('~' | path expand | path join 'projects/nu-modules')	# Custom modules
]

# https://www.nushell.sh/book/3rdpartyprompts.html#starship
# https://starship.rs/#nushell
mkdir ($nu.data-dir | path join "vendor/autoload")
starship init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")

# Directories to search for plugin binaries when calling register
# The default for this is $nu.default-config-dir/plugins
$env.NU_PLUGIN_DIRS = [
	# FIXME: This default is not implemented in rust code as of 2023-09-06.
	($nu.default-config-dir | path join 'plugins') # add <nushell-config-dir>/plugins
]

# Add SSH agent
# https://www.nushell.sh/cookbook/ssh_agent.html#workarounds
# Forwarding the agent sets $SSH_AUTH_SOCK with the PID of the SSH process.
# Nothing needs to be done when forwarding the agent.
# TODO: Add ssh-agent as a service.
do --env {
	if not ('SSH_AUTH_SOCK' in $env) {
		let ssh_agent_file = (
			$nu.temp-dir | path join $"ssh-agent-($env.USER? | default $env.USERNAME?).nuon"
		)

		if ($ssh_agent_file | path exists) {
			let ssh_agent_env = open ($ssh_agent_file)
			if ($"/proc/($ssh_agent_env.SSH_AGENT_PID)" | path exists) {
				load-env $ssh_agent_env
				return
			} else {
				rm $ssh_agent_file
			}
		}

		if (which ssh-agent | is-not-empty) {
			let ssh_agent_env = ^ssh-agent -c
				| lines
				| first 2
				| parse "setenv {name} {value};"
				| transpose --header-row
				| into record
			load-env $ssh_agent_env
			$ssh_agent_env | save --force $ssh_agent_file
		}
	}
}

# rsync runs `ssh host rsync --server ...`, which collides with `RemoteCommand nu` in ~/.ssh/config on hosts
# tagged `use-nu` ("Cannot execute command-line and remote command"). scp and sftp already pass this option.
$env.RSYNC_RSH = "ssh -o RemoteCommand=none"

# fnm: Fast Node Manager
# https://github.com/Schniz/fnm/issues/463#issuecomment-2987700729
if not (which fnm | is-empty) {
    ^fnm env --json | from json | load-env

    $env.PATH = $env.PATH | prepend ($env.FNM_MULTISHELL_PATH | path join (if $nu.os-info.name == 'windows' {''} else {'bin'}))
    $env.config.hooks.env_change.PWD = (
        $env.config.hooks.env_change.PWD? | append {
            condition: {|| ['.nvmrc' '.node-version', 'package.json'] | any {|el| $el | path exists}}
            code: {|| ^fnm use --silent-if-unchanged}
        }
    )
}

# To add entries to PATH (on Windows you might use Path), you can use the following pattern:
# $env.PATH = ($env.PATH | split row (char esep) | prepend '/some/path')

# An alternate way to add entries to $env.PATH is to use the custom command `path add`
# which is built into the nushell stdlib:
use std "path add"
$env.PATH = ($env.PATH | split row (char esep))
# path add ($env.CARGO_HOME | path join "bin")
path add ($env.HOME | path join ".local" "bin")
path add ($env.HOME | path join ".npm-packages" "bin")
path add ($env.HOME | path join ".bun" "bin")
path add ($env.XDG_CACHE_HOME? | default ($env.HOME | path join ".cache") | path join ".bun" "bin")
path add ($env.HOME | path join ".yarn" "bin")
path add ($env.HOME | path join ".cargo" "bin")
path add ($env.HOME | path join "projects" "dotfiles" "bin")
path add "/usr/local/bin"
$env.PATH = ($env.PATH | uniq)

# Install Node packages in the user directory.
# https://stackoverflow.com/a/13021677
$env.NODE_PATH = ($env.NODE_PATH? | append ([$env.HOME ".npm-packages" "lib" "node_modules"] | path join))

# Less options
# Discord: https://discord.com/channels/601130461678272522/601130461678272524/1178387079449808967
# The -X flag prevents faux scrolling (a.k.a. scrolling with the mouse)
# https://github.com/alacritty/alacritty/issues/2576#issuecomment-1375529269
$env.LESS = "--quit-if-one-screen --RAW-CONTROL-CHARS --chop-long-lines --search-skip-screen --ignore-case --LONG-PROMPT --jump-target=5"

# Use ripgrep config
$env.RIPGREP_CONFIG_PATH = $"($env.HOME)/.ripgreprc"

# Enable wayland in Gvim.
# https://github.com/vim/vim/issues/15972
$env.GVIM_ENABLE_WAYLAND = 1

# Add color to Claude
$env.COLORTERM = 'truecolor'

# Diable claude taking over the whole terminal. This allows pg-up/down to be used.
# The down side is the mouse is now up/down arrow and scrolls through history.
$env.CLAUDE_CODE_NO_FLICKER = 1
$env.CLAUDE_CODE_DISABLE_MOUSE = 1

# https://code.claude.com/docs/en/env-vars#variables
$env.CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = 1
$env.DISABLE_TELEMETRY = ''
$env.DISABLE_ERROR_REPORTING = 1
