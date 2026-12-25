Feature: Noticing that a WAD is finished
  A WAD becomes Completed by itself once I have finished every map on the way to its end. caco works
  out which maps those are from the WAD's file, since a megawad also has secret maps, credits, and
  now and then a map that nobody comes to by playing.

  Background:
    Given nyan-doom is my default sourceport
    And "Scythe" is In Progress, with MAP01 to MAP30 and the secret maps MAP31 and MAP32

  Rule: A WAD is Completed as soon as every map on the way to its end is finished

    Scenario: The last map I had left
      Given I have finished MAP01 to MAP29 of "Scythe", and neither of its secret maps
      When I finish MAP30 and close nyan-doom
      Then "Scythe" is Completed
      And the status bar says that it has been marked as finished

    Scenario: A map I skipped
      Given I have finished every map of "Scythe" from MAP01 to MAP29 but MAP12
      When I finish MAP30 and close nyan-doom
      Then "Scythe" is still In Progress, with "29 of 30 maps, 0 of 2 secret"

    Scenario: The last map, finished after caco was closed
      Given I closed caco while "Scythe" was running, with only MAP30 left to finish
      And I finished MAP30 after that
      When I play "Scythe" from caco again
      Then "Scythe" is Completed

  Rule: Maps lead where a WAD's MAPINFO or UMAPINFO says, and otherwise in Doom's own order

    Scenario Outline: The end of "<WAD>"
      Given "<WAD>" has <maps>
      And I have finished every map on the way to <last>
      When I finish <last>
      Then "<WAD>" is Completed, and not before

      Examples:
        | WAD             | maps                                                                     | last  |
        | Scythe          | nothing that says where its maps lead, so MAP30 is the last              | MAP30 |
        | Triangulum      | a MAPINFO that goes on from MAP30 to MAP33 and MAP34                     | MAP34 |
        | Formless Mother | a UMAPINFO in which MAP04 has only a secret exit, to MAP31, the true end | MAP31 |

    Scenario: A way through that only ZDoom-family sourceports take
      Given "Vertex Relocation" is set to be played with uzdoom
      And its ZMAPINFO goes from MAP17 to MAP19 through MAP18GZ, and its UMAPINFO through MAP18
      When I play it to the end in uzdoom, which never comes to MAP18
      Then "Vertex Relocation" is Completed

    Scenario: A PK3 built round a hub
      Given a PK3 has a hub, and six maps that each lead back to it
      When I finish the hub, and five of the six
      Then the WAD is still In Progress, since every map round a hub is needed

  Rule: Every episode on the menu that has an ending of its own has to be finished

    Scenario: Tiers that can only be chosen from the menu
      Given "Eisberg" is in tiers of three maps, each of them an episode with its own ending
      When I finish the first tier
      Then "Eisberg" is still In Progress, until I have finished them all

    Scenario Outline: A WAD for all of Doom's episodes, with <menu>
      Given a WAD has maps for all four of Doom's own episodes, and <menu>
      When I finish <episodes>
      Then the WAD is <status>

      Examples:
        | menu                                             | episodes                         | status      |
        | no MAPINFO                                       | the first episode                | In Progress |
        | no MAPINFO                                       | all four episodes                | Completed   |
        | a MAPINFO that leaves only E1 and E3 on the menu | the first and the third episodes | Completed   |

    Scenario: Bonus maps on the menu
      Given "After Doom" has MAP37 and MAP39B on its menu, which both lead back into its main route
      When I finish the main route without playing either
      Then "After Doom" is Completed
      And Map Stats lists both as "Bonus"

  Rule: Maps at the end with fewer than two monsters are the credits, and aren't needed
    The monsters are the original games' own, and any that a DEHACKED patch defines.

    Scenario Outline: A last map with <monsters>
      Given the last map of a WAD has <monsters>
      When I finish every map before it
      Then the WAD is <status>

      Examples:
        | monsters          | status      |
        | no monsters       | Completed   |
        | one Imp, for show | Completed   |
        | two Imps          | In Progress |

    Scenario: Monsters that only a patch defines
      Given the last map of "Cybernights" has ten Cyberdemons, which only its DEHACKED patch defines
      When I finish every map before it
      Then "Cybernights" is still In Progress, until I have finished the last one too

  Rule: A map that nothing leads to isn't needed, except round a hub
    A MAP00 is one of these, unless another map or an episode on the menu leads to it.

    Scenario: A tutorial that can only be warped to
      Given "Cybernights" has a tutorial in MAP00, and a new game starts at MAP01
      When I finish every map from MAP01 to the end
      Then "Cybernights" is Completed
      And Map Stats doesn't list MAP00

  Rule: A PK3 inside a zip is no obstacle, and nor are maps with names of their own

    Scenario: A PK3 in a zip, whose only map has a name of its own
      Given "The Warrens: Burrow of the Were" is a ".pk3" in a zip, and its only map is BTW01
      And it is set to be played with uzdoom
      When I finish BTW01 and close uzdoom
      Then "The Warrens: Burrow of the Were" is Completed

  Rule: When caco can't tell which maps are needed, it leaves the status to me

    Scenario: A mod with no maps of its own
      Given a mod has no maps, and is played over "doom2"
      When I finish every map of Doom II with it
      Then the mod is In Progress, until I say that it is Completed
