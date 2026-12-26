Feature: Sourceport config profiles
  A profile is a sourceport's own config file, kept by caco under a name. Most WADs share one, and
  a WAD that wants other keys, another renderer or a bigger HUD can be given a profile of its own
  without disturbing the rest.

  Background:
    Given nyan-doom is my default sourceport
    And "Scythe" and "Sunlust" are in my library

  Rule: A sourceport that takes a config gets the WAD's profile, or else the one called "default"
    caco knows how to hand one to dsda-doom, nyan-doom, helion and ZDoom-family sourceports. The
    others go by their own.

    Scenario Outline: A WAD set to <what it is set to>
      Given "Scythe" is set to <what it is set to>
      When I play "Scythe"
      Then nyan-doom is told to use "<file>" as its config

      Examples:
        | what it is set to       | file                             |
        | no profile              | profiles/nyan-doom/default.cfg   |
        | the profile "speedruns" | profiles/nyan-doom/speedruns.cfg |

    Scenario Outline: The profile "default" of <sourceport>
      Given "Scythe" is set to be played with <sourceport>, and to no profile
      When I play "Scythe"
      Then <sourceport> is told to use "<file>" as its config

      Examples: Each sourceport has profiles of its own
        | sourceport | file                           |
        | dsda-doom  | profiles/dsda-doom/default.cfg |
        | uzdoom     | profiles/uzdoom/default.ini    |
        | helion     | profiles/helion/default.ini    |

    Scenario: A profile that isn't there yet
      Given "Scythe" is set to the profile "speedruns", which has never been made
      When I play "Scythe"
      Then an empty "speedruns" is made first, for nyan-doom to fill in

  Rule: Profiles are made and changed in the Profiles tool

    Scenario: The first one
      Given there are no profiles
      When I create a profile called "speedruns"
      Then "nyan-doom/speedruns" is listed, for my default sourceport, and is empty

    Scenario: One for another sourceport
      Given "uzdoom/default" is selected
      When I create a profile called "software"
      Then "uzdoom/software" is listed

    Scenario: A copy to start from
      Given "nyan-doom/default" is selected
      When I duplicate it as "speedruns"
      Then "nyan-doom/speedruns" says everything "nyan-doom/default" does
      And changing either of them leaves the other as it is

    Scenario: A name that is taken
      Given "nyan-doom/speedruns" is selected
      When I create a profile called "speedruns"
      Then the Profiles tool says that there already is one
      And "nyan-doom/speedruns" is as it was

    Scenario: Changing what is in one
      Given "nyan-doom/speedruns" is selected
      When I type into its contents
      Then it says "(not saved)", and offers "Save" and "Revert"
      And the file changes only when I press "Save"

  Rule: Deleting a profile says which WADs are set to it

    Scenario: A profile that WADs are set to
      Given "Scythe" and "Sunlust" are both set to the profile "speedruns"
      When I press "Delete" with "nyan-doom/speedruns" selected
      Then I am asked "Delete nyan-doom/speedruns?"
      And the question says that 2 WADs are still using it, and which
