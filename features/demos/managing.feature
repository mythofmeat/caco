Feature: A WAD's demos
  Every demo of a WAD is in the "demos" folder in its folder, whether caco recorded it or it came
  from somewhere else. The Demos tab of Saves & Demos lists them with what each one says about
  itself, and is where they are renamed, deleted, added and played back.

  Background:
    Given "Scythe" is in my library, set to the IWAD "doom2"

  Rule: The list says what is known about a demo, and nothing more

    Scenario: Demos made in different ways
      A demo says some things about itself, whatever made it: a sourceport of dsda-doom's family
      adds which it was, and uzdoom leaves out how long it is. caco's note beside a demo it
      recorded says the rest, and when.

      Given "Scythe" has these demos:
        | demo      | how it was made                                       |
        | mine.lmp  | recorded by caco with nyan-doom v1.2.1                |
        | dsda.lmp  | recorded somewhere else with dsda-doom 0.29.4         |
        | old.lmp   | an old one from an archive, made by the original Doom |
        | zdoom.lmp | recorded somewhere else with uzdoom                   |
      When I open the Demos tab of its Saves & Demos dialog
      Then it lists them so, with a dash for what isn't known:
        | demo      | map   | skill | length | sourceport       | recorded              |
        | mine.lmp  | MAP12 | HMP   | 20s    | nyan-doom v1.2.1 | when caco recorded it |
        | dsda.lmp  | MAP07 | UV    | 1m 35s | dsda-doom 0.29.4 |                       |
        | old.lmp   | MAP07 | UV    | 1m 35s |                  |                       |
        | zdoom.lmp | MAP01 | NM    |        |                  |                       |

    Scenario Outline: A demo that starts on episode 1, map 7, in <wad>
      A demo numbers its map the same way for Doom and for Doom 2, so which of the two is
      meant depends on the WAD: on its maps, or on its IWAD until caco has read those.

      Given <wad> has a demo that starts on episode 1, map 7
      When I open its Demos tab
      Then the demo is said to start on <map>

      Examples:
        | wad                                             | map   |
        | "Scythe", whose maps are MAP01 to MAP32         | MAP07 |
        | "Double Impact", whose maps are E1M1 to E1M9    | E1M7  |
        | a WAD set to "doom" whose maps caco hasn't read | E1M7  |

    Scenario: How a demo from somewhere else was made
      Given "Scythe" has a demo recorded somewhere else with dsda-doom
      When I rest the pointer on it in the list
      Then it says which format the demo is in
      And what dsda-doom was started with, down to its files and complevel

  Rule: A demo and its note go everywhere together

    Scenario: Renaming a demo
      Given caco recorded "run.lmp" of "Scythe"
      When I rename it 'uv speed'
      Then it is called "uv speed.lmp", and its note "uv speed.lmp.toml"
      And it still plays back as it was recorded

    Scenario Outline: A name a demo can't have: <why>
      Given "Scythe" has the demos "run.lmp" and "speed.lmp"
      When I rename "run.lmp" '<name>'
      Then it is still called "run.lmp"
      And I am asked again, with '<name>' still typed

      Examples:
        | why                     | name   |
        | another demo has it     | speed  |
        | it is in another folder | ../run |

    Scenario: Deleting a demo
      Given caco recorded "run.lmp" of "Scythe"
      When I delete it, and confirm the question "Delete run.lmp?"
      Then neither it nor its note is in the WAD's folder any more

  Rule: A demo from somewhere else can be added to a WAD

    Scenario Outline: Adding "<file>", which is <what>
      Given "Scythe" already has a demo called "run.lmp"
      When I add "~/Downloads/<file>", which is <what>, to its demos
      Then <what happens>
      And "~/Downloads/<file>" stays where it was

      Examples:
        | file        | what                      | what happens                     |
        | sc01-uv.lmp | a demo                    | a copy is added as "sc01-uv.lmp" |
        | run.lmp     | another demo              | a copy is added as "run-2.lmp"   |
        | sc01-uv.dem | a demo, whatever its name | a copy is added as "sc01-uv.lmp" |
        | notes.txt   | not a demo                | nothing is added                 |

    Scenario: A demo that caco exported
      Given "run.lmp" and "run.lmp.toml" are in my Downloads folder, from an export of caco's
      When I add "run.lmp" to the demos of "Scythe"
      Then "run.lmp.toml" is added along with it
      And the demo plays back as it was recorded

    Scenario: Showing a WAD's demos in the file manager
      Given "Scythe" has no demos yet
      When I press "Open Folder" on its Demos tab
      Then its "demos" folder is made, and opened in my file manager

  Rule: A session leads to the demos it recorded

    Scenario Outline: A session that recorded <how many>
      Given a session of "Scythe" recorded <how many>
      When I look at its sessions
      Then that session has "<button>", which <what it does>

      Examples:
        | how many    | button    | what it does                 |
        | one demo    | Play Demo | plays it back                |
        | three demos | 3 Demos   | lists them, to pick one from |

    Scenario: A session under five minutes long that recorded a demo
      Sessions that short are only listed otherwise if a map was finished in them.

      Given a session of 40 seconds recorded "run.lmp" of "Scythe", since renamed "short.lmp"
      When I look at the sessions of "Scythe"
      Then that session is listed, with "Play Demo"

  Rule: Cleaning up after a finished WAD leaves its demos, unless I say otherwise

    Scenario: Cleaning up after a finished WAD
      Given "Scythe" is Completed, and has saves and demos
      When I clean everything the Storage tool offers for "Scythe"
      Then its saves are gone
      And its demos and the notes beside them are still there
