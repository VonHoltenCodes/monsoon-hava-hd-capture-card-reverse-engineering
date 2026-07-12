# Physical inputs and capturing a full boot sequence (BIOS/POST included)

## What the HAVA Platinum HD accepts

Confirmed from the official Quick Start manual (Monsoon HAVA Titanium HD,
same generation/input panel as Platinum HD) and product reviews:

- **Composite** video in (`A/V In`)
- **S-Video** in
- **Component** (Y/Pb/Pr) in — the "HD" input, and the best-quality analog
  path the device supports
- Stereo analog audio in (paired with whichever video input is active)

There is **no VGA, DVI, or any digital input**. Everything downstream of this
device is analog NTSC/PAL-style video.

## The catch if your goal is capturing BIOS/POST/boot, not just gameplay

On most PCs from this era (anything with a discrete GPU and no dedicated
"TV-out is primary" BIOS setting), **BIOS POST, boot menus, and pre-OS
boot-loader screens only render on the primary VGA/DVI output** — a
graphics card's secondary "TV-out" port (composite/S-Video/component,
typically via a 7-pin mini-DIN breakout on cards of this generation)
generally only activates *after* the OS loads a graphics driver.

If you cable a card's TV-out directly into the HAVA, you will get clean
post-boot desktop/gameplay footage but will **miss the entire boot sequence**
— which defeats the point if that's specifically what you're trying to
capture (the scenario this repo started from: "capture on startup when
traditional software captures aren't possible").

## The fix: a VGA-to-NTSC scan converter in the chain

```
Retro PC (VGA out, primary display output)
   -> Scan converter (VGA/RGBHV in -> component/S-Video/composite out)
   -> HAVA Platinum HD (Component/S-Video/Composite in)
   -> Sound card line-out -> HAVA audio in
```

This captures *everything* the primary display shows, from the very first
POST frame through BIOS menus, boot loader, and into the desktop/game —
because you're tapping the actual primary video path instead of a
driver-dependent secondary output.

### Why not the cheap route (GBS-8200/8220, generic $20 VGA2AV boards)

These are widely reported (retro-computing/VOGONS community threads) to lose
sync or resync slowly on the non-standard timings a BIOS throws at them —
notably classic VGA text mode (720x400 @ 70Hz), which trips up boards that
assume 640x480 is the lowest resolution they'll ever see. That's exactly the
mode you need reliable for POST/boot-loader capture.

### What we're using: professional AV-integration scan converters

The Extron VSC 200/300 series (RGBHV/VGA computer-to-video scan converters,
originally sold for feeding PC/laptop signals into broadcast/recording
equipment) reliably handle standard PC sync rates including VGA text mode,
output composite/S-Video/component simultaneously, and come in a proper
metal rack enclosure rather than a bare import PCB. These are long
discontinued but turn up regularly on the used AV-integrator surplus market
(eBay, etc.). Get the plain (non-"D") variant — the "D" adds a digital
output module that's irrelevant to this analog chain.

Feed the converter's **component** output into the HAVA's **Component**
input for the best signal quality end to end.

### One setup gotcha

Check the scan converter's zoom/pan/size controls are set to pass the image
through 1:1 with no overscan cropping — some units default to a slight
zoom/crop that can clip text at the edges of a BIOS screen.
