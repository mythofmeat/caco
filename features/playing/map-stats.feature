Feature: Keeping stats for each map
  Kills, items, secrets and times, map by map, and above all which maps I have finished, which is
  how caco knows how far through a WAD I am. Each kind of sourceport says so in a way of its own,
  and some don't say it at all.

  Background:
    Given nyan-doom is my default sourceport
    And "Scythe" is in my library
    And the file of "Scythe" is on this machine

  Rule: What I finish counts for the WAD I was playing, wherever the sourceport writes it down

    Scenario Outline: Finishing a map in <sourceport>
      nyan-doom and dsda-doom keep stats by themselves. The others have to be asked: helion with
      "-levelstat", and ZDoom-family sourceports with "+logfile" and a small mod of caco's, which
      it loads along with the WAD.

      Given "Scythe" is set to be played with <sourceport>
      When I play "Scythe" and finish MAP01
      Then MAP01 is finished, with my kills, items, secrets and time from <where>

      Examples:
        | sourceport | where                                  |
        | nyan-doom  | "stats.txt" in the WAD's folder        |
        | dsda-doom  | "stats.txt" in the WAD's folder        |
        | uzdoom     | the log it left in the WAD's folder    |
        | gzdoom     | the log it left in the WAD's folder    |
        | helion     | "levelstat.txt" in helion's own folder |

    Scenario: One levelstat.txt for everything helion plays
      Given "Scythe" and "Sunlust" are both set to be played with helion
      And I have finished MAP01 of "Scythe" in it
      When I play "Sunlust" and finish nothing
      Then no map of "Sunlust" is finished

  Rule: A map keeps the best of its sessions in a playthrough, whichever sourceport they were in

    Scenario: Fast one time, thorough the next
      Given "Scythe" is set to be played with uzdoom
      And I have finished MAP01 in 1:30, with 50 of its 100 kills
      When I play "Scythe" and finish MAP01 in 2:10, with all 100
      Then Map Stats has "1:30" and "100/100" for MAP01

    Scenario: Changing sourceport partway through a WAD
      Given I have finished MAP01 to MAP05 of "Scythe" with nyan-doom
      When I play "Scythe" with uzdoom instead, and finish MAP06
      Then all six maps are finished

  Rule: When uzdoom doesn't say which maps I finished, caco goes by my latest save
    A save lists the maps that were finished before it was made. The same goes for gzdoom, and for
    every other ZDoom-family sourceport.

    Scenario Outline: uzdoom leaves no log, and I <saved or not>
      Given "Scythe" is running in uzdoom
      And since I started it I have finished MAP03, and <saved or not>
      When uzdoom closes without having written its log
      Then the status bar warns "<warning>"

      Examples:
        | saved or not   | warning                                                                                        |
        | saved on MAP04 | uzdoom didn't say which maps you finished, so caco went by your latest save and counted MAP03. |
        | haven't saved  | uzdoom didn't say which maps you finished, so any from this session may not be counted.        |

    Scenario: Maps finished in uzdoom after caco was closed
      Given I closed caco while "Scythe" was running in uzdoom
      And after that I finished MAP01 and MAP02, and saved on MAP03
      When I play "Scythe" with uzdoom from caco again, for 25 minutes
      Then MAP01 and MAP02 are counted as finished, but not in this session
      And the status bar says "Played for 25m 0s. Counted MAP01 and MAP02 from your saves."

    Scenario: Saves from the playthrough before
      Given "Scythe" is set to be played with uzdoom
      And I have started a new playthrough, with the saves from the last one still in its folder
      When I play "Scythe"
      Then nothing is counted from those saves

  Rule: A session is kept even when nothing says what was finished in it

    Scenario Outline: Finishing a map in <sourceport>, which keeps no stats
      Given "Scythe" is Unplayed, and set to be played with <sourceport>
      When I play "Scythe" and finish MAP01
      Then the session is timed like any other, and has no maps
      And "Scythe" is still Unplayed

      Examples:
        | sourceport     |
        | chocolate-doom |
        | crispy-doom    |
        | eternity       |

    Scenario Outline: Finishing a map with "<setting>" off
      Given "<setting>" is off in Settings
      And "Scythe" is Unplayed
      When I play "Scythe" and finish MAP01
      Then the session is timed like any other, and has no maps
      And "Scythe" is still Unplayed

      Examples:
        | setting                                                        |
        | Track per-map stats automatically                              |
        | Keep each WAD's saves, stats and config in a folder of its own |

  Rule: Once I have finished a map, Map Stats lists every map caco knows there is to finish

    Scenario: A WAD I am partway through
      Given "Scythe" has 30 maps on the way to its end, and 2 secret ones
      And I have finished the first 10
      When I open Map Stats for "Scythe"
      Then it lists MAP01 to MAP32 in order, each as "Required" or "Secret"
      And the 10 I have finished have their skill, time, kills, items and secrets
      And it says "Required maps: 10 of 30" and "Secret: 0 of 2"

    Scenario: A WAD whose file has never been here
      caco finds out which maps there are from the file.

      Given I have finished 3 maps of "Lonesome Road" on another machine
      And the file of "Lonesome Road" has never been on this one
      When I open Map Stats for "Lonesome Road"
      Then it lists only those 3 maps, and says that caco hasn't worked out the rest
      And the details of "Lonesome Road" don't say how far through it I am

  Rule: Map stats go out and come in as the file a sourceport writes

    Scenario: Exporting map stats
      Given I have finished 10 maps of "Scythe"
      When I export its stats from Map Stats
      Then what I get is a "stats.txt" in the format nyan-doom writes

    Scenario: Importing the stats of an old finish
      Given Map Stats has a finish of "Scythe" from 2019, with "No map stats"
      When I import the "stats.txt" I kept from then into it
      Then that finish has the skill, time, kills, items and secrets of each map in the file
      And "Current playthrough" is as it was

    Scenario: Importing a file that isn't map stats
      When I import "scythe.txt" in Map Stats
      Then Map Stats says that it doesn't recognise the file's format
      And nothing about "Scythe" changes
