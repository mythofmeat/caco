Feature: Recording a demo
  A demo is a recording of a run, made by the sourceport, that plays back exactly as it was
  played. Record Demo starts a new game on a map and at a skill picked beforehand. caco keeps
  what comes of it in the WAD's folder, with a note of how it was made, and says which maps it
  finished where that can be known.

  Background:
    Given nyan-doom is my default sourceport
    And "Scythe" is in my library, set to the IWAD "doom2"
    And the file of "Scythe" is on this machine
    And "Scythe" has the complevel 2

  Rule: I pick the map and the skill, from the maps caco knows of

    Scenario: The maps to pick from
      Given caco has read these maps in "Scythe":
        | map     | what it is                |
        | MAP02   | one on the way to the end |
        | MAP31   | a secret one              |
        | MAP01   | one on the way to the end |
        | TESTMAP | one that nothing leads to |
      When I press R with "Scythe" selected
      Then the "Record Demo" dialog lists MAP01, MAP02 and MAP31, in that order
      And it says that MAP31 is secret

    Scenario Outline: What is picked when it opens, <when>
      A demo counts for the map it starts on, however many it goes on to finish.

      Given caco has read the maps MAP01 to MAP32 in "Scythe"
      And I have recorded <demos>
      When I open Record Demo for "Scythe"
      Then its button says "<button>"

      Examples:
        | when                      | demos                                                                | button              |
        | with nothing recorded yet | nothing                                                              | Record MAP01 at UV  |
        | with some maps done       | a demo of MAP01 and then one of MAP02 at HMP, each finishing its map | Record MAP03 at HMP |

    Scenario Outline: Before caco has read a WAD's maps, when I have <played>
      Given caco hasn't read the maps in "Scythe" yet
      And I have <played>
      When I open Record Demo for "Scythe"
      Then it offers <what>

      Examples:
        | played                 | what                                                        |
        | played MAP01 and MAP03 | those two maps, saying that they are the ones I have played |
        | never played it        | no maps, only a new game from wherever one starts           |

  Rule: What can't be recorded is refused before anything is launched

    Scenario Outline: Asking to record with <sourceport>
      Given "Scythe" is set to be played with <sourceport>
      When I press R with "Scythe" selected
      Then <what happens>
      And its menu <has it> "Record Demo"

      Examples:
        | sourceport  | what happens                                                     | has it |
        | nyan-doom   | the "Record Demo" dialog opens                                   | has    |
        | uzdoom      | the "Record Demo" dialog opens                                   | has    |
        | helion      | the status bar warns "caco can't record demos with helion."      | has no |
        | my-own-doom | the status bar warns "caco can't record demos with my-own-doom." | has no |

    Scenario: A map the sourceport can't be sent to
      nyan-doom is sent to a map by its number, so only to one that has one of Doom's own names.

      Given "The Warrens" is in my library, and its maps are BTW01 and BTW02
      When I open Record Demo for "The Warrens"
      Then both maps are listed, and neither can be recorded
      And pointing at one says that nyan-doom can only be sent to maps with Doom's own names

    Scenario: nyan-doom and a WAD with no complevel
      nyan-doom won't record without one, and would say so only once it had opened.

      Given "Work out a WAD's complevel from its file" is off in Settings
      And "Sunlust" is in my library with no complevel
      When I record a demo of "Sunlust"
      Then nothing is launched
      And the status bar says that "Sunlust" has no complevel, and to set one in Edit

  Rule: Where to start and what to record are the last things a sourceport is told

    Scenario: What nyan-doom is given
      When I record a demo of "Scythe" on MAP07 at UV
      Then nyan-doom is given everything it is given to play "Scythe", and then:
        | arguments          | what they are                                |
        | -skill 4           | the skill, from 1 to 5                       |
        | -warp 7            | the map                                      |
        | -record (the demo) | where to write it, less the .lmp it will add |
      And the status bar says "Recording Scythe…" for as long as it runs

    Scenario Outline: Telling <sourceport> to start on <map> at <skill>
      When I record a demo with <sourceport> on <map> at <skill>
      Then <sourceport> is given "<arguments>" to start it

      Examples:
        | sourceport     | map   | skill | arguments           |
        | nyan-doom      | E1M7  | HMP   | -skill 3 -warp 1 7  |
        | chocolate-doom | E4M1  | HNTR  | -skill 2 -warp 4 1  |
        | uzdoom         | BTW01 | UV    | -skill 4 +map BTW01 |

    Scenario Outline: "<mine>" among my launch arguments is left out
      Sourceports don't agree on which of two to go by, and nyan-doom's "-nm" would win over the
      skill I picked.

      Given "Scythe" has "-fast <mine>" as launch arguments of its own
      When I record a demo of "Scythe" on MAP07 at UV
      Then nyan-doom is given "-fast", and not "<mine>"

      Examples:
        | mine         |
        | -warp 3      |
        | -skill 2     |
        | -episode 2   |
        | +map MAP03   |
        | -record mine |
        | -nm          |

  Rule: A recording is played, and counted, like any other session

    Scenario: What a recording adds to a WAD
      Given "Scythe" is Unplayed
      When I spend 10 minutes recording a demo of "Scythe" on MAP01, and finish the map
      Then "Scythe" is In Progress, with MAP01 among the maps I have finished
      And those 10 minutes count towards its playtime

    Scenario Outline: A question comes first, about <what>
      Given <given>
      When I choose to record "Lonesome Road" on MAP01, and <answer>
      Then nyan-doom records a demo of "Lonesome Road" on MAP01

      Examples:
        | what           | given                                                                       | answer                       |
        | a missing file | the file of "Lonesome Road" is not on this machine, and caco can't fetch it | link the file I am asked for |
        | a changed file | the file of "Lonesome Road" has changed since I last played it              | press "Play Anyway"          |
        | newer saves    | another machine has newer saves for "Lonesome Road"                         | press "Play Anyway"          |

  Rule: caco says what a recording came to, but never guesses

    Scenario Outline: The status bar once nyan-doom closes, after <what>
      Given I am recording a demo of "Scythe" on MAP07
      And <what>
      When nyan-doom closes
      Then the status bar <what it says>

      Examples:
        | what                                             | what it says                                                       |
        | I finished MAP07 and MAP08 in one attempt        | says how long I played, and that the demo finished MAP07 and MAP08 |
        | I started the map again twice                    | says how long I played, and that 3 demos were recorded             |
        | nyan-doom set two of my attempts aside as failed | says that 2 unfinished attempts went to its failed_demos folder    |
        | nyan-doom never wrote a demo                     | warns "Nothing was recorded: the sourceport didn't write a demo."  |

    Scenario Outline: What Record Demo says of MAP07 when <what>
      Starting the map again in nyan-doom ends one demo and begins the next, and nothing it
      leaves behind says which of them got to the exit.

      Given I have finished MAP01 to MAP06 of "Scythe" with nyan-doom
      And I have recorded MAP07 at UV, and <what>
      When I open Record Demo for "Scythe"
      Then MAP07 has <demos>, and under "Finished" it says "<finished>"

      Examples:
        | what                                      | demos   | finished   |
        | my one attempt finished it                | 1 demo  | UV         |
        | I gave up on my one attempt               | 1 demo  | Not yet    |
        | the last of my three attempts finished it | 3 demos | Can't tell |
        | nyan-doom crashed during my one attempt   | 1 demo  | Can't tell |

  Rule: A demo is kept in its WAD's folder, beside a note of how it was made

    Scenario: The files a recording leaves
      When I record a demo of "Scythe" at 09:05:07 on 18 November 2026
      Then "scythe_20261118_090507.lmp" is in the "demos" folder in the WAD's folder
      And beside it is a note, "scythe_20261118_090507.lmp.toml"
      And the note names the sourceport, IWAD, complevel and files it was recorded with
      And the config profile and launch arguments
