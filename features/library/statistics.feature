Feature: Stats
  The library as a whole: how much I have played, what I have finished and when, how far through
  the Cacowards I am, and what I play with. It is there to be read, and most of its numbers are
  also a way to the WADs they count.

  Rule: A number means the same here as in the rest of caco
    All but one: the Sessions dialog also lists a session under five minutes if a map was finished
    in it, and the sessions here leave it out.

    Scenario: The numbers along the top
      Given my library has 40 WADs, of which 10 are Completed and 3 are In Progress
      And I have played for 120 hours, in 95 sessions
      When I go to the Stats view
      Then the numbers along the top are:
        | Playtime  | 120h 0m | 95 sessions         |
        | WADs      |      40 | 3 in progress       |
        | Completed |      10 | 25% of your library |
      And "Cacowards completed" adds up what the Cacowards view says of every year

    Scenario: A WAD I finished before I had caco
      Given "Scythe" is Unplayed, and has no sessions
      When I set "Scythe" to Completed
      Then "Completed" is one more, and so is this month in "Finished by month"
      And "Playtime" is what it was

    Scenario: A WAD I have finished twice
      Given "Scythe" is the only WAD I have finished, and I have finished it twice
      When I go to the Stats view
      Then "Completed" is 1
      And "Finished by month" says "2 in all, counting playing one again"

  Rule: What is in the Trash isn't counted, and neither is the time of a quick look

    Scenario: A WAD in the Trash
      Given "Scythe" is Completed, and I have played it for 5 hours
      When I delete "Scythe"
      Then neither the WAD, its 5 hours nor its finish are in any of the numbers
      And they all are again once it is restored

    Scenario: Four minutes of a WAD
      When I play "Scythe" for 4 minutes, and finish MAP01
      Then there are no more sessions and no more playtime than there were

  Rule: The charts go from the first month in which anything happened to the last

    Scenario: Months in which nothing happened
      Given all I have done is play "Scythe" in December 2025, and finish it in March 2026
      When I go to the Stats view in June 2026
      Then both charts go from December 2025 to March 2026
      And January and February are in them, and are empty

    Scenario: A long history
      Given I have played something every month for five years
      When I go to the Stats view
      Then the charts show the last 24 months of it
      And the numbers along the top are about all five years

    Scenario: Pointing at a month
      Given I played "Scythe" and "Sunlust" in March 2026, for 3h 10m in 4 sessions altogether
      When I point at that month in "Playtime by month"
      Then it says "March 2026: 3h 10m, in 4 sessions of 2 WADs"

  Rule: Sourceports, IWADs and authors are listed by what comes to the most, five of each at most

    Scenario Outline: One thing by two names under "<list>"
      Given <two names>
      When I go to the Stats view
      Then "<list>" has one line for the two of them, "<line>"

      Examples:
        | list        | two names                                                         | line      |
        | Sourceports | I have played with "/usr/bin/nyan-doom", and with one caco built  | nyan-doom |
        | IWADs       | "Scythe" is set to the IWAD "doom2", and "Sunlust" to "DOOM2.WAD" | doom2     |

    Scenario: More than five of something
      Given I have played WADs by seven authors
      When I go to the Stats view
      Then "Most played authors" has the five I have played the longest, the longest first

    Scenario: WADs by nobody in particular
      Given what I have played most are a WAD with no author, and one by "Various"
      When I go to the Stats view
      Then neither has a line under "Most played authors"

  Rule: A status, a year or an author leads to what it counts

    Scenario Outline: Pressing "<line>" under "<list>"
      Given the library was filtered by something else when I last looked at it
      When I press "<line>" under "<list>" in the Stats view
      Then <what I see>

      Examples:
        | list                | line      | what I see                                                                           |
        | Your library        | Completed | the library shows every Completed WAD, and no other                                  |
        | Cacowards by year   |      2015 | the Cacowards view opens, on 2015                                                    |
        | Most played authors | Erik Alm  | the library is filtered by 'author:"Erik Alm"', and by any status button that was on |

  Rule: Where there is nothing to count yet, it says so

    Scenario: Stats of an empty library
      Given there is nothing in my library
      When I go to the Stats view
      Then the charts say "Nothing played yet." and "Nothing finished yet."
      And "Completed" is 0, "of nothing, so far"
      And "Most played authors" says "Nothing yet."
