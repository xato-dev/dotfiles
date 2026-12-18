# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# Uncomment the following line if you don't like systemctl's auto-paging feature:
# export SYSTEMD_PAGER=

# User specific aliases and functions
if [ -d ~/.bashrc.d ]; then
    for rc in ~/.bashrc.d/*; do
        if [ -f "$rc" ]; then
            . "$rc"
        fi
    done
fi
unset rc

# ~/.bashrc.d/prompt.sh — host ● ~/path branch $
# Colours: Oxocarbon Dark (Variant I)

[ -f /usr/share/git-core/contrib/completion/git-prompt.sh ] &&
    source /usr/share/git-core/contrib/completion/git-prompt.sh

__prompt() {
    local status=$?                                   # exit code of the last command
    local purple='\[\e[38;2;190;149;255m\]'
    local blue='\[\e[38;2;120;169;255m\]'
    local grey='\[\e[38;2;168;168;168m\]'
    local green='\[\e[38;2;66;190;101m\]'
    local pink='\[\e[38;2;238;83;150m\]'
    local reset='\[\e[0m\]'

    local dot="${green}●"
    (( status != 0 )) && dot="${pink}●"               # pink dot if the last command failed

    local branch=""
    declare -F __git_ps1 >/dev/null && branch="$(__git_ps1 ' %s')"

    PS1="${grey}\h ${dot} ${blue}\w${grey}${branch} ${reset}\$ "
}

PROMPT_COMMAND="__prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# ~/.bashrc.d/keys.sh — browser-style word deletion
bind '"\C-h": backward-kill-word'      # Ctrl+Backspace: delete the word before the cursor
bind '"\e[3;5~": kill-word'            # Ctrl+Delete: delete the word after the cursor


source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k
