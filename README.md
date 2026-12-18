# Black Mesa Roleplay Classic

An archived Aerolite Gaming Black Mesa Roleplay gamemode, originally developed around 2015 and derived from DarkRP. This fork is being updated for the current public Garry's Mod and GLua environment. It has received static compatibility work, but has not yet completed an in-game startup or gameplay smoke test. Treat it as a test server build until that happens.

## What is included

The gamemode combines DarkRP-style jobs, salaries, wallets, XP progression, door ownership, laws and police actions with Black Mesa themed roles. It also includes FAdmin administration, FPP prop protection, SourceBans integration, ATM banking, hunger and food, medical roles, letters, a pocket, a phone/radio system, and event-related modules. Some modules are disabled in the default configuration; see `gamemode/config.lua`.

## Install and prepare a server

1. Install a current dedicated Garry's Mod server and copy this repository folder to `garrysmod/gamemodes/bmrp/`. Keep `bmrp.txt` beside the `gamemode/` directory; the folder and metadata file are both named `bmrp`.
2. Copy the repository's `content/` tree into `garrysmod/gamemodes/content/`, preserving paths such as `models/`, `materials/`, and `sound/`. This repository does not contain a map BSP. Install and distribute the map you choose separately. See [Gamemode Creation on the Garry's Mod Wiki](https://wiki.facepunch.com/gmod/Gamemode_Creation) for the gamemode and shared-content folder layout.
3. Mount Counter-Strike: Source content on the server and clients. The included CSS mount check warns that DarkRP will not work without it. Check the server console and client download for missing models, materials, and sounds; a scan found resource references that are not present in this repository and may depend on mounted content or other addons.
4. Set `GM.Config.devmode` in `gamemode/config.lua`. With `1`, SourceBans is skipped and `tmysql4` is not needed for a local SQLite-backed test. With `0`, install a compatible `tmysql4` module and configure both MySQL connections in `gamemode/_MySQL.lua` and `gamemode/server/FAdmin_SQL.lua`; replace the historical settings with your own credentials. BMRP creates the core and SourceBans tables automatically when their database connections succeed.
5. Start with a disposable test database and a private server. Run the gamemode as `bmrp` (for example, `gamemode bmrp` in the server console or startup configuration), then check the server console for Lua errors, database failures, missing assets, and map setup issues.

Set `GM.Config.devmode = 1` in `gamemode/config.lua` for local development to skip SourceBans and use an empty in-memory ban list. FAdmin ban commands still use the engine ban list, but bans are not persisted to SourceBans in dev mode. Set devmode to `0` for a live server; then BMRP requires `tmysql4`, a reachable SourceBans database, and a loaded ban list before allowing joins. BMRP creates missing SourceBans tables but does not migrate incompatible pre-existing layouts. The core DarkRP database can use its SQLite fallback when MySQL is unavailable.

## Server configuration

- Main gameplay settings and disabled modules: `gamemode/config.lua`.
- Jobs, XP requirements, team caps, salaries, and job descriptions: `gamemode/shared.lua`; Mobile Operator is defined in `gamemode/modules/cellmod/shared.lua`.
- Core database settings: `gamemode/_MySQL.lua`.
- SourceBans database settings: `gamemode/server/FAdmin_SQL.lua`.
- Map schedule: `gamemode/server/bmschedule.lua`.

Defaults worth reviewing before launch include local voice, props costing $5, wallet tax enabled, custom job names disabled, custom spawns enabled, and vehicles restricted to admins by the main spawn menu. Admin weapon spawning is superadmin-only. Edit these in `gamemode/config.lua` to match your rules. Wiremod is optional for the core mode, though a few admin utilities and optional tools integrate with Wiremod.

## Jobs and progression

The normal XP requirement is the minimum XP for that role. Regular players gain 5 XP every 10 minutes; VIP players and admins gain 10 XP every 10 minutes. Most job checks let VIP, moderator, and admin groups bypass the XP threshold, but Mobile Operator's explicit check only grants that bypass to admins. Team caps may also apply; VIP can bypass the cap in the team-change code. The generic team system does not enforce the `DonatorOnly` field on its own, so use the actual checks below as the source of access behavior.

| Area | Role | Normal XP requirement |
| --- | --- | ---: |
| General | Visitor | 0 |
| Security | Security Officer | 35 |
| Security | Security Instructor | 45 |
| Security leadership | Section Manager | 200 |
| Research | Research Associate | 15 |
| Research | Hazardous Environment Supervisor | 15 |
| Research | Research and Development | 25 |
| Research | Science Instructor | 35 |
| Research leadership | Head Research and Development | 200 |
| Survey | Survey Team | 30 |
| Survey leadership | Head Survey Team | 200 |
| Medical/support | Medic | 10 |
| Medical/support | Cafe Cook | 5 |
| Facility support | Service Personnel | 5 |
| Facility support | IT Technician | 10 |
| Facility support | Bioworker | 45 |
| Facility support | Mobile Operator | 20 (admins bypass) |
| Government | Government Worker | 300 |
| Government | Administrator | 800 |
| HECU | HECU Medic | 400 |
| HECU | HECU Marine | 400 |
| HECU leadership | HECU Commander | 750 |

The code currently defines 22 roles, counting Visitor. Role caps are generally small and set in the team definitions; a cap of `0` means uncapped. Use the F4 job menu to review each role's in-game description and current availability.

## Built-in VIP behavior

VIP is implemented as the lowercase FAdmin user group `vip`. Assign the group through FAdmin so the player is recorded in `FAdmin_PlayerGroup`; the reserved-slot list refreshes from that table about once a minute. The built-in VIP checks provide:

- 10 XP every 10 minutes, compared with 5 for regular players.
- XP-threshold bypass on most roles and bypass of team caps, subject to explicit role checks such as Mobile Operator.
- Permission to use `/job` custom job names while `customjobs` remains disabled for regular players.
- Permission to spawn vehicles through the `gm_spawnvehicle` path, even though the general vehicle menu is admin-only by default.
- A slightly higher prop allowance growth rate. The server's `sbox_maxprops` limit still applies.
- Access to selected Wiremod/Starfall tools and VIP chat formatting.
- A short team-change cooldown in one team-change path; the `/job` command has its own cooldown.

VIP does not grant admin commands or remove every job-specific rule. The old `/vip`, `/donate`, and `/website` links point to Aerolite-era URLs and should be updated or removed before public use.

## Player controls and common commands

- **F1** opens help, **F2** opens the door menu, **F3** opens the vote clicker, and **F4** opens the job menu. These are bound to `gm_showhelp`, `gm_showteam`, `gm_showspare1`, and `gm_showspare2`.
- Chat includes `/w`, `/y`, `/g`, `/pm`, `/radio`, `/me`, `/advert`, `/broadcast`, `//` or `/ooc`, `/write`, `/type`, `/give`, `/moneydrop`, `/dropmoney`, `/title`, `/addowner`, `/removeowner`, and `/cr`.
- `/job <name>` sets a custom RP job name when permitted.
- Admin console commands documented by the in-game help include `rp_own`, `rp_unown`, `rp_addowner`, `rp_removeowner`, `rp_lock`, `rp_unlock`, `rp_tell`, `rp_removeletters`, `rp_arrest`, `rp_unarrest`, `rp_setmoney`, `rp_setsalary`, and `rp_setname`.
- XP administration commands include `rp_setxp`, `rp_addxp`, and `rp_seexp`.
- Superadmins can manage the current map's ATM placements with `rp_atm_savespawns`, `rp_atm_respawnall`, `rp_atm_removeall`, and `rp_atm_removespawns`. Save ATM positions after placing them in a suitable location on each map.

Check permissions and command behavior on a private server before giving staff a command list; this is a legacy codebase and command authorization varies by command.

## Maps and map setup

No map is packaged with the gamemode, and the code does not require `rp_sectorc_beta` to start. The schedule does contain a specific behavior: at 04:00 server local time it changes `rp_sectorc_beta` to itself, which effectively restarts that map. The 03:50 and 03:59 restart announcements run on any map, even though other maps are not changed by that scheduled condition. Edit `gamemode/server/bmschedule.lua` if this schedule is unsuitable.

Door ownership and ATM placement are map-specific. ATMs are loaded from a per-map data file and should be placed and saved by a superadmin. Player spawns depend on valid map spawn entities when custom spawns are enabled. The historic jail-position storage path is incomplete, so verify arrest and jail behavior on the selected map before running public sessions.

## First test run checklist

- Confirm the gamemode loads as `bmrp` and the server reaches the map without Lua errors.
- With devmode `1`, confirm the core database works (or SQLite fallback is active) and that a test player can join without SourceBans. With devmode `0`, confirm both MySQL connections work and SourceBans loads its ban list before joining.
- Join with a client and verify CSS and repository assets download or mount correctly.
- Check F1–F4, job changes, salaries, XP saving, chat, doors, props/FPP, ATM banking, and the modules you plan to enable.
- Verify map spawns, doors, ATM locations, arrest/jail, and the scheduled map behavior.
- Test a normal account and a lowercase `vip` FAdmin group account against the job and perk behavior above.

This is an operator-oriented inventory of the current repository, not a claim that every legacy feature has passed a live server test.
