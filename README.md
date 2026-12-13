# MacroMan

MacroMan generates native character-specific macros for learned abilities that require a form or stance in World of Warcraft: Forever. It covers Druid forms, Warrior stances, and Rogue Stealth.

## Install

Run [Create MacroMan Junction.cmd](<Create MacroMan Junction.cmd>) to link the workspace addon folder into the same Forever installation used by MuffinHud. For a different installation, pass its AddOns directory as the first argument. A regular installation can copy the MacroMan folder into the client's AddOns directory.

Reload WoW with /reload, then open /macro and select your character's tab. Look for names starting with **MM**. MacroMan syncs at login and when learned spells, forms, or talents change. Run /macroman to request a sync and see the totals. A sync requested in combat runs when combat ends.

## Use

- Press the macro to cast immediately in a valid form or stance. From another form or stance, press once to switch and again when the spell is ready.
- Put macros on a bar that stays visible through the switch, or bind them to the same button on each relevant bar page.
- Pounce and Ravage also require Prowl. From outside Cat Form, allow one press to shift, one to Prowl, and one to attack.
- MacroMan preserves macros you create or edit. When a talent build changes, previously generated macros stay in the character tab so their bar bindings survive when you switch back. Delete any you no longer want to keep. A deleted macro for a currently learned spell is recreated at the next sync.

The spell rules are specific to Forever and use localized spell names and learned ranks from the client's spellbook. The game still applies resource, equipment, target, positioning, stealth, and cooldown requirements. If the character tab is full, /macroman lists the abilities that did not fit.

Spell references used for the rules include the [Druid spellbook](https://questing.wiki/wow-forever/spells/druid/), [Warrior spellbook](https://questing.wiki/wow-forever/spells/warrior/), [Rogue spellbook](https://questing.wiki/wow-forever/spells/rogue/) and [Vanguard talent](https://www.wowhead.com/forever/spell=1310317/vanguard).
