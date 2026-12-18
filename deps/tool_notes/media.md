# media players on linux

## spotify
the normal spotify client is hot garbage, so here are some alternatives i'm exploring:
- [spotifast](http://github.com/crmne/spotifast): 
```sh
sudo pacman -S --needed alsa-lib pipewire libxkbcommon wayland cmake clang # arch deps
# sudo apt install libasound2-dev libpipewire-0.3-dev libxkbcommon-dev libwayland-dev cmake clang libclang-dev # ubuntu
# sudo dnf install alsa-lib-devel pipewire-devel libxkbcommon-devel wayland-devel cmake clang clang-devel # fedora
cargo install --git https://github.com/crmne/spotifast --locked # build from crate
```
- [spotatui](https://github.com/LargeModGames/spotatui) - both desktop and terminal client
```sh
# appiamge
curl https://spotatui.com/download/linux-appimage > ~/.local/bin/spotatui-desktop
chmod +x ~/.local/bin/spotatui-desktop

cargo install --locked spotatui # cli
```

## youtube
- [grayjay](
```sh
yay -S grayjay-bin # arch

# flatpak install flathub app.grayjay.Grayjay

# download & build
export BIN_DIR="$HOME/.local/bin"
export DOWN_DIR="$HOME/Downloads"
cd "$BIND_DIR"
curl https://updater.grayjay.app/Apps/Grayjay.Desktop/Grayjay.Desktop-linux-x64.zip > "$DOWN_DIR/grayjay.zip"
unzip "$DOWN_DIR/grayjay.zip" -d grayjay
fd Grayjay grayjay/ -1 -t x --exec ln -s {} Grayjay
```
