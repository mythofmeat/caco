Feature: Remembering every session
  A session is one run of a sourceport. caco keeps one each time I play: when it began, how long it
  lasted, which maps I finished in it and how it ended. How long a WAD has been played, and when it
  was last played, are worked out from them.

  Background:
    Given nyan-doom is my default sourceport
    And "Scythe" is in my library
    And the file of "Scythe" is on this machine

  Rule: Every time I play a WAD from caco, a session is kept of it
    It is timed from when the sourceport opens to when it closes, and a download that had to come
    first isn't counted.

    Scenario: What is kept about a session
      Given I have finished MAP01 and MAP02 of "Scythe"
      When I play "Scythe" for 40 minutes, and finish MAP03 and MAP04
      Then the Sessions dialog lists it first, with the date and the time it began
      And it lasted "40m 0s", in "nyan-doom", and ended "OK"
      And its maps are "MAP03, MAP04", without the two I had finished before

    Scenario Outline: The status bar after <length>
      When I play "Scythe" for <length> and close it
      Then the status bar says "Played for <shown>"

      Examples:
        | length                           | shown  |
        | 45 seconds                       | 45s    |
        | 25 minutes                       | 25m 0s |
        | 1 hour, 5 minutes and 30 seconds | 1h 5m  |

    Scenario: A map I had finished before
      Given I finished MAP01 of "Scythe" in an earlier session
      When I play "Scythe" and finish MAP01 again
      Then MAP01 is among the maps of both sessions

  Rule: A quick look isn't counted as playing
    Under five minutes is mostly a look at the first map, or a setting being tried out.

    Scenario: Four minutes in which nothing was finished
      Given I have played "Scythe" for 3 hours in 2 sessions, the last of them 3 days ago
      When I play "Scythe" for 4 minutes without finishing a map
      Then the Sessions dialog still lists only those 2
      And the details of "Scythe" still say "3h 0m, 2 sessions", last played "3d ago"

    Scenario: Two minutes in which a map was finished
      When I play "Scythe" for 2 minutes, and finish MAP01
      Then the Sessions dialog lists that session, with MAP01 as its map
      But those 2 minutes aren't in the time I have played it

  Rule: A sourceport that quits with an error has crashed, and what it wrote down first still counts

    Scenario: A crash partway through a WAD
      Given "Scythe" is running in uzdoom, and I have finished MAP05 since I started it
      When uzdoom quits with the exit code 1
      Then the status bar warns "Sourceport crashed (exit code 1)"
      And the Sessions dialog has the session as "Crash (1)", with MAP05 as its map

    Scenario: A crash after the last map
      Given "Scythe" is running in uzdoom, and I have just finished the only map I had left
      When uzdoom quits with the exit code 1
      Then the status bar warns of the crash, and says nothing about the WAD being finished
      And "Scythe" is Completed all the same

  Rule: Closing caco doesn't stop a game that is running

    Scenario: Closing caco in the middle of a game
      Given "Scythe" is running
      When I close caco
      Then caco closes without asking me anything
      And nyan-doom goes on running

  Rule: What I finish in nyan-doom while caco isn't there is picked up at the next launch
    How long I played for isn't, since it is caco that times a session.

    Scenario: A map finished after caco was closed
      Given I closed caco while "Scythe" was running, and finished MAP03 after that
      When I play "Scythe" from caco again
      Then MAP03 is counted as finished
      And it isn't among the maps of the new session
      And the session I closed caco in is neither in the Sessions dialog nor in the time played

    Scenario: A game that caco didn't start
      Given "Scythe" is Unplayed
      And I have run nyan-doom on the WAD's folder without caco, and finished MAP01
      When I play "Scythe" from caco
      Then "Scythe" is In Progress, with MAP01 finished
      And the run that caco didn't start is not in the Sessions dialog
