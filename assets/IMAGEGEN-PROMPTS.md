# Image generation record

Both images were generated with Codex's built-in image-generation tool on 2026-07-16, visually inspected, and exported to 3840x2160 PNG files. The source images were used as visual references only:

- The 1984 terminal photograph supplied the dusty mauve, warm gray, aged beige, brown plastic, and restrained industrial material language.
- The referenced unixporn animation supplied the sparse negative space, three isolated top readouts, thin amber borders, and tiled-window proportions.
- No logo, mascot, computer, room, or artwork was copied into the generated assets.

## Wallpaper prompt

```text
Use case: stylized-concept
Asset type: 16:9 4K Linux desktop wallpaper
Primary request: Create an original, extremely restrained near-black CRT-era abstract wallpaper for a TVA-inspired i3 desktop. Use the supplied old-terminal photo only for its muted dusty mauve, warm gray, aged beige, brown plastic, and low-saturation industrial mood. Use the supplied Linux rice screenshots only for their sparse negative space and central block geometry; do not copy their logo, mascot, windows, text, or exact artwork.
Scene/backdrop: almost-black brown background (#0e0a08) with a very subtle matte paper/CRT grain and a faint central umber glow, otherwise large uninterrupted negative space.
Subject: one small low-contrast construction near the center made from 10 to 14 hard-edged rectangular cuboids and stepped blocks. The blocks should feel architectural and archival, with a tiny Minecraft-like voxel logic only in their cubic proportions. Use clay rust, dusty mauve, muted olive, old beige, and dim amber. Keep most blocks dark and subdued; only two or three narrow amber faces may catch light.
Style/medium: minimal 1980s industrial terminal design translated into precise modern abstract 3D geometry; austere, mature, utilitarian, not cinematic concept art.
Composition/framing: 16:9 landscape, block construction occupies no more than 18 percent of the canvas, centered slightly below the midpoint, with generous clean space around it for tiled windows and three small top bars.
Lighting/mood: weak warm phosphor glow, low contrast, matte surfaces, no bloom.
Materials/textures: powder-coated metal, aged ABS plastic, matte clay; extremely fine CRT scanline texture only when viewed closely.
Constraints: no text, no letters, no numbers, no logo, no recognizable TVA insignia, no person, no mascot, no computer, no monitor, no desk, no room, no landscape, no portal, no clock, no UI, no watermark.
Avoid: bright neon orange, glossy cyberpunk, dramatic fog, star fields, retro-futurist machinery, clutter, detailed scenery, Minecraft grass/dirt textures, pixel-art characters, corny sci-fi decoration.
```

Output: `tva-crt-blockfield-wallpaper.png`

## Desktop preview prompt

```text
Use case: ui-mockup
Asset type: realistic 16:9 4K desktop screenshot preview for a Linux i3 configuration
Primary request: Show exactly how the new minimal TVA-inspired CRT i3 desktop will look. Use the most recent generated near-black blockfield image as the desktop wallpaper and preserve its restrained central cuboid construction. Use the supplied Linux rice animation frames as layout references only.
Scene/backdrop: a clean Linux desktop screenshot, not a photograph of a monitor or computer. The blockfield wallpaper fills the screen.
Subject: sparse tiling-window desktop with three tiny separate amber-outline Polybar islands floating across the top. Left island has compact workspace labels "01 02 03 04"; center island has "2026-07-16  21:14"; right island has terse readouts "CPU 08  MEM 31  NET UP  VOL 42". Below, arrange four square-edged windows similarly to the reference: a code editor in the upper left, a terminal file manager below it, a compact system monitor at right, and a narrow notification panel near the upper right. Leave substantial empty wallpaper visible around and between the windows.
Style/medium: shippable desktop UI mockup, realistic screenshot fidelity, austere 1980s CRT terminal interface translated into modern i3. Thin one-pixel amber borders, black-brown translucent surfaces, IBM Plex Mono-like typography, subtle scanlines, precise alignment.
Composition/framing: full desktop, straight-on screenshot, 16:9. Three top panels must be visually separate and small. Windows occupy roughly 55 percent of the screen, with the central blockfield still visible.
Color palette: near-black brown #0e0a08, panel #18110d, aged phosphor #d7a15d, dim amber #c8792c, warm cream #d2bea0, dusty mauve #70585d, muted olive #66654a, rust #82401f.
Constraints: no desktop icons; no mascot; no anime; no TVA logo; no recognizable trademark; no physical computer or monitor; no room; no people; no rounded cards; no blur; no drop shadows; no glossy effects; no bright neon; no taskbar spanning the screen; no watermark. Text must be sparse and functional, with no slogans, roleplay language, or decorative archive labels.
Avoid: cyberpunk, sci-fi control room, orange overload, excessive widgets, Minecraft textures, chunky pixel-art font, corny themed phrases, macOS-style dock, Hyprland branding.
```

Output: `tva-crt-desktop-preview.png`
