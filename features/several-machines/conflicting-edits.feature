Feature: Changes made on two machines at once
  Both machines can change the library before either has heard from the other, and nobody is asked
  to settle it. Every machine comes to the same answer from the same logs, whatever order they
  arrive in, and it keeps as much of what was done on each as it can.

  Background:
    Given "Sunlust" is in my library on both my desktop and my laptop
    And the two last synced yesterday

  Rule: The later change to one thing wins, and changes to different things are all kept
    Later goes by the clocks of the two machines. But a change made after hearing of another one
    counts as later than it, however wrong either clock is.

    Scenario Outline: The <detail> changed on both machines
      Given today I set its <detail> to <first> on the desktop, and later to <second> on the laptop
      When both machines have synced
      Then both have <second> as its <detail>

      Examples:
        | detail | first           | second                      |
        | title  | "Sunlust (RC1)" | "Sunlust (2015)"            |
        | rating | 3 stars         | 5 stars                     |
        | status | Abandoned       | In Progress                 |
        | notes  | "Too hard."     | "Try MAP09 without saving." |

    Scenario: Something different is changed on each
      Given today I gave it 5 stars on the desktop
      And I wrote notes about it on the laptop, and tagged it "slaughter"
      When both machines have synced
      Then it has the rating, the notes and the tag on both

    Scenario Outline: Taken away on one machine, and left alone on the other
      Given yesterday both machines had <something>
      And today I have <taken it away> on the desktop
      When both machines have synced
      Then the same has happened on the laptop, and nothing has come back on the desktop

      Examples:
        | something                               | taken it away    |
        | notes about "Sunlust"                   | cleared them     |
        | the tag "slaughter" on "Sunlust"        | removed it       |
        | "fixes.deh" as a companion of "Sunlust" | removed it       |
        | "Sunlust" linked to its Cacoward        | unlinked the two |
        | the collection "To play"                | deleted it       |

    Scenario: A machine whose clock is a day fast
      Given the laptop's clock is a day fast
      And I gave "Sunlust" 2 stars on the laptop, which the desktop has since heard about
      And I have then given it 5 stars on the desktop
      When both machines have synced
      Then it has 5 stars on both

  Rule: Importing a WAD again elsewhere doesn't undo its title, its rating or its notes

    Scenario: Imported again on a machine that hadn't heard of it
      Given I imported "Scythe" from idgames on the desktop, retitled it and gave it 4 stars
      And I later imported it from idgames on the laptop, which hadn't heard about any of that
      When both machines have synced
      Then both have one "Scythe", with the title I gave it and its 4 stars

  Rule: Finished maps add up, until I start over

    Scenario: Different maps finished on each machine
      Given today I finished MAP01 and MAP02 on the desktop, and MAP03 on the laptop
      When both machines have synced
      Then Map Stats shows all three as finished on both

    Scenario Outline: The best <figure> on one map, from two machines
      Given my best <figure> on MAP01 is <desktop> on the desktop, and <laptop> on the laptop
      When both machines have synced
      Then Map Stats says <both> for MAP01 on both

      Examples:
        | figure       | desktop   | laptop     | both       |
        | time         | 1:58      | 2:31       | 1:58       |
        | skill        | HMP       | UV         | UV         |
        | kill count   | 96 of 120 | 120 of 120 | 120 of 120 |
        | secret count | 3 of 4    | 1 of 4     | 3 of 4     |

    Scenario: The last map is finished on the other machine
      Given every map of "Sunlust" but the last is finished on the desktop
      And the laptop has heard about them
      When I finish the last one on the laptop
      Then "Sunlust" is Completed there
      And on the desktop too, once both machines have synced

    Scenario: Starting over on one machine
      Given "Sunlust" is Completed, and has stats and saves on both machines
      And today I pressed "Start New Playthrough" on the desktop
      When both machines have synced
      Then no map is finished in the current playthrough on either
      And the laptop's own stats file has been put aside, as "stats.txt.archived"
      And the saves on the laptop are all still there

    Scenario: A map from before the new start that turns up after it
      Given "Sunlust" is Completed on both
      And today I finished MAP05 again on the laptop, which the desktop didn't hear about
      And I have since started a new playthrough on the desktop
      When both machines have synced
      Then MAP05 is not finished in the current playthrough on either

  Rule: What is in the Trash can come back, and what is deleted for good can't

    Scenario: Played on one machine after it was deleted on the other
      Given today I deleted "Sunlust" on the desktop
      And I played it on the laptop, which hadn't heard
      When both machines have synced
      Then it is in the Trash on both
      And the session from the laptop is there if I restore it

    Scenario Outline: Used on one machine after it was deleted for good on the other
      Given today I deleted "Sunlust" on the desktop, and emptied the Trash
      And I have <used> it on the laptop, which hadn't heard
      When both machines have synced
      Then it is in neither library, nor in the Trash of either
      And nothing has been deleted from the laptop's disk

      Examples:
        | used                                  |
        | played                                |
        | finished                              |
        | rated, tagged and written notes about |

    Scenario: Imported by a machine that hadn't heard it was deleted for good
      Given today I imported "Scythe" from idgames on the desktop, and then deleted it for good
      And I imported it from idgames on the laptop too, which had heard of neither
      When both machines have synced
      Then "Scythe" is in neither library

    Scenario: Imported again, once both have heard it was deleted for good
      Given "Sunlust" was deleted for good on the desktop, and both machines know
      And I have imported it again on the laptop
      When both machines have synced
      Then both have "Sunlust", as a new WAD with none of its old sessions

  Rule: Every finish counts

    Scenario: Finished on both machines
      Given today I finished "Sunlust" on the desktop, and later on the laptop as well
      When both machines have synced
      Then it is Completed on both
      And its details say "Twice" for how often it was finished
