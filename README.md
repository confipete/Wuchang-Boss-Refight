# Wuchang Boss Refight (Save Manager)

An automated save manager and utility built with AutoHotkey (v1.1) designed for *Wuchang: Fallen Feathers*. It provides an intuitive graphical interface to seamlessly swap boss save files, back up your current progress, launch the game, and automatically restore your original saves upon exit.

## Features

* **Dynamic Path Resolution:** Automatically detects the game's save folder and Steam path dynamically across systems.
* **Hierarchical GUI Navigation:** Features a clean, easy-to-use graphical interface with folder navigation (`[+]` subcategories and `.. [Back]`) to browse available save states.
* **Automated Safety Backups:** Before swapping any files, your active progress is safely backed up into a timestamped structure (`MAIN\[Date]\[Time]\maingame0`).
* **Seamless Game Integration:** Automatically launches the game via Steam, waits for the process to run, and monitors its closure.
* **Post-Game Export & Restoration:** Exports any modified gameplay progress to a separate `My Saves` directory and restores your original active save back to its destination upon exit.

## Requirements

* **AutoHotkey v1.1** (if running the raw `.ahk` script)
* *Wuchang: Fallen Feathers* (PC / Steam)

## Usage

1. Place the script/executable in your desired directory alongside your save folders.
2. Run the tool and use the interface to select the boss save or progression checkpoint you want to load.
3. Click **Start Game** to launch the game with the selected save active. Your original save is safely preserved in the `MAIN` directory and will be restored automatically after you close the game.

## Note on DLC Compatibility
*These saves were created with the DLC. Compatibility for base-game-only players is untested and not guaranteed.*
