Feature: The index of idgames
  Only one site, doomworld.com, answers questions about what is on idgames, and on some days it
  turns every program away. So caco keeps an index of its own, which can be built from nothing but
  what the archive's public mirrors give to anyone: a listing of every file, and the text file
  beside each upload. Searching and importing then go on whether idgames itself answers or not.

  Background:
    Given "Update the idgames index every (days)" is 1 in Settings

  Rule: A complete index needs nobody else

    Scenario Outline: Offline, I can <do this>
      Given the index of idgames is complete
      And this machine is offline
      When I <do this>
      Then <this happens>

      Examples:
        | do this                       | this happens                                               |
        | search idgames for 'sunlust'  | "Sunlust" is in the results                                |
        | press "Newest"                | the newest uploads in the index are listed                 |
        | import "Sunlust" from idgames | "Sunlust" is in my library, with what the index knew of it |

  Rule: A search asks idgames itself only while the index is incomplete

    Scenario Outline: Searching when the index <is this far along>
      Given the index of idgames <is this far along>, and isn't being added to just now
      When I search idgames for 'sunlust'
      Then the results are <what is found>, with no upload in them twice
      And the line above the search box says "<line>"

      Examples:
        | is this far along | what is found                                          | line                                                                                        |
        | is half built     | what the index finds, and whatever idgames itself adds | 21384 uploads here, 9000 not read yet, listing of 2026-11-03. Searches ask idgames as well. |
        | is complete       | what the index finds, without idgames being asked      | Searching 21384 uploads here, listing of 2026-11-03.                                        |

    Scenario: There is no index, and none is being made
      Given there is no index of idgames yet
      And I have set "Update the idgames index every (days)" to 0 in Settings
      When I search idgames for 'sunlust'
      Then the results are what idgames itself finds
      And the line above the search box says "No local index yet, so searches ask idgames itself."

    Scenario: The index is half built, and idgames itself can't be asked
      Given the index of idgames is half built
      And idgames itself can't be asked
      When I search idgames for 'sunlust'
      Then the results are what the index finds
      And a warning above them says that the index is still being built, and what went wrong

  Rule: Building the index asks no more of anyone than it has to

    Scenario: The first time caco runs
      Given there is no index of idgames yet
      When caco starts
      Then it builds one while I get on with something else, by reading in this order:
        | what                                                  | from            | how often                   |
        | the listing of every file on the archive              | a public mirror | once                        |
        | what is in each folder, with ids and ratings          | idgames itself  | at most one folder a second |
        | the text files of uploads that idgames can't describe | a public mirror | at most four a second       |
      And an upload can be found by its file name as soon as the listing has been read

    Scenario: A day when idgames itself turns caco away
      Given there is no index of idgames yet
      And idgames itself answers with a challenge that only a browser can pass
      When caco starts
      Then idgames itself is asked once, and not again for the rest of that update
      And the text file of every upload is read from a public mirror instead
      And the index ends up with everything but ids and ratings, and nothing is said about it

    Scenario: A day with three new uploads
      Given the index of idgames is complete, with ids and ratings
      When it is brought up to date from a listing with three more uploads in it
      Then idgames itself is asked about those three
      And it is asked for new ratings in at most five folders, last asked about over 30 days ago
      And it is asked about nothing else

  Rule: The index is brought up to date as often as I choose, or whenever I ask

    Scenario Outline: <event> <time> after the last listing, with the setting at <days>
      Given I have set "Update the idgames index every (days)" to <days> in Settings
      And the index is complete, with ids and ratings, and its listing was asked for <time> ago
      When <event>
      Then <who is asked>

      Examples:
        | event            | time    | days | who is asked                               |
        | caco starts      | 3 hours |    1 | nobody is asked about idgames              |
        | caco starts      | a day   |    1 | a public mirror is asked for a new listing |
        | caco starts      | a day   |    7 | nobody is asked about idgames              |
        | caco starts      | a year  |    0 | nobody is asked about idgames              |
        | I press "Update" | 3 hours |    0 | a public mirror is asked for a new listing |

  Rule: An update can be cut short, and loses nothing that it has read

    Scenario Outline: Halfway through an update, I <cut it short>
      Given the Import view says "Reading text files off a mirror: 4200 of 21384..."
      When I <cut it short>
      Then what has been read so far stays in the index
      And the next time caco starts, it goes on with the rest

      Examples:
        | cut it short |
        | press "Stop" |
        | close caco   |

  Rule: A public mirror that is no help is passed over for the next one

    Scenario Outline: The public mirror I have chosen <is no help>
      Given the "idgames mirror" in Settings <is no help>
      When a new listing is asked for
      Then the next public mirror is asked for its listing

      Examples:
        | is no help                                    |
        | can't be reached                              |
        | has no listing                                |
        | turns caco away with a challenge              |
        | has a listing that is more than two weeks old |
        | lists less than half of what is in the index  |

    Scenario: A copy of idgames comes before any public mirror
      Given I have a copy of idgames, with a listing in it from this week
      When the index is brought up to date
      Then the listing and the text files are read from my copy
      And no public mirror is asked for anything that is in it

  Rule: The index follows what becomes of an upload

    Scenario: An upload that has been replaced
      Given "utakata.zip" has been replaced on the archive
      And idgames itself still describes the file that was there before
      When the index is brought up to date
      Then "utakata.zip" is described by the text file that came with the new one
      And it is among the newest uploads, going by the day it was replaced

    Scenario Outline: Importing an upload new to the index, when idgames itself <answers or not>
      Given all that the index knows of "sunlust.zip" is where it is on the archive
      And idgames itself <answers or not>
      When I import it
      Then it is in my library as "<title>", with <id>
      And caco can fetch its file

      Examples:
        | answers or not | title   | id                   |
        | can be asked   | Sunlust | the idgames ID 18168 |
        | can't be asked | sunlust | no idgames ID yet    |

    Scenario: The id turns up later
      Given "Sunlust" is in my library, from idgames, with no idgames ID
      When the index has been brought up to date, and has its id, which is 18168
      Then "Sunlust" has the idgames ID 18168
      And a Cacoward that was waiting for that id is linked to it

  Rule: An index that can't be used is built again

    Scenario Outline: An index that <is no use>
      Given the index of idgames <is no use>
      When caco starts
      Then it is built again, as it was the first time
      And my library is as it was

      Examples:
        | is no use                                          |
        | has been deleted                                   |
        | is so damaged that it can't be opened              |
        | was made by a caco that laid it out in another way |

  Rule: An update that I set off says how it went, and the one when caco starts is a quiet one

    Scenario Outline: After I press "Update", <what happens>
      Given I have pressed "Update" in the Import view
      When <what happens>
      Then the status bar <what it says>

      Examples:
        | what happens                          | what it says                                               |
        | it finds 3 new uploads and 1 replaced | says "idgames index updated: 3 new, 1 changed, 0 gone."    |
        | it finds nothing new                  | says "idgames has nothing new."                            |
        | I press "Stop"                        | says "Stopped updating the idgames index."                 |
        | no public mirror can be reached       | warns "Could not read a new idgames listing", and says why |

    Scenario: An update that nobody asked for goes wrong
      Given no public mirror can be reached
      When caco starts, and a new listing is due
      Then the status bar says nothing about it
      And the Import view says "Could not read a new listing.", and why
      And searching goes on with what the index already has
      And a listing is asked for again the next time caco starts, however soon that is
