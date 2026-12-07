# Dead Drop Guide

A small WoW Forever (16001) addon that walks a Rogue through C's quest chain:

1. **The Horn of Xelthos** (78261 → 78307, Shadowfang Keep, level 20+) — Rune of Deadly Brew
2. **The Eye of Bhossca** (78676 → 78699, Scarlet Monastery, level 30+) — Ruby-Adorned Blade / Rune of Shadowstep

## What it does

- A movable panel shows the current step. It moves forward automatically from quest state, the quest items in your bags, and which dungeon you're in. Use `<` / `>` to change the step by hand.
- **Outdoor steps** (the Pyrewood dead drop, Veenix in Stonetalon, the dungeon entrances, the SM Supply Locker) are handed to **Shortest Path Forever**, whose arrow shows the way.
- **Inside dungeons there is no arrow.** The game hides your position in instances, so no addon can point you there. Those steps are written directions.
- **Pickpocket steps** (Gemela, Gefell, Scarlet Scryer) and the graveyard `/sit` step show a button that targets the NPC and casts Pick Pocket. The addon also keeps a temporary character macro, `DDG Action`. It always holds the current step's action and is deleted once no step needs it. Drag the panel button onto a bar to place the macro. You can also bind a key under Key Bindings → AddOns → Dead Drop Guide.

## Commands

`/ddg` show · `/ddg hide` · `/ddg reset` · `/ddg step N` · `/ddg arrow` (re-send the arrow) · `/ddg clear` (cancel the arrow and delete the macro)

## Sources

The steps and coordinates come from Season of Discovery guides (warcraft.wiki.gg *The Horn of Xelthos*, Warcraft Tavern *Shadowstep rune*). Wowhead's Forever pages confirm the quests and the Ruby-Adorned Blade reward. Forever may differ slightly in places.
