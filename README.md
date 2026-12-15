# METROID 1 REDUX

## Index

* [**Metroid 1 Redux**](#metroid-1-redux)

* [**Changelog**](#changelog)

* [**Optional Patches**](#optional-patches)

* [**To-Do**](#todo)

* [**Patch & Use Instructions**](#instructions)

* [**Expected ROM**](#expected-rom)

* [**Compilation**](#compilation)

* [**Credits**](#credits)

* [**Project Licence**](#license)

-------------------

## Metroid 1 Redux

“Metroid 1 Redux” is a work-in-progress project based on *Metroid* for the Nintendo Entertainment System. This repository contains the project’s source code and development files.

Follow this repository for updates to the project and its source code.

-------------------

## Changelog

### Redux

- Fix the Missile explosion graphics (FIXED IN BANK 1, $4AB1)
- Modified Saving 0.5.2 so it properly shows all 8 Energy Tanks on the save file
- Re-add the Mission Briefing when timing out on the title screen to work with Saving 0.5.2
- Original unused left sprites for running and aiming have now been restore. Samus' arm cannon now is always on her right arm for all sprites. Unique sprites were done for all walking left as well as when standing up.
- Implementation of a Crouching feature with unique crouching sprites made for this project, works similar to subsequent Metroid games where pressing Down once crouches Samus, and pressing Down twice enter Morph ball.

### [https://www.romhacking.net/hacks/4471/](Saving 0.5.2)

- Adds a map that can be viewed while paused.
- Adds save files in place of the password system.
- Allows manual saving with **Up + A**.
- Saves the player’s health and equipment.
- Restores the Japanese random-number generator.
- Speeds up door transitions.
- Fixes the Morph Ball glitch.
- Restores health, including energy-tank capacity, when continuing.
- Makes missile pickups more frequent and increases their missile refill.
- Reduces the missile cost of opening red and yellow/purple doors.

## [https://www.romhacking.net/hacks/1988/](mOTHER)

* **[http://www.romhacking.net/hacks/1186/](Metroid + Saving (v 0.3)**) by snarfblam
	- Minimap
	- Savefiles
	- Beamstacking
	- Better icebeam and bombs

* **[http://www.romhacking.net/hacks/1219/](MDbtroid)** by Infinity’s End
	- Nicer title screen
	- Nicer endings
	- Updated run animation
	- Updated player sprite (suited and suitless)
	- Updated enemy sprites
	- Enlarged and updated Kraid and Ridley
	- Updated Mother Brain
	- Various updated tiles

* **[http://www.romhacking.net/hacks/1240/](‘Roidz)** by DemickXII
	- Nicer background tiles
	- Animated lava, doors and elevators
	- Animated corridors
	- Animated Norfair (Ridley level)
	- Animated Tourian (Mother Brain level)
	- Various updated tiles

-------------------

## Optional Patches

* **Original GFX** - Revert the graphics to that of the original Metroid.
Optional patches will be listed here if and when they are available.
* (PENDING) **Remove low health beep** - Removes the alarm that you get when Samus is on low health.
* (PENDING) **Heavy physics** - Make Samus land faster and with more gravity to her, similar to that of the GBA Metroids. Bomb jumping need to be modified for the new physics.

-------------------

## TODO

* Modify Samus' Power Suit palette to closely match her proper Power Suit color scheme
* Modify Samus' Varia Suit palette to closely match her proper Varia Suit color scheme
* Probably change her visor color a bit when Missiles are active as well
* Add Spring Ball when obtaining Hi Jump

-------------------

## Patch & Use Instructions

To use a released version of Metroid 1 Redux, you will need the following:

- Compatible NES emulator. Recommended ones are Mesen and FCEUX.
- Legally obtained copy of the required *Metroid* ROM.
- Metroid 1 Redux patch.
- Patching tool compatible with the patch format, FLIPS is recommended.

-------------------

### Expected ROM

- **Name:** `Metroid (USA).nes`
- **CRC32:** `4de6a02b`
- **MD5:** `d7da4a907be0012abca6625471ef2c9c`
- **SHA-1:** `166a5b1344b17f98b6b18794094f745f8a7435b8`

Grab the patches from inside the /patches/ folder from the GitHub page, or alternatively, download the .zip file from the Releases page (once a proper release is out) and apply the patch over your Metroid ROM with Floating IPS (FLIPS). If you want to apply any of the optional patches, you can use each Optional patch individually from inside the /patches/optional folder depending on your liking over your already patched Metroid Redux ROM, or you can either compile them manually from the source code, although this is not recommended if you are not familiar with compilations or ARMIPS assembly.

-------------------

## Compilation

### Windows

For compilation on Windows, you need to download and install [CygWin](https://www.cygwin.com/).

When installing Cygwin, be sure to also install `git` from the list of packages available, or you won't be able to clone the repository from the source.

Once you have it installed, browse to the directory where you downloaded the source code, and start the same steps as the Linux compilation.

(I recompiled the scompress Windows EXE in Cygwin so it works properly with the Windows compilation)


### Linux

The source code was developed entirely on Linux, with Asar being compiled from source to create the binary, same for FLIPS.

* Compiling the ROM:

1. Either download the source code as ZIP, or clone the repository by opening terminal and running `git clone https://github.com/ShadowOne333/Metroid-Redux`. Put the downloaded files anywhere in your PC.

2. Grab your Metroid (USA) ROM with the name "Metroid (U).nes" inside the "/rom/" folder.

3. Open terminal in your Linux distribution, browse to the same folder as the `Makefile`, and compile it with `make`. 
Alternatively, modify the permissions of the `make.sh` to be an executable script file by doing `sudo chmod +x make.sh` and then running the script with `./make.sh`

4. If you want specific optional patches to be applied in your complation, open the `optional.asm` file inside /code/ and uncomment the `incsrc "xxxx"` file of the optional patch you desire to include during compilation.

5. Enjoy the hack!

-------------------

## Credits

- **Deejaynerate** — Metroid + Saving 0.5.2 update and added features.
- **snarfblam** — Creator of the original Metroid + Saving hack, including its save system and pause map.
- **ShadowOne333** — Metroid 1 Redux main developer.

-------------------

## Licence

Metroid Redux is a project licensed under the terms of the GPLv3, which means that you are given legal permission to copy, distribute and/or modify this project, as long as:

1. The source for the available modified project is shared and also available to the public without exception.
2. The modified project subjects itself different naming convention, to differentiate it from the main and licensed Metroid Fusion Redux project.

You can find a copy of the license in the LICENSE file.

-------------------
