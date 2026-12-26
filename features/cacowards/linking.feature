Feature: Linking Cacowards to WADs in my library
  An entry on the list and a WAD in my library are often the same thing, and caco links the two
  by itself when it can tell. A missing link is easy to see and takes a moment to make, where a
  wrong one can go unnoticed for good, so caco leaves an entry alone when there is any doubt.

  Rule: The strongest evidence there is decides
    From the strongest to the weakest: the file itself, its number on idgames, its thread on
    Doomworld, its page on the Doom Wiki, and its title.

    Scenario Outline: Telling a WAD by its <evidence>
      Given the list has "<entry>", with <what the list says>
      When I import <what I import>
      Then the entry is linked to it

      Examples:
        | evidence         | entry                        | what the list says                        | what I import                                       |
        | file             | Lonesome Road                | the SHA-256 of a WAD, from a file of mine | "Untitled", a zip with that very WAD in it          |
        | idgames number   | TNT: Overcharged             | the number 19951                          | number 19951 from idgames, called "TNT:Overcharged" |
        | Doomworld thread | The Evil Reborn: Resurrected | the thread 152129                         | that thread, called "The Evil Reborn"               |
        | Doom Wiki page   | Doom II Redux                | the page "Suitcase_of_Gor"                | that page, called "Suitcase of Gor"                 |
        | title            | Sunlust                      | that title                                | a file, and call it "Sunlust"                       |

    Scenario: Two WADs that could both be the one
      Given "Sepia" is in my library, from a link
      And "Sepia, fixed" is in my library, from idgames, where its number is 20690
      When a new caco brings an entry for "Sepia", with the number 20690
      Then the entry is linked to "Sepia, fixed"

    Scenario: The right WAD, after a namesake has been linked
      Given "Corruption" is in my library, from a link, and an entry of that name is linked to it
      When I import the "Corruption" that has the entry's number, from idgames
      Then the entry stays linked to the first of them, and changing that is up to me

  Rule: A number, thread or page that disagrees outweighs any weaker evidence that agrees

    Scenario: Two WADs called "Corruption"
      Given the runner-up of 2023 called "Corruption" is number 20790 on idgames
      And another "Corruption", from 2007, is number 14848
      When I import both of them from idgames, in either order
      Then the entry is linked to number 20790
      And number 14848 has won nothing

    Scenario Outline: The same <same>, and different <others>
      One page on the Doom Wiki, or one thread, can be about a whole series, and a WAD's file
      changes with every fix that is made to it.

      Given an entry and a WAD that have the same <same>, and different <others>
      When caco looks for the WAD that the entry belongs to
      Then the entry is <linked or not> to that one

      Examples:
        | same             | others            | linked or not |
        | file             | idgames numbers   | linked        |
        | idgames number   | titles            | linked        |
        | Doomworld thread | idgames numbers   | not linked    |
        | Doom Wiki page   | idgames numbers   | not linked    |
        | title            | idgames numbers   | not linked    |
        | title            | Doomworld threads | not linked    |
        | title            | Doom Wiki pages   | not linked    |
        | title            | files             | linked        |

  Rule: A title is only enough when exactly one WAD has it

    Scenario Outline: A WAD called "<called>"
      Given the list has "<entry>"
      When I import a file, and call it "<called>"
      Then the entry is <linked or not> to it

      Examples:
        | entry                                 | called                               | linked or not |
        | Sunlust                               | SUNLUST                              | linked        |
        | Erkattäññe                            | Erkattanne                           | linked        |
        | Realm of Chaos 2: The Revenge of '96! | Realm of Chaos 2 - The Revenge of 96 | linked        |
        | Lonesome Road                         | Lonesome Road Chapter 1              | not linked    |

    Scenario: Two WADs with an entry's name, and nothing to choose between them
      Given two WADs called "Crusader" are in my library, each from a link
      When a new caco brings an entry called "Crusader"
      Then the entry isn't linked to either, and it is for me to say which

  Rule: It makes no difference which of the two is there first

    Scenario: The list catches up with my library
      Given "Lonesome Road" is in my library, from its Doomworld thread, and is In Progress
      And the list that came with my caco ends before 2025
      When a new caco brings the entries of 2025
      Then the entry of "Lonesome Road" is linked to it, and is In Progress from the start

    Scenario: A WAD whose number is only known later
      Given I imported "TNT:Overcharged" when idgames couldn't say what its number was
      And the entry of "TNT: Overcharged", number 19951, is linked to nothing
      When caco finds out that the WAD is number 19951
      Then the entry is linked to it

    Scenario: One WAD with two awards
      Given "The Meadow at Dusk" was an honorable mention in 2025, and got a Doom MOMA award too
      When I import it from idgames
      Then both of its entries are linked to it
      And its details show "2025 Honorable Mention" and "2025 Doom moma"

  Rule: An entry I have linked by hand stays linked to that WAD, for as long as there is one

    Scenario: Linking an entry by hand
      Given "LR Chapter 1" is in my library, from a link
      When I choose it for "Lonesome Road", with "Link to a WAD in Your Library…" in its menu
      Then the entry has the status of "LR Chapter 1"
      And neither an import, a restart nor an update to the list links it to anything else

    Scenario Outline: A WAD linked <by whom>, and since <what happened to it>
      Given the entry of "Lonesome Road" was linked <by whom> to a WAD I added from a link
      And that WAD has since been <what happened to it>
      When I import "Lonesome Road" from its Doomworld thread, in the Import view
      Then the entry is linked to <which>

      Examples:
        | by whom | what happened to it | which                                        |
        | by hand | moved to the Trash  | the one in the Trash, in case it is restored |
        | by hand | deleted for good    | the one I just imported                      |
        | by caco | moved to the Trash  | the one I just imported                      |

  Rule: An entry I have unlinked isn't linked again by a restart, or by importing another WAD

    Scenario: Unlinking an entry
      Given "Sunlust" is in my library, from idgames, and caco has linked its entry to it
      When I choose "Unlink" in the entry's menu
      Then the entry is like any other that isn't in my library
      And neither a restart nor importing some other WAD links it again

    Scenario: Importing an entry that I unlinked
      Given "Sunlust" is in my library, from idgames, and I have unlinked its entry
      When I press "Import" on the entry
      Then the status bar says "Already in your library, as Sunlust."
      And the entry is linked to "Sunlust" again

  Rule: A WAD in the Trash has won nothing

    Scenario: Deleting a WAD that has an award
      Given "Sunlust" is Completed, and its entry in 2015 is linked to it
      When I delete "Sunlust"
      Then the entry has no status, and 2015 has one less Completed
      And both are as they were once "Sunlust" is restored
