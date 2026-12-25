Feature: Sharing demos
  A demo is no use to somebody else without knowing what to play it with. Exporting puts demos in
  a zip, each with a text that says what it needs and how to play it back, and the WAD's own
  files along with them only if they are asked for.

  Background:
    Given nyan-doom is my default sourceport
    And "Scythe" is in my library, from idgames, set to the IWAD "doom2"
    And the file of "Scythe" is on this machine, as "scythe.wad"
    And caco recorded "run.lmp" of "Scythe" at the complevel 9, with the companion "fixes.deh"

  Rule: Every demo goes with a text of what it needs

    Scenario Outline: Exporting <which>
      Given "Scythe" also has "sc01-uv.lmp", a demo from somewhere else
      When I export <which> from the Demos tab of its Saves & Demos dialog
      Then caco offers to save it as "<name>"
      And the zip holds <files>

      Examples:
        | which          | name             | files                                                         |
        | only "run.lmp" | run.zip          | run.lmp, run.txt and run.lmp.toml, which is caco's note of it |
        | both demos     | scythe-demos.zip | those three, and sc01-uv.lmp with a sc01-uv.txt of its own    |

    Scenario: What the text says of a demo caco recorded
      When I export "run.lmp"
      Then "run.txt" says which map and skill it starts on, how long it is, and the day it was made
      And which build of nyan-doom made it, at which complevel and over which IWAD
      And where "Scythe" can be downloaded, and which other files were loaded with it
      And that this command plays it back:
        """
        nyan-doom -iwad doom2.wad -complevel 9 -deh fixes.deh -file scythe.wad -playdemo run.lmp
        """

    Scenario Outline: What the text says of a demo made by <sourceport>
      dsda-doom writes into a demo the command it was started with. Doom itself writes nothing of
      the kind.

      Given "Scythe" has "sc01-uv.lmp", a demo somebody else made with <sourceport>
      When I export it
      Then "sc01-uv.txt" says what the demo says about itself
      And as for how to play it back, it gives <command>

      Examples:
        | sourceport        | command                                                       |
        | dsda-doom         | the command dsda-doom was given, with "-playdemo sc01-uv.lmp" |
        | the original Doom | nothing                                                       |

  Rule: The WAD's files only go along when I say so

    Scenario: Exporting with the WAD's files
      When I export "run.lmp" with "With the WAD's files" ticked
      Then the zip holds "scythe.wad" and "fixes.deh" as well
      And the dialog says "Exported 1 demo and the WAD's files to run.zip."

    Scenario: The WAD's companions have changed since it was recorded
      Given the companion of "Scythe" is now "music.wad", and no longer "fixes.deh"
      And caco still has its copy of "fixes.deh"
      When I export "run.lmp" with the WAD's files
      Then the zip holds "fixes.deh", and not "music.wad"

    Scenario: A file it was recorded with has gone
      Given caco's copy of "fixes.deh" has been deleted
      When I export "run.lmp" with the WAD's files
      Then caco says before it starts that "fixes.deh" can't go with them
      And afterwards that "fixes.deh" isn't in the zip

  Rule: An IWAD or an id24 resource that a demo was recorded with is never exported

    Scenario Outline: A demo recorded with "<file>"
      Those are id Software's to give, so the text names them for whoever gets the zip to find.

      Given "run.lmp" was recorded with "<file>"
      When I export it with the WAD's files
      Then the zip does not hold "<file>"
      But "run.txt" names it, and the command there loads it

      Examples:
        | file        |
        | doom2.wad   |
        | id24res.wad |

  Rule: An export is whole, or there isn't one

    Scenario: The disk fills up partway through
      When I export "run.lmp" to a disk that fills up while caco is writing the zip
      Then no zip is left there, not even part of one
      And the dialog says that it couldn't be exported
