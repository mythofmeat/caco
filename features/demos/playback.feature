Feature: Playing back a demo
  A demo plays back as it was played only if the sourceport, the IWAD, the complevel and every
  file it loads are the same as when it was recorded, in the same order. caco keeps a note of
  them beside each demo it records, and plays the demo by its note rather than by how the WAD is
  set up now.

  Background:
    Given nyan-doom is my default sourceport
    And "Scythe" is in my library, set to the IWAD "doom2"
    And the file of "Scythe" is on this machine, as "scythe.wad"
    And caco recorded "run.lmp" of "Scythe" at the complevel 9, with the companion "fixes.deh"

  Rule: A demo plays back as it was recorded, however its WAD has been set since

    Scenario Outline: When I have since <changed>
      Given I have since <changed>
      When I play back "run.lmp"
      Then nyan-doom plays it over "doom2.wad" at the complevel 9, with "fixes.deh"
      And <instead> is not used
      And nothing is asked

      Examples:
        | changed                                     | instead        |
        | set the complevel of "Scythe" to 11         | complevel 11   |
        | set "Scythe" to be played with uzdoom       | uzdoom         |
        | set the IWAD of "Scythe" to "plutonia"      | "plutonia.wad" |
        | added the companion "music.wad" to "Scythe" | "music.wad"    |
        | given "Scythe" the launch arguments "-fast" | "-fast"        |

    Scenario: Two builds of the sourceport are here
      Given caco has built nyan-doom v1.2.1, which recorded "run.lmp", and then v1.3.0 beside it
      When I play back "run.lmp"
      Then it is played by v1.2.1

    Scenario: The WAD's file has only been zipped up
      Given the file of "Scythe" is now "scythe.zip", holding the same "scythe.wad"
      When I play back "run.lmp"
      Then nyan-doom plays it with "scythe.wad"
      And nothing is asked

  Rule: What caco can tell isn't as it was recorded is said before anything is launched

    Scenario Outline: On this machine there is <difference>
      Given <what is different>
      When I play back "run.lmp"
      Then nothing is launched
      And the "Not As Recorded" dialog says "<message>"

      Examples:
        | difference                 | what is different                                                              | message                                                                  |
        | a newer build of nyan-doom | caco has built nyan-doom v1.3.0 in place of the v1.2.1 that recorded "run.lmp" | It was recorded with nyan-doom v1.2.1, and the nyan-doom here is v1.3.0. |
        | no nyan-doom at all        | nyan-doom isn't on this machine, and "Scythe" is set to be played with uzdoom  | nyan-doom isn't on this machine, so uzdoom would play it.                |
        | another file for its IWAD  | "doom2.wad" is not the file it was when "run.lmp" was recorded                 | The IWAD doom2 is a different file from the one it was recorded with.    |
        | another version of its WAD | the file of "Scythe" has been replaced by a newer version of the WAD           | The WAD's file has changed since it was recorded.                        |
        | no copy of its companion   | caco's copy of "fixes.deh" has been deleted                                    | The companion file fixes.deh isn't here, so it would be left out.        |

    Scenario: Playing it anyway
      Given caco's copy of "fixes.deh" has been deleted
      When I play back "run.lmp", and press "Play Anyway" in the "Not As Recorded" dialog
      Then nyan-doom plays it without "fixes.deh", and otherwise as it was recorded

  Rule: A demo with no note plays by what its WAD is set to now

    Scenario: A demo from somewhere else
      Given I have added "sc01-uv.lmp", which caco didn't record, to the demos of "Scythe"
      And "Scythe" has the complevel 2, and "-nomusic -warp 3" as launch arguments of its own
      When I play back "sc01-uv.lmp"
      Then nyan-doom plays it at the complevel 2, with "-nomusic" but not "-warp 3"
      And nothing is asked

    Scenario: A note that names a program caco doesn't know
      A note can have come from anywhere, and it says what gets run.

      Given the note beside "run.lmp" says that it was recorded with "/bin/sh"
      When I play back "run.lmp"
      Then nyan-doom plays it as if it had no note

  Rule: Watching a demo is not playing its WAD

    Scenario: What watching leaves behind
      Given "Sunlust" is in my library, Unplayed, with a demo of it that finishes MAP01
      When I watch that demo to the end
      Then "Sunlust" is still Unplayed, with no sessions, no playtime and no maps finished

    Scenario Outline: How it ended, when <how>
      Given the status bar says "Watching a demo of Scythe…" while "run.lmp" plays
      When <how>
      Then the status bar <what it says>

      Examples:
        | how                                | what it says                                                       |
        | I close nyan-doom after 95 seconds | says "Played back run.lmp for 1m 35s."                             |
        | nyan-doom stops with exit code 1   | warns "The sourceport crashed playing run.lmp back (exit code 1)." |

  Rule: A demo needs its WAD's file, just as playing does

    Scenario: Watching a demo of a WAD that has to be fetched
      Given the file of "Sunlust" is not on this machine, and caco can fetch it
      When I play back a demo of "Sunlust"
      Then the status bar says "Downloading Sunlust…" until the file has arrived
      And the demo plays without my pressing anything else

    Scenario: Watching a demo of a WAD that can't be fetched
      Given the file of "Lonesome Road" is not on this machine, and caco can't fetch it
      When I play back a demo of "Lonesome Road"
      Then nothing is launched, and no dialog opens
      And the status bar says to link its file from Play first
