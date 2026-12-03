# Danfo Empire: UI overhaul research

Research started: Wed 2 Dec 2026, 6:53:18 PM. Research ended: Wed 2 Dec 2026, 7:18:54 PM (about 26 minutes).
Scope: research and recommendations only. No project file other than this one was changed.

How to read this: each section has **Findings** (with links) and **For Danfo Empire** (what to do). The design system, per-screen checklist and font list are at the end.

Two findings change things right away:

1. **There is a free font called Danfo.** Afrotype, a type studio in Lagos, made it from the vinyl cut-out lettering on danfo buses. It is on Google Fonts under the SIL OFL, and I checked its file: it has the ₦ sign (U+20A6) and ▲▼. Use it for headlines.
2. **Red and green fail on the dark top bar.** `Bad #B3261E` on Ink measures only 2.83:1, and `Good #1F7A45` on Ink only 3.46:1. To someone with deuteranopia the two look almost the same (simulated: #6F6849 against #756916). The fix is a lighter pair for dark surfaces. Section 9 has the values.

---

## 1. How portrait management and card games structure their UI

### Findings
- **Card choices (Reigns).** Each decision is one card in a stack that seems endless. When you start to swipe, a dot appears over each meter the choice will change, and the size of the dot shows how big the change is. The dot does not say whether the change is good or bad ([Android Central guide](https://www.androidcentral.com/reigns-beginners-guide), [Pocket Gamer](https://www.pocketgamer.com/reigns/how-to-live-the-longest-in-reigns), [Birth.Movies.Death review](https://birthmoviesdeath.com/2016/09/02/reigns-review-swipe-right-to-fight-the-devil.html)). A prototyping study says the card's motion pulls the player's eye up to the meters, which makes them slow down and think ([Kat Reilly](https://kat-reilly.squarespace.com/journal/2016/10/14/reigns-card-interaction)). The lead developer says the hidden depth sits behind "the apparent randomness of the cards", and the game warns the player with a blinking indicator when a meter is in danger ([Game Developer](https://www.gamedeveloper.com/design/how-i-reigns-i-lead-developer-made-politics-feel-as-goofy-as-tinder)). GDC talk: [The Casual (but Regal) Swipe](https://gdcvault.com/play/1024278/The-Casual-(but-Regal)-Swipe).
- **An anchor resource in the HUD.** A UX Collective review of an idle game found that keeping one resource fixed in place gives everything else on the HUD a reference point, and that letting players tap a HUD icon for a short explanation works well ([UX Collective](https://uxdesign.cc/how-to-not-overwhelm-players-c0e1d14c6b4c), summary from search; the page refused a direct fetch). Tycoon templates put the main counter top-left or top-centre as the biggest element on the HUD ([Seeles guide](https://www.seeles.ai/resources/blogs/scratch-clicker-game-ui)).
- **End-of-day screens (Papers, Please).** Pay comes from the work done (plus bribes), penalties are taken off, and the player then shares the money between rent, food, heat and medicine. Lucas Pope kept the family screen deliberately plain, so that "the choices start to build up" without the screen telling the player what to feel ([Game Developer](https://www.gamedeveloper.com/design/designing-the-bleak-genius-of-i-papers-please-i-), [Wikipedia](https://en.wikipedia.org/wiki/Papers,_Please)). This War of Mine's day log is a similar pattern ([Game Developer UX analysis](https://gamedeveloper.com/design/learning-and-improving-upon-this-war-of-mine-a-ux-ui-analysis)).
- **Reach.** Most people hold the phone with the thumb anchored low on the screen. Moving navigation to the bottom raised Spotify's menu clicks by 30% ([Smashing Magazine](https://smashingmagazine.com/2020/02/design-mobile-apps-one-hand-usage/), [Game Developer: designing for thumbs](https://gamedeveloper.com/design/how-to-design-for-thumbs-in-the-era-of-huge-screens)).
- **Catalogue for reference:** the [Game UI Database](https://www.gameuidatabase.com/) has screenshots sorted by screen type, such as "end of round" and "shop". Search it for Reigns, Mini Motorways, Papers, Please and Good Pizza, Great Pizza.

### Patterns to use, and why they work
| Pattern | Why it works | Where in Danfo Empire |
|---|---|---|
| Fixed HUD with one anchor value | One place to look; the eye learns where it is | Top bar: cash is the anchor (largest, top-left), the meters never move |
| Effect preview on the choice | The player can predict the result without reading numbers | Event card choices: small meter icons with ▲/▼ and 1 to 3 pips for size (Reigns dots, plus direction for clarity) |
| Bottom sheet holds the action | The thumb stays in the lower third; the world stays visible above | Route: passenger on the street above, cream or dark sheet with the change panel and notes |
| Ledger that adds up to the headline | Builds trust: "earned − spent = profit" | Evening: big "+₦7,400", then 3 to 4 lines that animate in one at a time |
| Plain consequence screen | Lets the result speak (Papers, Please) | Run end: one reason, one illustration, one score, Play again |
| Level pips on upgrade tiles | You can read progress at a glance without numbers | Shop: 3 pips per upgrade, a filled pip per level, the price on the Buy button |

---

## 2. A flat but polished look

### Findings
- Press feedback: shrink the button to about 95% (some systems use 97%) **on finger-down, not on release**, and use the same press effect on every button ([gamejuice UI feedback](https://gamejuice.pages.dev/articles/ui-feedback-design), [Dribbble: Disney principles in UI](https://dribbble.com/stories/2020/07/27/disney-principles-of-animation-ui-interactions)).
- Touch targets: at least 48×48 dp with at least 8 dp between targets ([Android accessibility help](https://support.google.com/accessibility/android/answer/7101858), [Material density](https://material.io/design/layout/applying-density.html)). The usual spacing scale is an 8 dp grid.
- Disabled state: Material 2 draws disabled content at 38% opacity ([Material 2 states](https://m2.material.io/go/design-states)). Xbox requires at least 3:1 contrast for text on inactive elements ([XAG 102](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/102)), so check the 38% look against that.
- StyleBoxFlat already gives you rounded corners, borders, a shadow and anti-aliasing. Keep `corner_detail` low (4 to 5 is enough for radii under 10; more costs processing time). Set `anti_aliasing` off for 45° chamfers. `expand_margin` grows the drawing but **not** the tap area ([StyleBoxFlat docs](https://docs.godotengine.org/en/4.7/classes/class_styleboxflat.html)).

### For Danfo Empire
- **"Painted sign" buttons:** fill colour, a 4 to 6 px darker bottom border (`border_width_bottom`, a darker shade of the fill) as the 3D edge, and a corner radius of 24. On press, swap to a style with no bottom border and `content_margin_top` +4 so the label drops 4 px. That is the cheap physical "click", and it costs no shadow.
- Use one radius family only: 12 (chips, pips), 24 (buttons, tiles), 40 (cards, sheets, top corners only on bottom sheets).
- Outline: 3 px Ink on paper cards and event cards. It reads as "sticker or sign-writing" and keeps edges clear on cheap screens.
- Shadow: only on floating things (the event card, tooltips, the pop-up sheet). Use `shadow_size` 0 with `shadow_offset` (0, 8) and `shadow_color` Ink at 35%. That gives a hard, flat offset shadow that fits the sign-painted look. Avoid large blurred shadows.
- Icons: one style, drawn in code (as now in `icon_art.gd`) or as SVG. Use a thick 6 to 8 px Ink outline with a flat fill from the palette, sized 48, 64 and 96 px at the 1080 base.

---

## 3. Lagos visual culture, used with respect

### Findings
- Danfo lettering is **vinyl cut-out lettering** and hand-painted sign-writing. Lagos type designers describe it as heavy, with a "bottom half... weighty and foundational" and "shadows and depth" ([Typeroom on Danfo Std](https://www.typeroom.eu/content/board-danfo-lagos-iconic-bus-has-its-own-font), [BellaNaija on Seyi Olusanya](https://www.bellanaija.com/2024/05/seyi-olusanya-danfo-typeface/)). Afrotype's Google Fonts release has three cut-out styles on one ELSH axis (0, 50, 100), "inspired by the vinyl cut-out lettering of the public transportation buses in Lagos" ([Afrotype/Danfo on GitHub](https://github.com/Afrotype/danfo), [The Creative's Note](https://thecreativesnote.substack.com/p/google-fonts-adds-danfo-a-font-by-lagos-afrotype)).
- Vehicle art across West Africa uses bright colours, patterns and slogans: "No Food for Lazy Man", "Soro Soke", "Mr Money", "First Lagos", alongside religious ones. Sign artists say hand-painted work "commands more attention". Meanings are personal, and religious slogans matter to their owners ([OkayAfrica](https://www.okayafrica.com/vehicle-art-of-west-africa/)). Academic work reads the slogans as how danfo workers "define their identity" ([Cambridge, J. Modern African Studies](https://cambridge.org/core/journals/journal-of-modern-african-studies/article/mobile-bodies-of-meaning-city-life-and-the-horizons-of-possibility/EE4EE15CBAD39D1249A74C80FBAE7C12)). Dennis Osadebe's *This Is Lagos* turns this typography into public art ([PRINT](https://www.printmag.com/type-tuesday/this-is-lagos-turns-the-citys-hand-painted-typography-into-monumental-public-art/)).
- West African hand-painted film posters (Ghana's are the best documented) use "eye-popping" colour that grew out of painted storefront adverts ([AIGA Eye on Design](https://eyeondesign.aiga.org/the-over-the-top-artistry-of-ghanas-painted-movie-posters/), [Wikipedia](https://en.wikipedia.org/wiki/Ghanaian_film_poster)). Nollywood poster design today: [It's Nice That](https://www.itsnicethat.com/articles/the-view-from-lagos-nollywood-movie-poster-graphic-design-070225).
- **Ankara/wax print** started as Dutch machine copies of Indonesian batik. Many named prints have community meanings (for example "Jumping Horse" used for Igbo Aso-Ebi), and commercial designs belong to their makers ([V&A](https://www.vam.ac.uk/blog/museum-life/fabric-of-the-african-diaspora), [UN Africa Renewal](https://africarenewal.un.org/en/magazine/african-history-told-through-fashionable-printed-clothing)).
- A local studio's example: Maliyo Games (Lagos) builds games from shared local experiences, such as *Okada Ride* ([Android Developers Blog #WeArePlay](https://android-developers.googleblog.com/2025/08/weareplay-milayo-games-turning-local-culture-into-global-hits.html), [Wikipedia: Video games in Nigeria](https://en.wikipedia.org/wiki/Video_games_in_Nigeria)).

### For Danfo Empire
- Base the look on **the bus itself**: yellow body, black stripes, cut-out letters, a slogan sticker on the back window. The two black stripes make a ready-made header band (Ink strips on top of and under yellow). Use them on the main menu, the run end and the top of event cards.
- **Slogans as small rewards.** You already have slogans in `upgrades.json` paints. Show the chosen slogan on the bus in the main menu and the run end, set in Danfo at ELSH 50. Write your own slogans in Pidgin or Yoruba (they go in COPY.md). Do not use religious lines as jokes.
- **Patterns:** draw your own simple geometric motif (chevrons, dots, triangles) in Sand on Cream for sheet backgrounds at 6 to 10% opacity. Never copy a commercial wax print (Vlisco and others are copyrighted), and do not use a named print with meaning.
- **Poster energy only on "moment" screens** (run end, new best, week complete): one bold title, a tilted sticker badge, high-saturation fill. Day-to-day screens stay calm.
- Keep satire aimed at the system: touts, Officer Bello and the Chairman can be drawn as stylised silhouettes, never as caricatures of poor people.

---

## 4. Fonts (each checked for ₦)

### How I checked
I downloaded each font file from the official [google/fonts](https://github.com/google/fonts) repository (each is in the `ofl/` folder, so its licence is SIL Open Font License 1.1). I then read its character map with fontTools and looked for U+20A6 (₦) and U+25B2 (▲).

| Font | Role | ₦ U+20A6 | ▲ U+25B2 | Notes |
|---|---|---|---|---|
| **Danfo** (Afrotype) | Display | **yes** | yes | Made from Lagos danfo cut-out lettering. Variable ELSH axis 0 to 100. The most on-theme choice. Display sizes only (60 px and up). |
| **Baloo 2** | Body + numbers | **yes** | yes | Rounded, chunky, very readable at small sizes; weights 400 to 800. Strong for numbers. |
| **Bungee** | Display (signage) | **yes** | yes | Made for vertical and horizontal street signs; all caps. Good for labels like "PARK". |
| **Nunito** | Body | **yes** | no | Rounded and friendly; weights 200 to 1000. |
| **Lexend** | Body (readability) | **yes** | no | Designed for easier reading; weights 100 to 900. |
| **Alfa Slab One** | Display (sign-painter slab) | **yes** | n/a | Poster and sign-writing feel. |
| **Paytone One** | Display (chunky) | **yes** | n/a | Rounded-heavy, very game-like. |
| **Anton** | Display (condensed) | **yes** | n/a | Poster headlines; fits long route names. |
| Agu Display, Sankofa Display | Display | **yes** | n/a | From African designers; Agu has a MORF axis. Use for a logo at most. |
| Inter, Noto Sans, Montserrat, Work Sans, Plus Jakarta Sans, Bricolage Grotesque, Grandstander | Body | **yes** | varies | Safe fallbacks. |
| Fredoka, Lilita One, Titan One, Poppins, Rubik, Outfit, Figtree, Archivo Black, Bebas Neue, Bowlby One, Chango, Atkinson Hyperlegible Next, DM Sans, Manrope, Sora, Dosis, Shrikhand, Sniglet, Ga Maamli | – | **NO** | – | Avoid, or ₦ falls back to another font and looks wrong. |

Godot's built-in font is Open Sans SemiBold ([Godot: Using fonts](https://docs.godotengine.org/en/4.7/tutorials/ui/gui_using_fonts.html)).

### For Danfo Empire
- **Pair: Danfo (headlines, logo, "Give ₦150", "+₦7,400") and Baloo 2 (everything else, including the note buttons and meter numbers).** Both have ₦ and ▲▼, so no fallback is needed. Add Noto Sans as a `fallbacks` entry anyway, as a safety net for anything Pidgin or Yoruba text might need (for example ẹ, ọ, ṣ; check these in Baloo 2 before shipping Yoruba lines).
- Use a `FontVariation` for Baloo 2 Bold (wght 700) and ExtraBold (800), and for Danfo at ELSH 50. One variable file each keeps the APK small (Baloo2 is 683 KB, Danfo 147 KB).
- Keep fonts **rasterised, not MSDF**, for body text: MSDF has no hinting, so small sizes look less sharp, and its first render costs more ([Godot: Using fonts](https://docs.godotengine.org/en/4.7/tutorials/ui/gui_using_fonts.html)). MSDF is worth trying only for the big pop numbers that scale during tweens. If you outline MSDF text, set its pixel range to at least twice the outline size.
- Log both fonts in CREDITS.md: name, Afrotype or Baloo designers, OFL 1.1, URL. Include the OFL.txt.

---

## 5. Juice and feedback

### Findings
- Press effect: about 95% scale on finger-down. Press feedback should take 50 to 100 ms. UI transitions can take 150 to 200 ms, and anything that holds up input for more than about 250 ms feels like lag ([gamejuice UI feedback](https://gamejuice.pages.dev/articles/ui-feedback-design)). Kill a running tween and reset the scale before starting a new one, so repeated taps do not stack.
- "Juice It or Lose It" (Jonasson and Purho): about 20 small tweaks, none impressive alone; the total is what counts ([summary](https://gamejuice.pages.dev/articles/juice-it-or-lose-it-lessons), [Brad Woods notes](https://garden.bradwoods.io/notes/design/juice)).
- Count-ups: a Label's `text` cannot be tweened directly. Use `tween_method` on an int and write `"₦%s" % format(value)` each step ([Godot forum](https://forum.godotengine.org/t/score-counter-for-a-game-over-screen/74208)).
- **Haptics:** "less is more". A good key-click lasts **10 to 20 ms**. Long one-shot vibrations feel "buzzy", and "given the choice of buzzy haptics or no haptics, choose no haptics". Make important events stronger than frequent ones, and use the same effect for the same kind of action ([Android haptics principles](https://developer.android.com/develop/ui/views/haptics/haptics-principles)). `Input.vibrate_handheld(duration_ms, amplitude)` needs the **VIBRATE permission in the Android export preset**, and the phone's own settings can switch it off ([Godot Input docs](https://docs.godotengine.org/en/4.7/classes/class_input.html)).

### For Danfo Empire (timings)
| Moment | Visual | Time | Haptic (`vibrate_handheld`) |
|---|---|---|---|
| Any button down | scale 0.95 + drop 4 px (bottom-border swap) | 60 ms in, 120 ms back with TRANS_BACK, EASE_OUT | none (too frequent) |
| Note added | note chip flies from the button to the "given" row | 180 ms, EASE_OUT | 12 ms, amplitude 0.3 |
| Exact change | "+₦250" pop rises 80 px and fades; cash count-up in the top bar | pop 600 ms; count-up 400 ms | 20 ms, 0.6 |
| Overpaid / wrong | red "−₦100" pop; given row shakes ±12 px, 3 times | 240 ms | 2 × 15 ms with a 60 ms gap |
| Passenger walks off | passenger slides out; Goodwill bar shakes | 300 ms | 30 ms, 0.5 |
| Event card in | slides up from below + scale 0.9 to 1.0 | 220 ms, TRANS_BACK | none |
| Card result | card flips (scale x 1 to 0 to 1, swap content at 0) | 2 × 120 ms | 15 ms |
| Meter ≤ 20 | bar pulses (alpha 1 to 0.55) + ▼ icon | 800 ms loop | none |
| Evening ledger | lines appear one by one, profit counts up last | 120 ms stagger, 700 ms count | 25 ms when the count finishes |
| Screen change | cross-fade with an Ink ColorRect | 150 ms out + 150 ms in | none |

`data/game.json` has `vibrate_ms: 20`. That is right for confirmations. Move the per-event values into data (`haptics: {"note": 12, "exact": 20, ...}`) and keep the Settings toggle. Check that `VIBRATE` is ticked in `export_presets.cfg`.

---

## 6. Responsive layout in Godot 4.7

### Findings
- The Godot docs recommend `canvas_items` + `expand` for mobile, which "makes better use of tall smartphone displays". For tablets and foldables, consider "a base resolution that has a 3:4 aspect ratio". The Stretch Scale "can be exposed to players" as an accessibility option. The Default Theme Scale is read only once, at startup ([Multiple resolutions, 4.7](https://docs.godotengine.org/en/4.7/tutorials/rendering/multiple_resolutions.html)). The project already uses 1080×1920 with `canvas_items` and `expand`. That is correct.
- With `expand`, a 20:9 phone gets a **taller** viewport (1080 × 2400) and a tablet gets a **wider** one (for example 1440 × 1920 at 4:3). Your layout has to absorb that extra space, so do not position things in absolute pixels.
- Anchors suit simple layouts. Containers suit "tycoon or simulation games". Inside a container, the container decides positions. The `expand` size flag and `stretch_ratio` share out spare space, and AspectRatioContainer keeps art in proportion ([GUI containers](https://docs.godotengine.org/en/4.7/tutorials/ui/gui_containers.html)).
- Safe area: `DisplayServer.get_display_safe_area()` returns screen pixels. Convert it with `get_viewport().get_final_transform().affine_inverse()` and apply it as MarginContainer margins ([Godot forum script](https://forum.godotengine.org/t/simple-way-to-manage-the-notch-on-ios-and-android-mobile-devices/86971)). Some phones report odd values (a Pixel 7 report: [gamedev.tv](https://community.gamedev.tv/t/weirdly-low-safe-area-top-on-google-pixel-7/239756)). Android 15 draws apps edge-to-edge by default when targetSdk is 35 or higher, so the cutout and bars cover the UI unless insets are handled ([Android edge-to-edge](https://developer.android.com/develop/ui/views/layout/edge-to-edge)). You can simulate cutouts on a phone under Developer options.
- Command-line testing: `--resolution WxH`, `--write-movie`, `--fixed-fps`, `--quit-after`, `--rendering-method gl_compatibility` ([Command line tutorial](https://docs.godotengine.org/en/4.7/tutorials/editor/command_line_tutorial.html)).

### For Danfo Empire
1. **One `SafeArea` root** (a MarginContainer at full rect) for every screen. Use the forum conversion above and call it again on `get_viewport().size_changed`. Add a minimum of 24 px top and 24 px bottom, so phones that report 0 still get room. Today `route.gd` has its own `_safe_bottom()`; replace it with the shared root.
2. **Three layout bands per screen**, all in containers:
   - top bar (fixed height 200 px + safe top),
   - a **flexible middle** (`size_flags_vertical = EXPAND_FILL`) that takes all extra height on tall phones (the street, the passenger, the bus art: put the art in an AspectRatioContainer),
   - a bottom sheet with a fixed content height and the main action, + safe bottom.
   On 20:9 the street simply grows; the buttons stay in the thumb zone.
3. **Tablets:** cap content width at about 1200 px. Put each screen's content in a CenterContainer, or use a MarginContainer whose side margins = `max(0, (width − 1200) / 2)`, so a 4:3 tablet shows the same column with a patterned edge, not stretched buttons.
4. Font sizes stay in base pixels (canvas_items scales them). Do not use Default Theme Scale. Offer the "Text size: Normal / Large" option through `get_tree().root.content_scale_factor` (1.0 / 1.15) if there is time.
5. **Test matrix** (add to the playtest skill): `--resolution 540x960` (16:9), `540x1170` (19.5:9), `540x1200` (20:9), `540x1260` (21:9), `720x960` (3:4 tablet), `600x960` (16:10). Take a screenshot of each screen at each size.

---

## 7. Theme system for a code-built UI

### Findings
- Type variations "extend another, base type". The control uses both, and the variation's values win. Use them instead of repeating per-control overrides, which "quickly becomes hard to manage". They show in the editor dropdown only if they are in the project-wide theme ([Theme type variations](https://docs.godotengine.org/en/4.7/tutorials/ui/gui_theme_type_variations.html)). In code: `theme.set_type_variation("PrimaryButton", "Button")`, then `button.theme_type_variation = &"PrimaryButton"`.
- Save project-wide themes as a standalone resource ([Theme editor](https://docs.godotengine.org/en/4.7/tutorials/ui/gui_using_theme_editor.html)). The project already sets `theme/custom = res://src/ui/theme.tres`.
- Godot docs say there are no StyleBoxFlat performance warnings except `corner_detail`.

### For Danfo Empire
- Today `route.gd` styles buttons by hand (`_style_button(b, color, 48, 130)`), and so do the other screens. Move all of it into **one `theme.tres` built by one script** (`src/ui/theme_builder.gd`, a tool script, or built at startup), with these type variations:
  `PrimaryButton`, `SecondaryButton`, `DangerButton`, `ChoiceButton`, `NoteButton50/100/200/500`, `ChipButton`, `TopBar` (PanelContainer), `SheetCream`, `SheetDark`, `CardPaper`, `TileUpgrade`, `TitleLabel`, `HeadlineLabel`, `BodyLabel`, `CaptionLabel`, `MoneyLabel`, `GainLabel`, `LossLabel`, `MeterBar`, `MeterBarDanger`.
  Screens then only set `theme_type_variation`. The high-contrast mode is a **second theme with the same variation names**, swapped at the root: no layout change, as DESIGN.md asks.
- Set `focus` to a visible 4 px Yellow outline StyleBox, not StyleBoxEmpty. Android TV, keyboard and accessibility users need it, and it costs nothing.

---

## 8. Onboarding: tips and coach marks

### Findings
- NN/g: show one hint at a time, in context; keep it short; prefer visuals; make hints look different from the real UI so people do not try to tap them; series of wordy tips make an app look "overly complicated and daunting" ([NN/g](https://www.nngroup.com/articles/mobile-instructional-overlay/)).
- Roblox: "Highlighting something that players should look at is more effective than describing it in text". Example: *Hello Kitty Cafe* spotlights the target button and dims the rest. Trigger tutorials on the first use of a feature, and push non-essential teaching to later sessions ([Roblox onboarding](https://create.roblox.com/docs/production/game-design/onboarding-techniques)).
- Apple: put a "How to play" button players can reopen any time, and let them skip ([Apple: Onboarding for games](https://developer.apple.com/app-store/onboarding-for-games/)).

### For Danfo Empire
- The first passenger is the tutorial (already the plan). Add a **spotlight**: an Ink layer at 70% over everything except the 4 note buttons (draw 4 rects around the hole, or one ColorRect with a tiny shader that cuts out a rounded rect). Add a pulsing hand or arrow pointing at the right note, and the tip bubble "Tap notes to give change". It disappears on the first correct tap.
- Tip bubble style: Paper with an Ink outline, a 24 px tail pointing at the target, **Baloo 2 italic-free, a different colour from buttons** (Sand fill + Ink text), no button look. Tap anywhere to close. At most one tip per screen visit, and never on the same screen twice in a day.
- Order: Day 1 stop 1 = notes; first Student = Grant/Refuse; first fake note = Reject; first event card = "each choice changes your meters" (point at the ▲▼ previews); Day 2 morning = Shop. Everything else lives in the How to play guide (reachable from the menu and pause).
- Settings: "Show tips" on/off, and "Reset tips".

---

## 9. Accessibility

### Findings
- Xbox XAG 102: 4.5:1 for standard text, 3:1 for large text and large visual elements, 3:1 for inactive text, **7:1 in high-contrast mode**; never rely on colour alone; outline text and icons against changing backgrounds ([XAG 102](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/102)).
- XAG 101: mobile minimum text = 18 px at 100 DPI, scaling linearly (a 5.5" 1080p phone is about 400 DPI, so about 72 px real). Allow text scaling up to 200%; line spacing 1.5; use sentence case for sentences; offer a sans-serif option if stylised fonts are used ([XAG 101](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/101)). See also [Game Accessibility Guidelines basics](https://gameaccessibilityguidelines.com/basic/).

### Measured palette contrast (WCAG formula)
| Pair | Ratio | Verdict |
|---|---|---|
| Ink on Yellow | 11.49 | ✅ (buttons) |
| White on Yellow | 1.61 | ❌ never |
| Ink on Paper / Cream | 17.80 / 15.80 | ✅ |
| Muted on Paper | 5.01 | ✅ |
| **Muted on Cream** | **4.45** | ❌ just fails; darken Muted to **#6A5B4A** (5.59 on Cream, 6.29 on Paper) |
| Sand on Ink / Dark | 12.64 / 11.41 | ✅ |
| Good on Paper / Cream | 5.14 / 4.56 | ✅ (just) |
| Bad on Paper / Cream | 6.28 / 5.58 | ✅ |
| **Good on Ink** | **3.46** | ❌ for text; add **Good-light #5BD69A** (10.17 on Ink) |
| **Bad on Ink / Dark** | **2.83 / 2.56** | ❌ add **Bad-light #FF7A6B** (7.27 on Ink, 6.57 on Dark) |
| White on Good / Bad | 5.35 / 6.54 | ✅ |
| Muted on Dark | 3.21 | ❌ use Sand for secondary text on Dark |

Colour-blind check (deuteranopia simulation): Good → #6F6849, Bad → #756916. **They look the same**, so the existing rule (every gain and loss has a sign + ▲/▼) is necessary, not optional. Meters must also differ by **icon and position**, not colour.

### For Danfo Empire
- Add the two "-light" tokens for dark surfaces (top bar, route sheet).
- Meter bars: fill = meter's own colour; when danger ≤ 20, switch to Bad-light **plus** an outline pulse **plus** a "!" badge on the icon.
- High-contrast theme: pure #000 and #FFF surfaces, Yellow only as button fill, 4 px outlines everywhere, no pattern backgrounds, 7:1 everywhere.
- Smallest text: 36 px at the 1080 base (captions). Body: 44 px. Nothing that the player must act on is under 48 px.

---

## 10. Performance on low-end Android

### Findings
- Godot 4.7 renderers: **Mobile requires Vulkan/D3D12/Metal** and is "Supported (high-end)" on mobile. **Compatibility** (OpenGL) is for "older or low-end" hardware, has a lower base cost, and "is usually good enough for 2D". Since 4.4, Mobile falls back to Compatibility when Vulkan is missing ([Renderers](https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html)).
- Batching breaks on texture, material and blend changes, and Spine-style meshes are not batched in the RD canvas renderer ([Godot 3 batching doc](https://docs.godotengine.org/en/3.6/tutorials/performance/batching.html), [forum, 4.4](https://forum.godotengine.org/t/anyone-know-why-a-single-spine-model-takes-up-dozons-of-draw-calls/108149)). Use the profiler's draw-call count on your own scenes as the real test.
- The project uses `renderer/rendering_method="mobile"`.

### For Danfo Empire
- **Switch to the Compatibility renderer** (`gl_compatibility`) for the APK. Android Go and 32-bit phones often have weak or broken Vulkan drivers. The game is 2D UI with no advanced effects, so you lose nothing and the startup cost is lower. Test both on the real phone with `--rendering-method` before deciding. Since this changes `project.godot`, both teammates should agree.
- Avoid: blurred shadows (`shadow_size` > 0) on many items; full-screen shaders; `clip_children`; many semi-transparent full-screen layers; changing `theme_override` styleboxes every frame (create once, reuse); new `Tween`s on every `_process`; Labels with autowrap inside containers that resize every frame. Prefer hard offset shadows, flat colours and one shared Theme.
- Keep pop labels in a small pool (6 to 8) instead of creating and freeing them on every coin.
- Audio: short OGG files, mono, 22 to 44 kHz. You already have 6 SFX players.

---

## 11. Images and art assets

The user wants real images, not only shapes drawn in code. Panels and buttons should **stay StyleBoxFlat**: they are cheap, sharp at every resolution, and easy to re-theme for high contrast. The art goes where the meaning is: the bus, passengers, backgrounds, icons, the notes and the moment screens.

### 11.1 Where to get clearly licensed art

| Source | Licence | What it fills in Danfo Empire | URL |
|---|---|---|---|
| **Kenney (all packs)** | **CC0**: "Attribution is not required", commercial use allowed ([Kenney support](https://kenney.nl/support)) | see the rows below | https://kenney.nl/assets |
| Kenney **UI Pack** (2.0, 430 assets, 5 colours) | CC0 | Reference or spare parts only: check marks, arrows, sliders, toggles. Keep StyleBoxFlat for panels | https://kenney.nl/assets/ui-pack |
| Kenney **Game Icons** / **Board Game Icons** (250 files: cards, dice, coins, actions) | CC0 | Pause, settings, sound, lock, star (reputation), coin/cash, dice (daily route) | https://kenney.nl/assets/board-game-icons |
| Kenney **Emotes Pack** (vector + pixel) | CC0 ([OGA mirror](https://opengameart.org/content/emotes-pack)) | Mood bubbles over passengers: angry, happy, "…" when patience is low | https://opengameart.org/content/emotes-pack |
| Kenney **Toon Characters 1** / **Shape Characters** (separate faces, hands) | CC0 | Base bodies for passengers; recolour skin, clothes and headwear to look Lagos (gele, cap, school uniform, agbada) | https://www.kenney.nl/assets/toon-characters-1 · https://kenney-assets.itch.io/shape-characters |
| Kenney UI Audio / Interface Sounds | CC0 | tap, coin, error sounds | https://kenney.nl/assets |
| **game-icons.net** (~4,000 monochrome SVG icons) | **CC BY 3.0**: you must credit each icon's **author** ("Icons made by Lorc / Delapouite… Available on https://game-icons.net") ([about](https://game-icons.net/about.html)) | Event card icons (rain, fuel can, police cap, tyre, bag, horn, radio, road block), shop upgrade icons | https://game-icons.net |
| **Google Material Symbols** (13k icons) | Apache 2.0, no attribution needed (keep the licence file) | Plain system icons: pause, settings, volume, share, back, info | https://fonts.google.com/icons |
| **Tabler Icons** / **Phosphor** / **Lucide** | MIT / MIT / ISC ([Iconify listing](https://icon-sets.iconify.design/)) | Same job as Material; Phosphor has a "fill" and "bold" weight that suits thick outlines | https://tabler.io/icons · https://phosphoricons.com · https://lucide.dev |
| **OpenGameArt** | Mixed per file: **filter to CC0**; CC-BY and OGA-BY need credit; **avoid CC-BY-SA and GPL** (they force your art to share-alike) ([OGA-BY FAQ](https://opengameart.org/content/oga-by-30-faq)) | Backgrounds and cars, if a CC0 one fits | https://opengameart.org |
| itch.io free asset packs | **Licence varies per pack**: read each page; many are "free, credit me", and some forbid redistribution in a public repo | Only if the licence is CC0 or CC-BY and allows source redistribution (your repo is public) | https://itch.io/game-assets/free |

Rules for this project:
- Prefer **CC0 > MIT/Apache/OFL > CC BY**. Never CC-BY-NC (unclear for a prize), CC-BY-SA or "free for personal use".
- The repo is public, so every source file ships in it: the licence must allow redistribution.
- One row per asset in CREDITS.md: file path, name, author, licence, URL, changes made.
- Real danfos, banknotes and brand logos are out: no photos of real banknotes (DESIGN.md says notes are stylised), no petrol-station or bank brands on buildings.

### 11.2 AI-generated images

Findings:
- US Copyright Office (Part 2 report, 29 Jan 2025): works made **entirely by AI are not copyrightable**, even with detailed prompts. Human selection, arrangement or real modification can be protected ([copyright.gov](https://copyright.gov/newsnet/2025/1060.html), [Jones Day summary](https://www.jonesday.com/en/insights/2025/02/copyrightability-of-ai-outputs-us-copyright-office-analyzes-human-authorship-requirement)). The practical effect: you would not own those images, and the open questions about training data remain (Part 3).
- Stores and jams treat AI art as something to **disclose**. Steam asks whether players see AI-generated content, and its 2026 rewrite still keeps that question ([VGC](https://www.videogameschronicle.com/news/valve-has-significantly-rewritten-steams-rules-for-how-developers-much-disclose-ai-use), [PC Gamer](https://www.pcgamer.com/software/ai/steam-updates-ai-disclosure-form-to-specify-that-its-focused-on-ai-generated-content-that-is-consumed-by-players-not-efficiency-tools-used-behind-the-scenes/)). 2026 jams I found either allow it if it is declared and credited ([Victoria VR AI Builder Hackathon](https://www.victoriavr.com/news/ai-builder-hackathon-2026-the-building-period-2042daf3)) or require all pre-made or sourced assets to be declared ([Epic AI MegaJam](https://forums.unrealengine.com/t/vibe-your-way-to-50k-the-2026-epic-ai-megajam-is-coming/2843983?page=2), [Builder.io rules](https://www.builder.io/hackathon/rules)).
- **I could not find any public Mavuly rule on AI images.** CLAUDE.md only records that AI-assisted *coding* is allowed when a team member prompts it.

For Danfo Empire:
1. **Ask the organizers in writing first** ("Are AI-generated images allowed if disclosed?"). Save the answer in `docs/DECISIONS.md`. Until then, treat AI art as **not allowed in the final build**.
2. If it is allowed: use it for **concept and reference only** (colour mood boards, poses), then redraw or trace it as your own flat vector. That is cleaner legally and keeps one consistent style. If an AI image ships, give it a CREDITS.md row: "AI-generated with <tool>, prompted by <teammate>, edited by <teammate>, <date>". Mention it in the README too (judges value honesty; the README already discloses Claude Code use).
3. Never prompt for a real person, brand, logo or real banknote, or "in the style of" a named living artist.

### 11.3 Drawing our own art: SVG into Godot 4.7

Findings:
- Godot imports SVG by **rasterising it at import time**. The `Scale` option sets the size it is rasterised at (1.0 = the size in the file). Text must be converted to paths. "Complex vectors may not render correctly", so export those to PNG from Inkscape. Lossless is the default and right for 2D. **VRAM Compressed "should be avoided for 2D"** (artifacts). **Mipmaps add about 33% memory** and only help if the art is shown much smaller than its size. Size Limit protects against the mobile 4096×4096 maximum ([Importing images](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_images.html)).
- `DPITexture` (experimental) is an SVG texture that re-rasterises to match the viewport scale. It is useful for icons that must stay sharp on 1440p phones and tablets ([DPITexture](https://docs.godotengine.org/en/4.7/classes/class_dpitexture.html)).
- `NinePatchRect` / `StyleBoxTexture`: four patch margins keep the corners; the centre stretches or tiles ([NinePatchRect](https://docs.godotengine.org/en/4.7/classes/class_ninepatchrect.html)).

Workflow:
- **Tools:** [Inkscape](https://inkscape.org) (free, GPL; its output is yours) or Figma's free plan, for vectors. [Krita](https://krita.org) for painted textures if you need any.
- **Canvas:** draw at the 1080 base size (1 SVG unit = 1 px). Then import scale 1.0 matches the game, and 1.5 to 2.0 gives sharp art on 1440p phones (import scale 1.5 is a good default for characters and the bus).
- **Style rules (one style everywhere):** flat fills from the palette, plus 3 skin tones and 6 clothing colours; **6 px Ink outline** on characters and the bus (3 px on small icons); no gradients except the sky; one light direction (top-left), shown as one flat darker "shadow" shape; rounded joins. Same rules as the "Sign-writer" direction.
- **Recolourable layers:** export the bus body as a separate white shape and tint it with `modulate` for each paint job; same for passenger clothes. One file then gives many variants.
- Save `.svg` sources in `art/src/` (or next to the asset) and commit them. Never write `.import` files by hand: let the editor create them.

### 11.4 Import and performance on low-end Android

- **Import presets:** UI icons and characters: Lossless, mipmaps off, Fix Alpha Border on, filter Linear. Large backgrounds (sky, skyline, street): **Lossy, quality 0.8** (WebP), mipmaps off. Never VRAM Compressed for 2D UI.
- **Size budget:** keep every texture ≤ 2048 px on its long side (Size Limit 2048). A 1080×1100 RGBA background is about 4.7 MB in VRAM; keep the total art under about 60 MB VRAM, which low-RAM Android Go phones can manage.
- **Backgrounds as layers, not phases:** one skyline + one street, re-tinted with `modulate` for morning, day and evening (and darker for rain). That is 3 textures instead of 9.
- **Atlases:** put the small icons (meters, shop, event cards, emotes) into one or two atlas PNGs (with `AtlasTexture` regions, or Godot's sprite-sheet import) so the UI batches with fewer texture switches.
- **Panels:** StyleBoxFlat as now. Use NinePatchRect/StyleBoxTexture only for a special "sticker" card edge or a torn-paper ticket, with a texture of about 128×128 and patch margins of 40.
- **APK size:** the 64-bit APK is about 27 MB and the engine is most of it. Art at these budgets adds about 3 to 6 MB in Lossy WebP. Fonts add about 0.9 MB (Danfo + Baloo 2). Check `build/` sizes after each art drop. Android recommends WebP for image assets ([Android game size](https://developer.android.com/games/optimize/game-size)), and the Godot forum reports that Lossy import is the biggest lever for the .pck size ([forum](https://forum.godotengine.org/t/absurd-file-size-increase-when-my-project-is-exported-to-apk/130000)).

### 11.5 Art plan for Danfo Empire

Style: **flat vector with thick Ink outlines** (fits direction A, "Sign-writer"). Everything is drawn at the 1080×1920 base. Each owner keeps their file area: Karris owns UI art, Hero owns the route and event-card scenes, so agree who draws what.

| # | Asset | Size at 1080 base | Source | Screens |
|---|---|---|---|---|
| 1 | Danfo bus, side view, layered (body to tint, stripes, windows, wheels, slogan plate) | 900×420 | Own SVG | Main menu, crew, travel, run end |
| 2 | Bus, rear view with slogan sticker | 520×480 | Own SVG | Route (front of the stop), run end |
| 3 | Passengers: Regular ×3, Student, Elder, Big-note payer, Fake-note payer (bust, layered for recolour) | 360×520 each | Kenney Toon/Shape Characters recoloured, or own SVG | Route |
| 4 | Passenger mood bubbles (happy, angry, waiting) | 96×96 | Kenney Emotes (CC0) | Route |
| 5 | Lagos skyline, 2 layers (far towers with windows, near buildings and billboards with fictional names) | 1080×700 (+ 1620 wide for slow parallax) | Own SVG | Main menu, morning, evening |
| 6 | Street + bus-stop scene (kerb, shelter, kiosk, okada parked) | 1080×1100, tileable horizontally | Own SVG | Route middle band (grows on tall phones) |
| 7 | Sky gradient | 4×256 gradient texture, stretched | GradientTexture2D in code | All, tinted per phase |
| 8 | Rain overlay | 256×256 tile, alpha | Own | Route when raining |
| 9 | Meter icons: Goodwill (smiling face), Bus (wrench on bus), Park (park flag / union badge), Cash (₦ coin) | 96×96 (draw at 192) | Own SVG or game-icons (credit) | Top bar, evening, card previews |
| 10 | Event card icons, 12+ | 192×192 | game-icons.net recoloured (CC BY, credit authors) or own | Event card |
| 11 | Shop icons: seat covers, engine tune, loud horn, spare tyre, cash box, paint can | 160×160 | Own SVG / game-icons | Shop |
| 12 | Note faces ₦50/100/200/500: stylised (big numeral, simple pattern lines, a fictional emblem), **not** real banknote designs | 300×180 | Own SVG | Note buttons, given-notes chips (small) |
| 13 | Fake-note tell: the same note with a visible flaw (wrong colour band, smudged numeral) | 300×180 | Own SVG | Route (fake-note payer) |
| 14 | Route tiles: Yaba, Oshodi, Ikorodu small vignettes | 320×200 | Own SVG | Morning |
| 15 | Run-end illustrations: broken bus (smoke), empty bus, padlocked park gate, union flag on your bus, broke (empty cash box), week complete (bus with garland) | 640×420 each | Own SVG | Run end |
| 16 | Driver portraits for crew picker | 240×240 | Own / Kenney recolour | Crew |
| 17 | Simple UI glyphs: pause, settings, sound, share, back, lock, star | 64×64 | Material Symbols / Phosphor (Apache/MIT) | Everywhere |
| 18 | App icon + Android adaptive icon (foreground in the 66% safe zone) | 512×512, 432×432 | Own SVG (bus front + ₦) | Launcher |

Priority if time is short: 1, 3, 9, 12, 6, 10, then the rest. Code-drawn placeholders (`bus_art.gd`, `icon_art.gd`) stay as the fallback until each image lands.

---

## Proposed design system

All sizes are in px at the 1080×1920 base (1 dp ≈ 2.6 px on this base; 48 dp ≈ 126 px).

### Spacing scale (8-pt grid, ×1.5 for base pixels)
`4, 8, 16, 24, 32, 48, 64, 96`. Use 24 between related items, 48 between groups, 64 side gutter (minimum 48 on narrow phones), and 32 inside cards.

### Type scale
| Token | Font | Size | Use |
|---|---|---|---|
| Display | Danfo ELSH 50 | 120 | Logo, "WEEK COMPLETE", run-end reason |
| Headline | Danfo ELSH 0 | 88 | "Give ₦150", "+₦7,400", card titles |
| Title | Baloo 2 800 | 64 | Screen titles, the top-bar cash |
| Button | Baloo 2 800 | 52 | All button labels, note values |
| Body | Baloo 2 600 | 44 | Card text, ledger lines, speech bubbles |
| Label | Baloo 2 700 | 38 | Meter numbers, chips, prices |
| Caption | Baloo 2 600 | 36 | Hints, secondary info (minimum) |
Line spacing 1.3 for body (1.5 for blocks over 2 lines).

### Corner radii
`12` chips, pips and small badges · `24` buttons, tiles, note buttons · `40` cards, sheets (top corners only for bottom sheets) · `999` round icon buttons (pause, back).

### Shadows and depth
- **Edge (buttons):** `border_width_bottom` 6 px in the fill's darker shade (fill × 0.78). Pressed: border 0, `content_margin_top` +6.
- **Float (cards, tips, sheets):** `shadow_size` 0, `shadow_offset` (0, 10), `shadow_color` Ink at 35%.
- **Outline:** 3 px Ink on Paper cards, tiles and bubbles; 4 px in high-contrast mode.
- `corner_detail` 6, `anti_aliasing` on, size 1.0.

### Button styles (minimum height 132 px, minimum width 132 px, 24 px gap)
| Variation | Fill | Text | Edge | Use |
|---|---|---|---|---|
| Primary | Yellow #F7C600 | Ink | #C09A00 | One per screen: Play, Next day, Collect |
| Secondary | Paper on light / Dark on dark | Ink / Sand | Sand / Ink | Back, Shop, Settings |
| Danger | Bad #B3261E | White, bold | #8A1C16 | Quit run, Reject note |
| Choice (event card) | Paper + 3 px Ink outline | Ink; effect row underneath in Label size | Sand | 2 to 4 per card, full width, stacked |
| Note ₦50/100/200/500 | teal / purple / green / blue (existing) | White, Button size or larger (large-bold rule) | darker shade | 2×2 grid, each ≥ 300×180 |
| Chip | Cream, 12 radius | Ink | none | Weather, fare call, "+2 waiting" |
States: normal → pressed (no edge, −4 px) → disabled (fill Sand, text #6A5B4A, no edge, at least 3:1) → selected (4 px Ink outline + ✓ badge, never colour alone).

### Colour roles (keep the palette and add 3 tokens)
| Role | Token |
|---|---|
| Primary action, cash, highlights | Yellow |
| Text on light, top bar background, outlines | Ink |
| Route sheet, night surfaces | Dark |
| Sheets | Cream |
| Cards, tiles, bubbles | Paper |
| Text on dark, borders, disabled fill | Sand |
| Secondary text on light | **Muted → #6A5B4A** (darkened to pass 4.5:1 on Cream) |
| Gain on light / on dark | Good / **Good-light #5BD69A** (new) |
| Loss on light / on dark | Bad / **Bad-light #FF7A6B** (new) |

Keep the palette: it already reads as "danfo" (yellow + black), Ink on Yellow is 11.5:1, and the warm neutrals fit Lagos dust and sunlight. Only the three changes above are needed, and contrast numbers back each one.

### Three visual directions to choose from

**A. "Sign-writer" (recommended).** Bus-body yellow and Ink stripes, Danfo cut-out headlines, flat fills with a hard bottom edge on buttons and 3 px Ink outlines, like painted shop signs and stickers. Cream sheets with a faint drawn motif. Bold, local and readable; cheap to render. Risk: busy if outlines go everywhere, so keep outlines for cards and tiles only.

**B. "Motor-park night".** Dark-first: Ink and Dark surfaces, Yellow and the note colours glow against them like lit kiosk signs and headlights. Sand text, Good-light and Bad-light for numbers. Feels premium and saves battery on OLED. Risk: needs the -light tokens everywhere and loses the sunny Lagos daytime mood; the morning screen has to stay bright.

**C. "Poster pop".** Inspired by hand-painted West African film posters and market banners: tilted sticker badges, big Danfo or Alfa Slab One titles in two colours with an offset shadow, more pattern, and saturated fills on run-end and new-best screens. Most memorable in a demo video. Risk: hardest to keep "one main action per screen" clear, so use it only on moment screens with A as the base.

---

## Per-screen redesign checklist

**Top bar (HUD)**
- [ ] PanelContainer `TopBar` in Ink, safe-top padding, about 200 px tall
- [ ] Left: Day chip "Day 3/7". Centre-left: cash in Title size, Yellow, the anchor that never moves; count-up on change
- [ ] Three meter rows (Goodwill, Bus, Park): 64 px icon + bar (24 px tall, 12 radius) + number in Label size; use Good-light and Bad-light on dark
- [ ] Danger: bar Bad-light + pulse + "!" badge. Park also shows a danger state near 100 (takeover): mark both ends on the bar
- [ ] Tapping a meter shows a one-line tip ("Park: keep between 0 and 100")
- [ ] Pause icon button (round, ≥ 126 px) top-right

**Main menu**
- [ ] Danfo logo (Display), bus art with the chosen slogan on the back window, skyline
- [ ] One Primary "Play" in the lower third; "Continue" replaces it when a run is saved (and "New run" becomes Secondary)
- [ ] Small row: Daily route chip (with ✓ if played), Unlocks (with badge), Settings, How to play

**Crew picker**
- [ ] Two horizontal carousels or 2-column tile grids (Bus, Driver); selected = 4 px Ink outline + ✓
- [ ] Locked tiles: Sand fill, lock icon, "⭐ 30" cost, at least 3:1 text
- [ ] Reputation shown top-right; Primary "Start week" at the bottom

**Morning**
- [ ] Sky gradient (bright), weather chip, "Where to today?" Headline
- [ ] Fuel slider: thick 48 px track, 96 px knob, ₦ cost live under it
- [ ] Three route buttons as tall tiles (name, one-line hint, fare range); locked route = lock + cost
- [ ] Shop as Secondary from Day 2; debt warning banner in Bad when in debt

**Fare call (at each stop)**
- [ ] Three Choice-style tiles side by side or stacked: Cheap / Normal / High, each with price and "👤×4 board" as icon + number
- [ ] "Squeeze extra" as a toggle chip with its Goodwill/Bus cost shown as ▼ pips
- [ ] Main action "Load up" Primary at the bottom

**Passenger / change sheet (route)**
- [ ] Street in the flexible middle; front passenger large, speech bubble (Paper + tail), "+2 waiting" chip
- [ ] Sheet (Dark): patience bar full width at the top (it turns Bad-light under 30% and the passenger art shows it too)
- [ ] "Paid ₦500 · Fare ₦250" Body in Sand; "Give ₦250" Headline in Yellow; given-notes row (chips, tap to take back)
- [ ] 2×2 note grid, each ≥ 300×180, 24 px gaps
- [ ] Student: Grant (Secondary) / Refuse (Secondary) replace the hint; fake note: Danger "Reject" with the visual tell circled; exact payer: Primary "Collect"
- [ ] Day 1 spotlight tip on the notes

**Event card**
- [ ] Ink scrim at 60%; Paper card, 40 radius, 3 px outline, float shadow; icon 160 px in a Yellow circle; Danfo title; Body text
- [ ] 2 to 4 Choice buttons stacked; each shows cost "₦200" and effect previews (meter icon + ▲/▼ + 1 to 3 pips)
- [ ] Unaffordable: disabled style + "Not enough cash" caption (not just grey)
- [ ] Result: card flip; one result line; meter deltas as chips; Primary "Continue"

**Evening**
- [ ] Purple-orange sky band; "+₦7,400" Headline in Good (or "−₦1,200" in Bad with ▼), counted up last
- [ ] Ledger card: fares, change lost, fuel, cards, lines staggered in, with a total line that matches
- [ ] Meter-change chips (icon + ▲▼ + number); a danger callout if any meter ≤ 20 or near the debt limit
- [ ] Primary "Next day" (Day 7: "See results")

**Shop**
- [ ] 5 upgrade tiles in a 1-column list (icon, name, one-line effect, 3 level pips, Buy button with price)
- [ ] States: affordable (Primary), too expensive (disabled + "Need ₦X more"), maxed (pips full, "MAX" chip), spare tyre used (strike + "Used")
- [ ] Paint jobs: horizontal swatch row with a bus preview; Back as Secondary at the bottom

**Run end**
- [ ] Poster moment (direction C touches): reason title in Display, illustration (broken bus, empty bus, padlock, union flag), days survived as a big number, "New best!" sticker
- [ ] Reputation earned with count-up; Primary "Play again"; Secondary "Share" (daily) and "Menu"

**Settings**
- [ ] Toggle rows (≥ 132 px tall): Sound, Vibration, High contrast, Show tips, Text size (if done)
- [ ] Toggles show ON/OFF text, not just colour

**Pause**
- [ ] Ink scrim; Paper sheet: Primary "Resume", Secondary "How to play", "Settings", Danger "Quit run" → confirmation sheet ("Quit run? Your progress this week is lost." Danger "Quit" / Secondary "Keep playing"); Android Back opens this

**How to play guide**
- [ ] 4 to 5 swipeable cards (one idea each, a picture + one line); page dots; "Got it" Primary on the last

**Tips (first-time bubbles)**
- [ ] One at a time, spotlight + arrow, Sand bubble style distinct from buttons, tap anywhere to close; a reset option in Settings

**Every screen**
- [ ] SafeArea root; top / flexible middle / bottom bands; one Primary button; screenshot checks at 16:9, 20:9, 21:9 and 3:4

---

## Candidate fonts and assets

| Asset | Licence | URL | ₦ checked |
|---|---|---|---|
| Danfo (Afrotype) | SIL OFL 1.1 | https://fonts.google.com/specimen/Danfo · https://github.com/Afrotype/danfo | yes |
| Baloo 2 | SIL OFL 1.1 | https://fonts.google.com/specimen/Baloo+2 | yes |
| Bungee | SIL OFL 1.1 | https://fonts.google.com/specimen/Bungee | yes |
| Nunito | SIL OFL 1.1 | https://fonts.google.com/specimen/Nunito | yes |
| Lexend | SIL OFL 1.1 | https://fonts.google.com/specimen/Lexend | yes |
| Alfa Slab One | SIL OFL 1.1 | https://fonts.google.com/specimen/Alfa+Slab+One | yes |
| Paytone One | SIL OFL 1.1 | https://fonts.google.com/specimen/Paytone+One | yes |
| Anton | SIL OFL 1.1 | https://fonts.google.com/specimen/Anton | yes |
| Agu Display | SIL OFL 1.1 | https://fonts.google.com/specimen/Agu+Display | yes |
| Noto Sans (fallback) | SIL OFL 1.1 | https://fonts.google.com/noto/specimen/Noto+Sans | yes |
| Kenney UI Pack / Game Icons (optional icons, sounds) | CC0 | https://kenney.nl/assets/ui-pack · https://kenney.nl/assets/game-icons | n/a |
| game-icons.net (event and shop icons) | CC BY 3.0 (credit each author) | https://game-icons.net | n/a |
| Kenney Toon Characters 1, Shape Characters, Emotes, Board Game Icons | CC0 | https://kenney.nl/assets | n/a |
| Material Symbols / Tabler / Phosphor / Lucide | Apache 2.0 / MIT / MIT / ISC | https://fonts.google.com/icons · https://tabler.io/icons · https://phosphoricons.com · https://lucide.dev | n/a |
| Inkscape (tool, output is yours) | GPL (tool only) | https://inkscape.org | n/a |

Font files were checked from the `ofl/` folder of https://github.com/google/fonts (Dec 2026). Each font comes with an `OFL.txt` that has to ship with the game.

Research ended: Wed 2 Dec 2026, 7:18:54 PM.
