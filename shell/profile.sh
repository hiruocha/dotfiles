#!/hint/sh

# willker's dotfiles is free software: you can redistribute it and/or modify it under the terms of the 
# GNU General Public License as published by the Free Software Foundation, either 
# version 3 of the License, or (at your option) any later version.

# willker's dotfiles is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; 
# without even the implied warranty of MERCHANTABILITY or FITNESS FOR A 
# PARTICULAR PURPOSE. See the GNU General Public License for more details.

# You should have received a copy of the GNU General Public License along with willker's dotfiles.
# If not, see <https://www.gnu.org/licenses/>.

path() {
  case ":$PATH:" in
    *:"$1":*)
      ;;
    *)
      export PATH="$1:$PATH"
      ;;
  esac
}

umask 022

for editor in nvim vim nano vi; do
  if command -v "$editor" >/dev/null 2>&1; then
    export EDITOR="$editor"
    export VISUAL="$editor"
    break
  fi
done

export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

export CARGO_HOME="$XDG_DATA_HOME/cargo"
export GOPATH="$XDG_DATA_HOME/go"
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"
[ -d "$XDG_DATA_HOME/npm/lib" ] || mkdir -p "$XDG_DATA_HOME/npm/lib"
export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME/npm/npmrc"
export PNPM_HOME="$XDG_DATA_HOME/pnpm"
export PYTHON_HISTORY="$XDG_STATE_HOME/python/history"
export FVM_CACHE_PATH="$XDG_CACHE_HOME/fvm"
export DOTNET_CLI_HOME="$XDG_DATA_HOME/dotnet"
export GRADLE_USER_HOME="$XDG_DATA_HOME/gradle"
export PI_CODING_AGENT_DIR="$XDG_DATA_HOME/pi"

if [ -d "$XDG_DATA_HOME/npm/bin" ]; then
  path "$XDG_DATA_HOME/npm/bin"
fi

if [ -d "$PNPM_HOME/bin" ]; then
  path "$PNPM_HOME/bin"
fi

if command -v ccache > /dev/null 2>&1; then
  export USE_CCACHE=1
  CCACHE_EXEC="$(command -v ccache)"
  export CCACHE_EXEC
  if [ -d /usr/lib/ccache/bin ]; then
    path "/usr/lib/ccache/bin"
  fi
fi

if command -v sccache > /dev/null 2>&1; then
  RUSTC_WRAPPER="$(command -v sccache)"
  export RUSTC_WRAPPER
fi

if command -v mold > /dev/null 2>&1; then
  export RUSTFLAGS="-C link-arg=-fuse-ld=mold"
fi

if [ -d "$CARGO_HOME/bin" ]; then
  path "$CARGO_HOME/bin"
fi

[ -x /home/linuxbrew/.linuxbrew/bin/brew ] && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

if [ -f "$XDG_STATE_HOME/need_mirror" ]; then
  export REPO_URL="https://gerrit-googlesource.proxy.ustclug.org/git-repo"
  export PUB_HOSTED_URL="https://pub.flutter-io.cn"
  export FLUTTER_STORAGE_BASE_URL="https://storage.flutter-io.cn"
  export RUSTUP_UPDATE_ROOT="https://mirrors.cernet.edu.cn/rustup/rustup"
  export RUSTUP_DIST_SERVER="https://mirrors.cernet.edu.cn/rustup"
  export GOPROXY="https://goproxy.io,direct"
  export GOSUMDB="sum.golang.google.cn"
  export HOMEBREW_BREW_GIT_REMOTE="https://mirrors.cernet.edu.cn/homebrew/brew.git"
  export HOMEBREW_CORE_GIT_REMOTE="https://mirrors.cernet.edu.cn/homebrew/homebrew-core.git"
  export HOMEBREW_API_DOMAIN="https://mirrors.cernet.edu.cn/homebrew-bottles/api"
  export HOMEBREW_BOTTLE_DOMAIN="https://mirrors.cernet.edu.cn/homebrew-bottles"
  export HOMEBREW_PIP_INDEX_URL="https://mirrors.cernet.edu.cn/pypi/web/simple"
fi

path "/usr/local/bin"
path "$HOME/.local/bin"

if command -v ssh-tpm-agent > /dev/null 2>&1; then
  _ssh_tpm_sock="$(ssh-tpm-agent --print-socket)"
  if [ -e "$_ssh_tpm_sock" ]; then
    export SSH_AUTH_SOCK="$_ssh_tpm_sock"
  fi
  unset _ssh_tpm_sock
fi

if [ -d "$XDG_CONFIG_HOME/profile.d" ]; then
  for _profile in "$XDG_CONFIG_HOME"/profile.d/*.sh; do
    if [ -r "$_profile" ]; then
      # shellcheck source=/dev/null
      . "$_profile"
    fi
  done
  unset _profile
fi

unset -f path
