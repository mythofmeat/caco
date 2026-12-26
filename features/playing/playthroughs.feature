Feature: Going at a WAD more than once
  A playthrough is one go at a WAD, and caco counts how many of them got to the end. Playing on
  after finishing a WAD, coming back to one I had abandoned and starting over are three different
  things, and only the last begins again from nothing.

  Background:
    Given nyan-doom is my default sourceport
    And "Scythe" is in my library
    And the file of "Scythe" is on this machine

  Rule: A playthrough begins with the first map I finish, or when I say so, and not with a launch

    Scenario: The first map I finish
      Given "Scythe" is Unplayed
      When I play "Scythe" and finish MAP01
      Then "Scythe" is In Progress

    Scenario Outline: Only looking at a WAD that is <status>
      Given "Scythe" is <status>
      When I play "Scythe" and close it without finishing a map
      Then "Scythe" is still <status>

      Examples:
        | status    |
        | Unplayed  |
        | Abandoned |
        | Completed |

  Rule: Each time a WAD becomes Completed counts as one more finish, whoever says so

    Scenario Outline: Finishing a WAD again, by <how>
      Given "Scythe" is In Progress, and I have finished it once before
      When <what I do>
      Then "Scythe" is Completed, and has been finished twice
      And Map Stats has the new finish, with today's date and the map stats I had got to

      Examples:
        | how        | what I do                                 |
        | playing it | I finish the last map that I had left     |
        | saying so  | I set the status of "Scythe" to Completed |

    Scenario: A WAD I finished without caco
      Given "Scythe" is Unplayed
      When I set the status of "Scythe" to Completed
      Then "Scythe" has been finished once

    Scenario: Playing on after the end
      Given "Scythe" is Completed, and I have finished it once
      When I play "Scythe" and finish MAP31
      Then "Scythe" is still Completed, and has still been finished once
      And the session is kept like any other

  Rule: Starting over puts the last playthrough aside, and deletes nothing

    Scenario Outline: Whether a WAD that is <status> can be started over
      Given "Scythe" is <status>
      When I open its menu
      Then "Start New Playthrough" <is it there>

      Examples:
        | status      | is it there  |
        | Unplayed    | is not in it |
        | In Progress | is not in it |
        | Completed   | is in it     |
        | Abandoned   | is in it     |

    Scenario: Starting a finished WAD over
      Given "Scythe" is Completed, and I have finished it once
      When I start a new playthrough of "Scythe"
      Then "Scythe" is In Progress, with none of its maps finished
      And it has still been finished once, with the map stats of that time
      And my saves are still in the WAD's folder
      And the "stats.txt" of the last playthrough is still there too, as "stats.txt.archived"

  Rule: Abandoning a WAD doesn't end the playthrough, and starting it over does

    Scenario: Coming back to an abandoned WAD
      Given "Scythe" is Abandoned, with 12 of its maps finished
      When I play "Scythe" and finish one more
      Then "Scythe" is In Progress, with 13 of its maps finished

    Scenario: Starting an abandoned WAD over
      Given "Scythe" is Abandoned, with 12 of its maps finished
      When I start a new playthrough of "Scythe"
      Then "Scythe" is In Progress, with none of its maps finished
      And the go that I abandoned isn't counted as a finish

  Rule: I can put the finishes in Map Stats right, and that leaves the status alone

    Scenario: Adding a finish from before I had caco
      Given "Scythe" is Unplayed
      When I add a completion to "Scythe" in Map Stats, dated '2009-03-14', with the note 'co-op'
      Then Map Stats lists it with that date and that note
      And "Scythe" has been finished once, and is still Unplayed

    Scenario: A finish with the wrong date
      Given "Scythe" is Completed, and I have finished it once
      When I edit that completion in Map Stats, and give it the date '2009-03-14'
      Then Map Stats lists it with that date, and with the map stats it had
      And "Scythe" has still been finished once

    Scenario: Deleting a finish
      Given "Scythe" is Completed, and I have finished it twice
      When I delete one of the two completions in Map Stats
      Then "Scythe" has been finished once, and is still Completed
