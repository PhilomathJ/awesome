# Awesome Window Manager Configuration Project

## Installation

### Awesome Rice

Clone [this repo][my-awesome-repo] to the `$HOME/.config` directory

> :information_source: **Tip**
> For reference purposes the following repos can also be cloned to a general coding directory such as `$HOME/code`.
>
> - [awesome-rice-kosorin][kosorin-rice-repo] for the original code to the kosorin rice
> - [awesome-source][awesomewm-repo] for the source code to the actual AwesomeWM

### Rofi Launcher

Clone [this rofi repo][my-rofi-repo] to the `$HOME/.config` directory

#### Install Rofi dependencies

```sh
sudo pacman -S rofi-emoji rofi-calc
```

## Hit the Ground Running

> :white_check_mark: **Shortcuts**
>
> | keys                         | description               |
> | :--------------------------- | :------------------------ |
> | Super + h                    | Show shortcuts help menu  |
> | Super + Enter                | Open terminal             |
> | Super + Shift + ` (backtick) | Close client              |
> | Shift + Super + v            | View image from clipboard |
> | Alt + Space                  | Rofi Launcher             |

[my-awesome-repo]: https://github.com/PhilomathJ/awesome
[kosorin-rice-repo]: https://github.com/PhilomathJ/awesome-rice-kosorin
[awesomewm-repo]: https://github.com/PhilomathJ/awesome_source
[my-rofi-repo]: https://github.com/PhilomathJ/rofi

## Outstanding ToDo's

- [x] Fix screenshots with `maim`
- [ ] Configure screen brightness utlility
- [x] Configure screen color temperature utility
- [x] Fix the Network Wibar widget now that I am using a different ethernet interface name
- [ ] Get the autorun apps working better
- [ ] Investigate using a better calculator than KCalc
- [ ] Find more ways to make use of Rofi
- [ ] Find ways to create an on demand "cheatsheet" that I can summon from the Rofi launcher, appear as a modal window focused in the middle of the screen then are dismissed with a keystroke or Esc. This will be for things like:
    - tmux keystrokes
    - Markdown syntax
    - Git commands

