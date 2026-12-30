# Instructions

1. Clone or copy the whole repository, then pick the script for your distro:

    | Distro | Script                    |
    | ------ | ------------------------- |
    | Ubuntu | `install_tools_ubuntu.sh` |
    | Debian | `install_tools_debian.sh` |
    | Arch   | `install_tools_arch.sh`   |
    | Fedora | `install_tools_fedora.sh` |

2. Make the script executable (Ubuntu shown, use your script's name):
   `chmod +x install_tools_ubuntu.sh`

3. Run the script:
   `./install_tools_ubuntu.sh`

    On a minimal Debian without `sudo`, the script stops and prints how to set it up.

4. After completion, restart your terminal or run:
   `exec zsh`

The script copies `shell/.zshrc` and `shell/.p10k.zsh` to your home folder. Existing
files that differ are first saved as `<name>.backup-<date>-<time>`.

To change the prompt, run `p10k configure`, then copy `~/.p10k.zsh` to `shell/.p10k.zsh`
and commit it.

Theme: [Dracula Theme](https://www.draculatheme.com)

**Note: The script requires an internet connection and sudo privileges for package installation.**
