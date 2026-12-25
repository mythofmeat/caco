Feature: Choosing the sourceport for a WAD
  Most WADs play in one sourceport, and a few need another. caco decides at every launch, going
  from the most particular thing it has been told to the least, so that a WAD set up once is
  always played in what it was set up for.

  Background:
    Given nyan-doom is my default sourceport
    And uzdoom is my ZDoom-family sourceport
    And "Scythe" is in my library, with nothing said about its sourceport

  Rule: A sourceport set for the WAD itself always wins

    Scenario: A WAD with nothing said about it
      When I play "Scythe"
      Then it is played with nyan-doom

    Scenario: A WAD with a sourceport of its own
      Given "Scythe" is set to be played with dsda-doom
      And "Scythe" is also set to need a sourceport like "zdoom"
      When I play "Scythe"
      Then it is played with dsda-doom

    Scenario: A sourceport given as a path
      Given "Scythe" is set to be played with "/opt/nyan-doom/nyan-doom"
      When I play "Scythe"
      Then that very file is started, whatever else on this machine is called nyan-doom
      And it is told everything any other nyan-doom is told

  Rule: A WAD that needs a kind of sourceport is played with one of that kind

    Scenario Outline: Finding a sourceport for a WAD that needs "<kind>"
      Given "Scythe" is set to need a sourceport like "<kind>"
      And <what there is>
      When I play "Scythe"
      Then it is played with <sourceport>

      Examples: The first of these there is
        | kind  | what there is                                                   | sourceport |
        | dsda  | dsda-doom is the one preferred for "dsda" in machine.toml       | dsda-doom  |
        | zdoom | uzdoom is my ZDoom-family sourceport                            | uzdoom     |
        | dsda  | my default sourceport is of that kind already                   | nyan-doom  |
        | woof  | nothing I have chosen is of that kind, though woof is installed | woof       |

    Scenario: Nothing of the kind a WAD needs is on this machine
      Given "Scythe" is set to need a sourceport like "eternity"
      And no sourceport of that kind is installed
      When I play "Scythe"
      Then nothing is launched, least of all with a sourceport of another kind
      And the status bar says that eternity couldn't be launched

  Rule: What caco finds in a WAD's maps is said, and doesn't choose for me

    Scenario: Maps in the format ZDoom-family sourceports use
      Given the maps in "Tower of Glass" are in the UDMF format
      And nothing has been said about its sourceport
      When I play "Tower of Glass"
      Then it is played with nyan-doom, as any other WAD would be
      And its details give its sourceport as "ZDoom family"
