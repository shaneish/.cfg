### prep
```bash
# prep
export ENV_PATH=$HOME/.env
export PATH_PATH=$HOME/.path
export ALIAS_PATH=$HOME/.alias

_path() {
  export PATH="$PATH:$1"
  echo "$1" >> $PATH_PATH
  if [ ! -e "$1" ]; then
    mkdir -p $1
  fi
}

_env() {
  export $1="$2"
  echo "$1=\"$2\"" >> $ENV_PATH
  if [ ! -e "$1" ]; then
    mkdir -p $1
  fi
}

_rm() {
  if [ -e "$1" ]; then
    if type -P rip >/dev/null 2>&1; then
      rip $1
    else
      rm $1
    fi
  fi
}

_alias() {
  alias $1="$2"
  echo "alias $1=\"$2\"" >> $ALIAS_PATH
}

_lnkr() { # Link - Rip (also, like LINKER)
  _rm $2
  ln -rs $1 $2
}

export -f _lnkr
export -f _alias
export -f _rm
export -f _env
export -f _path

_env CONFIG_PATH $HOME/.config
_env CONFIGS $HOME/.config
_env CFG_PATH $HOME/.config/.cfg # ya lazy naming i know
_env CFG $HOME/.config/.cfg
_path $HOME/.local/bin
_path $HOME/dev
_path $HOME/sys
_path $HOME/Projects
_path $HOME/System
_path $HOME/tools
_path /usr/local/bin
```

### base
```bash
sudo pacman -S stow # gotta call stow before all the apps are installed nahmsayin??
git clone https://github.com/shaneish/.cfg.git $HOME/.config/.cfg
cd $HOME/.config/.cfg
stow .

yay --save --answerdiff None --answerclean None # change yay to not be gay

sudo pacman -S --noconfirm ttf-jetbrains-mono ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols-mono github-cli cmake keyd fish wezterm pypy3 go kitty waybar discord spotify-launcher nodejs npm base-devel zig jq hyprland waybar wofi hyprpaper neovim cliphist
sudo pacman -S visidata # used for viewing and editing csv / xlsx spreadsheets via terminal
# yay -S swayfx
yay -S --noconfirm hyprshot # used for taking screenshots
yay -S --noconfirm walker-bin elephant elephant-desktopapplications elephant-files elephant-menus elephant-clipboard elephant-calc elephant-runner # used for spotlight-esque search
yay -S --noconfirm vex-tui-bin # used for viewing and editing csv / xlsx spreadsheets via terminal
yay -S --noconfirm tablecruncher # same as above but with a UI instead of terminal
```

### pipx-apps
```bash
export PYTHON_VENV_DIR="$HOME/.local/venvs"
mkdir -p "$PYTHON_VENV_DIR" 2> /dev/null

# install uv (easiest package-manager-independent way to install multiple python versions)
curl -LsSf https://astral.sh/uv/install.sh | sh

# setup latest pypy
latest_python="$(uv python list | rg "^pypy" | head -n 1 | awk '{print $1}')"
uv python install "$latest_python"
temp_v="${latest_python#*-}"
end_v="${temp_v#*.*.}"
v="${temp_v%."$end_v"}"
py_v="pypy-$v"
venv_dir="$PYTHON_VENV_DIR/$py_v"
uv venv "$venv_dir" --python "$latest_python"
source "$venv_dir/bin/activate"
python -m ensurepip --upgrade

# setup latest freethreaded cpython
latest_python="$(uv python list | rg "^cpython" | rg "\+freethreaded" |  head -n 1 | awk '{print $1}')"
uv python install "$latest_python"
temp_v="${latest_python#*-}"
end_v="${temp_v#*.*.}"
v="${temp_v%."$end_v"}"
py_v="ft-$v"
venv_dir="$PYTHON_VENV_DIR/$py_v"
uv venv "$venv_dir" --python "$latest_python"
source "$venv_dir/bin/activate"
python -m ensurepip --upgrade

# setup latest cpython
latest_python="$(uv python list | rg "^cpython" | head -n 1 | awk '{print $1}')"
uv python install "$latest_python"
temp_v="${latest_python#*-}"
end_v="${temp_v#*.*.}"
py_v="${temp_v%."$end_v"}"
venv_dir="$PYTHON_VENV_DIR/$py_v"
uv venv "$venv_dir" --python "$latest_python"
source "$venv_dir/bin/activate"
python -m ensurepip --upgrade

# setup used python tools / deps
python -m pip install pipx
pipx install ruff
pipx install dunk
pipx install jupytext
pipx install poetry
pipx install nbpreview
pipx install git+https://github.com/shaneish/fnkpy.git
pipx install csv2md
```

### git
```bash
git config --global user.email "stephenson.shane.a@gmail.com"
git config --global user.name "Shane Stephenson"
git config --global credential.helper store
gh auth login

git clone https://github.com/shaneish/.cfg.git $HOME/.config/.cfg

cd $HOME/.config/.cfg
stow .
```

### rust
```bash
curl https://sh.rustup.rs -sSf | sh -s -- -y
source "$HOME/.cargo/env"
_path $HOME/.cargo/bin

rustup component add rust-src
rustup component add rust-analyzer
rustup component add clippy
rustup component add rustfmt
rustup component add rust-docs
rustup component add llvm-tools
```

### cargo-apps
```bash
cargo install ripgrep
cargo install sd
cargo install rm-improved
cargo install fd-find
cargo install bhop
cargo install --locked jaq

cargo install eza
cargo install lsd
cargo install --locked bat
cargo install skim
cargo install nu
cargo install ouch
cargo install procs
cargo install rargs
cargo isntall xh
cargo install grex
cargo install choose
cargo install tealdeer
# cargo install --locked yazi-fm yazi-cli
cargo install --force yazi-build
cargo install onefetch --force
cargo install coreutils
cargo install fselect
cargo install starship
cargo install xsv
cargo install git-delta
cargo install --locked gitui
cargo install rust-parallel

_alias eza ll
_alias fselect fs
_alias rust-parallel rp
```

### scripts
```bash
_path $HOME/.scripts/bin
_lnkr $HOME/.config/scripts $HOME/.scripts/bin
sh $HOME/.config/python-venvs/setup.sh
```

### keyboard-ish
```bash
mkdir /etc/keyd
touch /etc/keyd/default.conf
cat > /etc/keyd/default.conf <<EOL
[ids]
*

[main]
capslock = overload(control, esc)
esc = capslock

[alt]
h = left
l = right
j = down
k = up
EOL

systemctl enable keyd && systemctl start keyd
```

### neovim
```bash
_env NVIM_CONFIGS $HOME/.config/nvim
_env EDITOR $(which nvim)

cd $NVIM_CONFIGS
python3 -m venv .venv
source .venv/bin/activate
python3 install -r requirements.txt
deactivate
sudo npm i -g pyright
```

### magic/modular/mojo/whatever they're calling themselves now lmao
```bash
curl -ssL https://magic.modular.com/de88df84-ddf8-4305-bd78-3195ebbc1314 | bash
```
