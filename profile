# vim:ft=sh

# this should work both in bash and zsh
umask 0022

# NOTE: To add to PATH-like variables use _path_add (defined below). It only adds
# a directory once and only adds ':' if the variable was previously set.
#
# usage: _path_add prepend|append VAR_NAME DIR
_path_add() {
    eval "_old=\${$2-}"
    case ":$_old:" in
        *:"$3":*) return 0 ;;
    esac
    case $1 in
        prepend) _new="$3${_old:+:$_old}" ;;
        append)  _new="${_old:+$_old:}$3" ;;
    esac
    export "$2=$_new"
}

# # This is needed by pyminuit to work
# if [ -d /usr/lib/root/5.18 ]; then
    # # EIKE: This shouldn't be necessary anymore, put into
    # # /etc/ld.so.conf.d/root-system-common.conf instead.
    # # export LD_LIBRARY_PATH="/usr/lib/root/5.18:${LD_LIBRARY_PATH}"

    # export PYTHONPATH="/usr/lib/root/5.18${PYTHONPATH:+:$PYTHONPATH}"
    # fi

# MacOSX settings
# ensure that homebrew is preferred over system exes
command -v brew >/dev/null 2>&1 && eval "$(brew shellenv)"

# Homebrew tools to prefer over system exes: coreutils, GNU sed, libpq (psql).
# Each one is prepended, so later entries take precedence over earlier ones.
for _dir in \
    /opt/homebrew/opt/coreutils/libexec/gnubin \
    /opt/homebrew/opt/gnu-sed/libexec/gnubin \
    /opt/homebrew/opt/libpq/bin
do
    [ -d "$_dir" ] && _path_add prepend PATH "$_dir"
done
unset _dir

# handle homeusr stuff
HOMEUSR="${HOME}/.local"
if [ -d "$HOMEUSR" ]; then
    if [ -d "${HOMEUSR}/bin" ]; then
        _path_add prepend PATH "${HOMEUSR}/bin"
    fi

    if [ -d "${HOMEUSR}/lib" ]; then
        _path_add prepend LD_LIBRARY_PATH "${HOMEUSR}/lib"
    fi

    # if [ -d ${HOMEUSR}/lib/python ] ; then
        # export PYTHONPATH="${HOMEUSR}/lib/python${PYTHONPATH:+:$PYTHONPATH}"
    # fi

    # This is not needed anymore since .../python2.5/site-packages links to
    # .../python/
    # if [ -d ${HOMEUSR}/lib/python2.5/site-packages/ ] ; then
        # export PYTHONPATH="${HOMEUSR}/lib/python2.5/site-packages/:${PYTHONPATH}"
    # fi

    if [ -d "${HOMEUSR}/man" ] ; then
        _path_add prepend MANPATH "${HOMEUSR}/man"
    fi
fi
unset HOMEUSR

# env script, e.g. as installed by uv
if [ -f "$HOME/.local/bin/env" ]; then
    . "$HOME/.local/bin/env"
fi

GOPATH=$HOMEUSR/go
if [ -d "$GOPATH" ]; then
    export GOPATH
    if [ -d "$GOPATH/bin" ]; then
        _path_add append PATH "$GOPATH/bin"
    fi
else
  unset GOPATH
fi

# For bibsync <https://github.com/minad/bibsync>
if [ -d "$HOME/.gem/" ]; then
    export GEM_HOME="$HOME/.gem/"
fi

# if [ -d ${HOME}/projects/rivet/helpers/generators/liblinks ]; then
    # export AGILE_GEN_PATH=${HOME}/projects/rivet/helpers/generators/liblinks
# fi

unset -f _path_add
unset _old _new

# Start ssh-agent if necessary.
# SSHAGENT=/usr/bin/ssh-agent
if [ -z "$DISPLAY" -a -z "$SSH_AUTH_SOCK" -a -x "$SSHAGENT" ]; then
    eval `$SSHAGENT -s`
    trap "kill $SSH_AGENT_PID" 0
fi

# Moved to /etc/profile.d/java_home-local.sh
# [ -e /usr/lib/jvm/default-java/ ] && export JAVA_HOME=`readlink -f /usr/lib/jvm/default-java/`

# Move tex-data to a hidden directory
export TEXMFHOME="$HOME/.local/texmf"

if [ -f "$HOME/.profile-secret" ]; then
    . "$HOME/.profile-secret"
fi
