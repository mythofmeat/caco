Feature: Launching a WAD
  Playing is one key. caco finds the WAD's file, works out what it needs, and starts the
  sourceport with all of it, so that nothing has to be typed on a command line. Each WAD's saves
  go in a folder of its own, unless I turn that off.

  Background:
    Given nyan-doom is my default sourceport
    And "Scythe" is in my library, set to the IWAD "doom2"
    And the file of "Scythe" is on this machine, as "scythe.wad"

  Rule: One press plays a WAD, unless caco needs something from me first

    Scenario Outline: Playing the selected WAD with <how>
      Given "Scythe" is selected
      When I use <how>
      Then nyan-doom starts with "scythe.wad" loaded over "doom2.wad"
      And the status bar says "Playing Scythe…" for as long as it runs

      Examples:
        | how                       |
        | the Enter key             |
        | the P key                 |
        | "Play" in the WAD's menu  |
        | "Play" beside the library |

    Scenario: The file isn't here, but caco can fetch it
      Given the file of "Sunlust" is not on this machine
      And "Sunlust" is on idgames
      When I play "Sunlust"
      Then the status bar says "Downloading Sunlust…" until the file has arrived
      And "Sunlust" is launched without my pressing anything else

    Scenario: The file isn't here, and caco can't fetch it
      Given the file of "Lonesome Road" is not on this machine
      And "Lonesome Road" is neither on idgames nor on one of my mirrors
      When I play "Lonesome Road"
      Then nothing is launched
      And the "WAD Unavailable" dialog opens

    Scenario: One thing runs at a time
      Given "Sunlust" is running
      When I play "Scythe"
      Then nothing else is launched
      And the status bar warns "Sunlust is still running. Close it first."

  Rule: A launch that can't happen says why

    Scenario: There is no sourceport to launch with
      Given no sourceport is set for "Scythe" or in Settings
      When I play "Scythe"
      Then the status bar says that caco couldn't find a sourceport on this machine
      And it offers "Open Settings"

    Scenario: The sourceport isn't where the settings say
      Given my default sourceport is "nyan-dom", which this machine doesn't have
      When I play "Scythe"
      Then the status bar says that the launch failed, and names "nyan-dom"
      And no session is recorded

  Rule: A sourceport is given everything in one fixed order

    Scenario: A WAD with everything set
      Given the launch arguments for every sourceport are "-nomusic"
      And the launch arguments for nyan-doom are "-geometry 1920x1200"
      And "Scythe" has the complevel 9, and "-fast" as launch arguments of its own
      And "Scythe" has the companion files "fixes.deh" and "music.wad"
      When I play "Scythe"
      Then nyan-doom is started with these arguments, in this order:
        | arguments              | what they are                                       |
        | -iwad doom2.wad        | the IWAD                                            |
        | -nomusic               | what every sourceport is given                      |
        | -geometry 1920x1200    | what this sourceport is given                       |
        | -complevel 9           | the WAD's complevel                                 |
        | -fast                  | what this WAD is given                              |
        | -config default.cfg    | the WAD's config profile, or else the default one   |
        | -data (the folder)     | the WAD's own folder                                |
        | -save (a folder in it) | where its saves go                                  |
        | -deh fixes.deh         | patches                                             |
        | -file music.wad        | the other companion files, then                     |
        | scythe.wad             | the WAD itself, last, so that it has the final word |

    Scenario: Launch arguments for one sourceport are only for that one
      Given the launch arguments for Nyan-Doom are "-geometry 1920x1200"
      And "Sunlust" is set to be played with uzdoom
      When I play "Scythe" and then "Sunlust"
      Then nyan-doom is given "-geometry 1920x1200", however its name was capitalised
      And uzdoom is not

    Scenario: A complevel among the launch arguments in Settings
      Given the launch arguments for every sourceport are "-complevel 2"
      And "Scythe" has the complevel 9
      When I play "Scythe"
      Then nyan-doom is given "-complevel 2", and no other complevel

  Rule: Each sourceport is told things in its own way

    Scenario Outline: What <sourceport> is told about a WAD
      "-data" is the WAD's folder, "-save" or "-savedir" where its saves go, "-complevel" its
      complevel, "-config" its config profile, and "-deh" or "-file" how it takes a patch.

      Given "Scythe" is set to be played with <sourceport>
      And "Scythe" has the complevel 9 and the companion file "fixes.deh"
      When I play "Scythe"
      Then <sourceport> is given <flags>
      And none of the others

      Examples:
        | sourceport     | flags                                   |
        | nyan-doom      | -data, -save, -complevel, -config, -deh |
        | dsda-doom      | -data, -save, -complevel, -config, -deh |
        | woof           | -data, -save, -complevel, -deh          |
        | uzdoom         | -savedir, -config, -file for the patch  |
        | gzdoom         | -savedir, -config, -file for the patch  |
        | chocolate-doom | -savedir, -deh                          |
        | crispy-doom    | -savedir, -deh                          |
        | eternity       | -savedir, -deh                          |
        | helion         | -savedir, -config, -deh                 |

    Scenario: What uzdoom needs to keep map stats
      nyan-doom and dsda-doom keep them by themselves, and helion if it is given "-levelstat".

      Given "Scythe" is set to be played with uzdoom
      When I play "Scythe"
      Then uzdoom is started in the WAD's own folder
      And "caco_stats_reporter.pk3", a small mod of caco's, is loaded just before the WAD
      And the last thing it is given is "+logfile caco_stats"

    Scenario: A sourceport caco has never heard of still plays
      Given "Scythe" is set to be played with "my-own-doom", which caco knows nothing about
      When I play "Scythe"
      Then my-own-doom starts with "scythe.wad" loaded over "doom2.wad"
      And it is given nothing about folders, saves, complevels or profiles

  Rule: Each WAD keeps its saves and its stats to itself

    Scenario: A WAD's folder is there before the sourceport needs it
      Given "Scythe" has never been played
      When I play "Scythe"
      Then a folder named for "Scythe" is made among the WADs' data
      And nyan-doom is told to keep its stats and its saves for "Scythe" in it

    Scenario: A WAD that is given another title keeps its folder
      Given I have saves for "Scythe"
      And I have since retitled it "Scythe (2003)"
      When I play "Scythe (2003)"
      Then nyan-doom is given the folder those saves are in

    Scenario: Leaving a sourceport to look after its own files
      Given "Keep each WAD's saves, stats and config in a folder of its own" is off in Settings
      When I play "Scythe"
      Then nyan-doom is told nothing about where to keep its data or its saves
      But it is still told which config profile to use

  Rule: A sourceport is never handed a zip that only wraps a WAD

    Scenario: A WAD kept as the zip it came in
      Given the file of "Sunlust" is "sunlust.zip", holding "sunlust.wad" and "sunlust.txt"
      When I play "Sunlust"
      Then nyan-doom is given "sunlust.wad", unpacked from the zip
      And "sunlust.zip" stays as it was
