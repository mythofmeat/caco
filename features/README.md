# What caco does, in Gherkin

These files say what caco does as seen from outside it: what you do, and what you then see on
the screen, on disk, on the command line a sourceport is started with, or in what is sent to a
server. How it does it is in `CLAUDE.md`, and how it should look and read is in `docs/ui.md`.

Nothing runs them. There are no step definitions, and `cargo test` is what checks the behaviour
they describe. A change to what caco does is a change to a scenario here too.

## Reading them

- **"I"** is the person using caco, and **caco** is the program.
- **Double quotes** are around names, and around words exactly as caco shows them. Single quotes
  are around something typed, such as a filter.
- **A `Rule` is what always holds**, and its scenarios are examples of it.

The same few WADs turn up throughout. *Scythe* and *Sunlust* are on idgames, so caco can fetch
them again. *Lonesome Road* and *My House* are only on a Doomworld thread, so it can't.

| Word | Means |
|---|---|
| sourceport | A Doom engine, such as nyan-doom or uzdoom. Never a "port" |
| IWAD | One of the original games' own files, such as `doom2.wad` |
| can fetch, can't fetch | Whether caco can get a WAD's file again by itself, which it can from idgames or a mirror. The filter calls these `automatic` and `manual` |
| lost | Not on this machine, and caco can't fetch it |
| session | One run of a sourceport, from when it starts to when it is closed |
| playthrough | One go at a WAD. It begins with the first map finished or with "Start New Playthrough", and ends when the WAD is finished or started over |
| companion file | A patch, a music WAD or anything else that is loaded along with a WAD |
| mirror | A store of WAD files of your own, which caco keeps an index on |
| copy of idgames | The archive itself, on a disk or a server of your own |
| data directory | What is worth keeping, and is carried from one machine to another |
| cache | What can be downloaded or made again, for as long as where it came from still has it |
| idgames itself | The site that answers questions about the archive, doomworld.com. On some days it turns every program away |
| public mirror | One of the archive's own copies, which anyone can download from |
| index of idgames | caco's own list of everything on the archive, kept on this machine |

## Adding to them

- One behaviour to a scenario, in a few short steps, under a `Rule` that it is an example of.
- Say what can be seen, and not how it is done. A reason worth knowing goes under the `Feature`
  or the `Rule`.
- Use the words in the table above, and what caco shows exactly as it shows it.

This says whether a file is valid Gherkin, and lays it out like the others:

```bash
npx @cucumber/gherkin-utils format features/app/dialogs.feature < /dev/null
```

## What is where

**The app itself**, in `app/`

- [data-locations](app/data-locations.feature): Where caco keeps things
- [dialogs](app/dialogs.feature): Dialogs
- [navigation](app/navigation.feature): Getting around caco
- [notifications](app/notifications.feature): Being told what happened
- [settings](app/settings.feature): Settings
- [starting](app/starting.feature): Starting and closing caco

**The library**, in `library/`

- [browsing](library/browsing.feature): Browsing the library
- [collections](library/collections.feature): Collections
- [deleting](library/deleting.feature): Deleting a WAD, and the Trash
- [details](library/details.feature): What caco knows about a WAD
- [editing](library/editing.feature): Editing what caco knows about a WAD
- [queries](library/queries.feature): Filtering the library with a query
- [statistics](library/statistics.feature): Stats

**Adding WADs**, in `importing/`

- [blocked-sites](importing/blocked-sites.feature): Sites that only let a browser in
- [doom-wiki](importing/doom-wiki.feature): Finding and importing WADs from the Doom Wiki
- [doomworld-threads](importing/doomworld-threads.feature): Importing a thread from the Doomworld forums
- [duplicates](importing/duplicates.feature): Importing a WAD that is in the library already
- [enrichment](importing/enrichment.feature): Filling in what is missing
- [idgames-index](importing/idgames-index.feature): The index of idgames
- [idgames](importing/idgames.feature): Finding and importing WADs from idgames
- [links-and-files](importing/links-and-files.feature): Importing from a link or a file

**Playing**, in `playing/`

- [choosing-a-sourceport](playing/choosing-a-sourceport.feature): Choosing the sourceport for a WAD
- [companions](playing/companions.feature): Companion files
- [finishing-a-wad](playing/finishing-a-wad.feature): Noticing that a WAD is finished
- [iwads](playing/iwads.feature): IWADs, the original games' files
- [launching](playing/launching.feature): Launching a WAD
- [map-stats](playing/map-stats.feature): Keeping stats for each map
- [playthroughs](playing/playthroughs.feature): Going at a WAD more than once
- [profiles](playing/profiles.feature): Sourceport config profiles
- [saves](playing/saves.feature): A WAD's save games
- [sessions](playing/sessions.feature): Remembering every session
- [what-a-wad-needs](playing/what-a-wad-needs.feature): Working out what a WAD needs

**Demos**, in `demos/`

- [managing](demos/managing.feature): A WAD's demos
- [playback](demos/playback.feature): Playing back a demo
- [recording](demos/recording.feature): Recording a demo
- [sharing](demos/sharing.feature): Sharing demos

**WADs' files**, in `files/`

- [cleaning-up](files/cleaning-up.feature): Cleaning up after finished WADs
- [downloads-cache](files/downloads-cache.feature): The WAD files on this machine
- [fetching](files/fetching.feature): Fetching a WAD's file
- [get-in-browser](files/get-in-browser.feature): Getting a WAD through my browser
- [missing-files](files/missing-files.feature): A WAD's file that isn't where it was
- [what-a-file-is](files/what-a-file-is.feature): Knowing what a WAD's file is
- [where-files-go](files/where-files-go.feature): Where a WAD's file goes
- [zips](files/zips.feature): A WAD that comes in a zip

**Mirrors**, in `mirrors/`

- [copy-of-idgames](mirrors/copy-of-idgames.feature): A copy of idgames
- [index-format](mirrors/index-format.feature): The files on a mirror
- [setting-up](mirrors/setting-up.feature): Setting up a mirror
- [tokens](mirrors/tokens.feature): Passwords and tokens for mirrors
- [uploading](mirrors/uploading.feature): Putting files on a mirror
- [what-a-mirror-holds](mirrors/what-a-mirror-holds.feature): What a mirror holds

**The Cacowards**, in `cacowards/`

- [browsing](cacowards/browsing.feature): Going through the Cacowards
- [dataset](cacowards/dataset.feature): The list of Cacowards
- [linking](cacowards/linking.feature): Linking Cacowards to WADs in my library

**Building sourceports**, in `sourceports/`

- [building](sourceports/building.feature): Building a sourceport from its source code
- [recipes](sourceports/recipes.feature): Recipes for building sourceports
- [versions-and-updates](sourceports/versions-and-updates.feature): Versions of a sourceport, and updates to it

**Several machines**, in `several-machines/`

- [conflicting-edits](several-machines/conflicting-edits.feature): Changes made on two machines at once
- [log-files](several-machines/log-files.feature): The log files that machines share
- [newer-saves](several-machines/newer-saves.feature): Being told that another machine has newer saves
- [sharing-a-library](several-machines/sharing-a-library.feature): Sharing one library between machines
- [sync-tool](several-machines/sync-tool.feature): When caco syncs, and what it says about it
