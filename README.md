# Device tree for Motorola Moto G Power 5G (2024) - Cancunn; Used to build crDroid 11.17

Everything seems to work. Moving on to daily-driver testing.

Going into this, I had no clue what I was doing. The code is sloppy, over commented, and a mess at this juncture. It works tho. Will slowly work on cleaning it up. 

## Necessary Bits and Bobs
[lineage source edits](https://github.com/kat-girl1/cancunn_lineage) 
I had to tweak some of the source itself to make this run. Perhaps now I can figure out how to fix those into the tree itself. 

## Building it
Adding this to `~/.bashrc` was super helpful. 
```bash
alias readycancunn=". build/envsetup.sh && lunch aosp_cancunn-bp1a-userdebug && export LINEAGE_BUILD=cancunn"
```

If you build it, and it runs, lemme know. If it builds but doesn't run, lemme know, and I'll see what I can do to fix it. 

## Device Info

| Field | Value |
|---|---|
| **Codename** | `cancunn` |
| **Model** | Moto G Power 5G 2024 |
| **SoC** | MediaTek MT6855 (Dimensity 7020) |
| **Platform** | `mt6855` |
| **Tested Carrier / SIM** | Tracfone / Verizon (`311480`, `gid=BA01270000000000`) |

## Known Quirks
On a cold boot, it is possible that IMS won't register. It should come back on a warm boot. I tweaked init.project.rc to space out mtkfusionrild and the modem. So far it's worked all of the time, most of the time. 

## Special Thanks
- [crDroid](https://crDroid.net) - Without which, none of this would be possible
- [@hanthor](https://github.com/hanthor) - Whose repo started this madness
- [@cyberknight777](https://github.com/cyberknight777) and [@sarthakroy_2002](https://github.com/sarkathroy_2002) - Their cancunf work provided an awesome reference
- [@RafayGhafoor](https://github.com/RafayGhafoor) and [@URFAVF3MBOY](https://github.com/URFAVF3MBOY) - Finally! Cancunn references to work from
- Gemini and ChatGPT - for rubberducking and logcat debugging
- Teachers of America
- All Msties Coast-to-Coast-to-Coast
- The Authors of the 1st Amendment 
