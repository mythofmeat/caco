Feature: Going through the Cacowards
  Doomworld has given out the Cacowards every year since 2004. The Cacowards view has all of
  them, a year at a time: what won, what I have finished and what is left, with a button on each
  that gets it one step closer to being played.

  Rule: One year is shown at a time, and every year says how far I am through it

    Scenario: Opening the view
      Given the latest Cacowards on the list are those of 2025
      When I go to the Cacowards view for the first time since caco started
      Then 2025 is shown, below a row of every year there is, newest first
      And each year in the row says how far I am through it, such as "7/17"

  Rule: Only the winners, runners-up, honorable mentions and Mordeth award count towards a year
    A year gives other awards as well, and what they go to is often a deathmatch map or a mod,
    which has no ending to reach.

    Scenario: What 2015 gave
      When I look at 2015 in the Cacowards view
      Then its entries are under these headings, in this order:
        | heading             | and where          |
        | WINNERS             | at the top         |
        | RUNNERS-UP          | at the top         |
        | MORDETH AWARD       | at the top         |
        | FANDOOM             | under Other awards |
        | GAMEPLAY MOD AWARDS | under Other awards |
        | MOCKAWARD           | under Other awards |
        | MULTIPLAYER AWARDS  | under Other awards |
      And there is no heading for honorable mentions, since that year had none

    Scenario: How far I am through 2015
      Given 2015 gave 10 winners, 6 runners-up, a Mordeth award and 9 other awards
      And I have completed one winner, every runner-up, and a multiplayer WAD that won nothing else
      When I look at 2015 in the Cacowards view
      Then the year says "7 of 17 completed (41%)"
      And the runners-up say "6 of 6 completed" and "✓ SWEPT"

  Rule: An entry says how far I am with it, and offers what gets it closer to being played

    Scenario Outline: "<entry>", when <situation>
      Given <situation>
      When I look at "<entry>" in the Cacowards view
      Then it shows <what>

      Examples:
        | entry         | situation                                                 | what                                         |
        | Sunlust       | it isn't in my library, and is on idgames                 | "Import", and no status                      |
        | Lonesome Road | it isn't in my library, and is only on a Doomworld thread | "Get" with "Import" beside it, and no status |
        | Sunlust       | its WAD is Unplayed, and caco can fetch the file          | "Unplayed" and "Play"                        |
        | My House      | its WAD is In Progress, and its file is lost              | "In Progress" and "Get"                      |
        | My House      | its WAD is Completed, and its file is lost                | "Completed" and "Play"                       |

    Scenario: Asking for the same import twice
      Given I have pressed "Import" on "Sunlust", and that isn't done yet
      When I double-click the entry
      Then it is still imported only once
      And in the meantime there is no button on it to press

  Rule: An entry is imported from the best source it names that answers

    Scenario Outline: Importing "Blues Brothers 2025" when <who answers>
      Given its entry names idgames, a Doomworld thread and a Doom Wiki page
      And <who answers>
      When I press "Import" on it
      Then it is imported from <source>

      Examples:
        | who answers                                | source               |
        | caco can look it up on idgames             | idgames              |
        | idgames doesn't answer, and Doomworld does | its Doomworld thread |
        | only the Doom Wiki answers                 | the Doom Wiki        |

    Scenario: Importing an entry when nobody answers
      Given the entry of "Blues Brothers 2025" names idgames, a Doomworld thread and a wiki page
      And none of the three answers
      When I press "Import" on it
      Then nothing is added to my library
      And the status bar says that the import failed, and what went wrong with idgames

    Scenario: A thread that is called something else
      Given the Doomworld thread of "Lonesome Road" has another title, by somebody else
      When I press "Import" on "Lonesome Road"
      Then the WAD is called "Lonesome Road", by "Thomas Seifert (tourniquet)", as the entry is
      And the entry offers "Get" next, since its file is still to come

  Rule: What no sourceport caco launches can run is shown, and doesn't count

    Scenario: An entry that nothing here can run
      Given "Doom 64 Ascension" is one of 57 entries that would count towards 2023
      And the list says that it is unsupported
      When I look at 2023 in the Cacowards view
      Then "Doom 64 Ascension" says "Unsupported"
      And the year is out of 56

    Scenario: Saying that an entry can be played after all
      Given the list says that "Doom 64 Ascension" is unsupported
      When I choose "Mark as Supported" in its menu
      Then it counts towards 2023 like any other
      And it still does the next time caco starts

  Rule: What is done with can be hidden, and only that

    Scenario: Hiding what is finished
      Given "My House" is Completed and "Corruption" is Abandoned, and both are from 2023
      And "Doom 64 Ascension" is unsupported
      When I press "Hide Finished"
      Then neither "My House" nor "Doom 64 Ascension" is shown
      But "Corruption" is, and so is everything else that isn't in my library
      And 2023 says the same about how far I am through it as before
      And they are still hidden the next time caco starts

  Rule: A year can be gone through from the keyboard

    Scenario Outline: Pressing <key> at <year>
      Given the list goes from 2004 to 2025, and <year> is shown
      When I press <key>
      Then <shown> is shown

      Examples:
        | year | key | shown                                  |
        | 2015 | →   |                                   2014 |
        | 2015 | L   |                                   2014 |
        | 2015 | ←   |                                   2016 |
        | 2015 | H   |                                   2016 |
        | 2004 | →   | 2004, since there is nothing before it |
        | 2025 | ←   | 2025, since there is nothing after it  |

    Scenario: From one entry to the next
      Given 2015 is shown, and nothing in it is selected
      When I press ↓ twice, and then Enter
      Then the second entry is selected
      And what its button says is done, as it is when I double-click an entry

  Rule: The view keeps its own layout

    Scenario: Posters in place of a list
      Given both the library and the Cacowards view are lists
      When I press "Grid" in the Cacowards view
      Then each entry is a poster, with a picture from the WAD or the Doom Wiki if there is one
      And the library is still a list
      And the Cacowards view still has posters the next time caco starts
