# config

## Overview

This repo contains all the configuration files I need to setup a new machine.

## Windows

To setup windows, open `Poweshell` **as administrator** and run the following command inside the root of the repo:

```sh
powershell -ExecutionPolicy Bypass -File .\windows\main.ps1
```

Then reboot the computer and all the changes should apply.

## TODO
- Create a `config.json` to store personnal data that should be manually added
- Install some basic plugins on VS Code (Python, Material Icons, One Dark Pro Theme, Inline Errors...)
- Setup default apps to open files (ex.: mov for VLC, .py for VS Code...)
- Install UBlock on firefox by default
- Fix: add the tor browser shortcut to be available in search
- Fix: the date is not in the wanted format in the windows taskbar
- Add a command in bash_profile to copy a file to clipboard
- Add the configuration of Flow Launcher
- Add a flow launcher shortcut to edit the config
- Find an easy way to save the codes of my main PC for rust desk (maybe in 1Password?)
- Set the middle click to open a new page