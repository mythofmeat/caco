Feature: The list of Cacowards
  caco comes with a list of the Cacowards from 2004 on, as facts: what won what, in which year, and
  where it can be found. Files of my own can correct the list or add to it, and an update to it
  never undoes a link that I have made by hand.

  Rule: The whole list comes with caco, and no site is asked for it

    Scenario: A new library with no network
      Given a library with nothing in it, on a machine that is offline
      When I go to the Cacowards view
      Then every year from 2004 to the latest that this caco came with is there
      And each year has all of its WADs, under what they won

    Scenario: What Doomworld wrote about a year
      The list has none of it, since the write-ups are Doomworld's own.

      Given 2015 is shown in the Cacowards view
      When I press "Write-ups on Doomworld"
      Then Doomworld's page about that year opens in my browser

  Rule: Only what a library can hold is on the list

    Scenario Outline: An award for <what>
      Given Doomworld gave an award in some year to <what>
      When I look for it in the Cacowards view
      Then it <is or isn't> there

      Examples:
        | what                                                      | is or isn't |
        | a deathmatch WAD                                          | is          |
        | a gameplay mod                                            | is          |
        | a game that no sourceport caco launches can run           | is          |
        | somebody, such as the Espi and Creator of the Year        | isn't       |
        | a tool, such as the Codeaward                             | isn't       |
        | something that nobody can download, because it was a joke | isn't       |

  Rule: Files of my own go over the list, matched by key
    They are the ".toml" files in the "cacowards" folder of the data directory, each about one
    year.

    Scenario: What a file of mine looks like
      Given "corrections.toml" is one of my files, and says:
        """
        year = 2025
        page = "https://www.doomworld.com/cacowards/2025/"
        [[entry]]
        key       = "2025-winner-lonesome-road"
        category  = "winner"
        order     = 8
        title     = "Lonesome Road"
        author    = "Thomas Seifert (tourniquet)"
        doomworld = 151858
        doomwiki  = "Lonesome_Road"
        """
      When caco starts
      Then the entry of "Lonesome Road" is exactly what the file says
      And "Write-ups on Doomworld" for 2025 opens the page that it gives

    Scenario: What a file can say about an entry
      When I write an entry in a file of mine
      Then it can have these fields, of which it needs the first four:
        | field     | what it says                                                       |
        | key       | which entry it is, which stays the same whatever else is put right |
        | category  | which award it got, which can be one that caco has never heard of  |
        | order     | where it comes on Doomworld's page                                 |
        | title     | what the WAD is called                                             |
        | author    | who made it                                                        |
        | idgames   | its number on idgames                                              |
        | doomworld | the number of its thread on Doomworld                              |
        | doomwiki  | its page on the Doom Wiki                                          |
        | sha256    | the SHA-256 of its file                                            |
        | supported | false for something that no sourceport caco launches can run       |

    Scenario: Correcting an entry
      Given the list has the author of "Lonesome Road", and its thread on Doomworld
      And a file of mine has an entry with the same key and another title, and says neither
      When caco starts
      Then the entry has the title from my file, and neither an author nor a thread
      And every other entry of 2025 is as it was

    Scenario: Adding an award of my own
      Given a file of mine is about 2003, and has "Scythe" as a winner, with a key of its own
      When caco starts
      Then the Cacowards view has 2003 as well, with "Scythe" in it

    Scenario: The same key in two files of mine
      Given "a.toml" and "b.toml" are both files of mine with an entry for "Lonesome Road"
      When caco starts
      Then the entry is what "b.toml" says, which comes last by name

  Rule: A mistake in a file of mine holds back the whole update
    To carry on without that file would look just like the file not being noticed.

    Scenario Outline: A file of mine with <mistake>
      Given a file of mine has <mistake>
      And I have a new caco, with a longer list than the last
      When caco starts
      Then the status bar warns that the Cacowards weren't updated, and names the file
      And the list is still the one I had before

      Examples:
        | mistake                               |
        | a quote that is never closed          |
        | no year                               |
        | an entry without a title              |
        | an entry with nothing for its key     |
        | an entry with a field called "idgame" |

  Rule: An update leaves alone what I linked by hand, and whether I said an entry counts

    Scenario: An entry whose title is put right
      Given I have linked "Lonesome Road" by hand to a WAD in my library
      When an update gives the entry another title
      Then the entry has the new title, and is still linked to that WAD

    Scenario Outline: An entry that <what became of it>, and is then taken off the list
      Given an entry that <what became of it>
      When an update takes it off the list
      Then it is <gone or not> from the Cacowards view

      Examples:
        | what became of it                                            | gone or not |
        | isn't linked to anything                                     | gone        |
        | caco linked to a WAD                                         | gone        |
        | I linked to a WAD by hand                                    | not gone    |
        | I linked by hand to a WAD that I have since deleted for good | gone        |
        | I marked as supported or unsupported                         | not gone    |

    Scenario Outline: An update says that an entry is <as it says>, and I have <what I did>
      Given I have <what I did> about one of the winners of 2025
      When an update says that it is <as it says>
      Then it <counts or not> towards 2025

      Examples:
        | what I did                 | as it says  | counts or not |
        | said nothing               | supported   | counts        |
        | said nothing               | unsupported | doesn't count |
        | said "Mark as Supported"   | unsupported | counts        |
        | said "Mark as Unsupported" | supported   | doesn't count |
