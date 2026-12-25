Feature: Filling in what is missing
  A WAD only comes with what its source says about it, which for a file is next to nothing. caco
  looks for the rest as it imports each one, on the Doom Wiki. The Enrich tool goes over WADs that
  are in the library already, to find out what they need to be played.

  Rule: What I import is looked up on the Doom Wiki by its title

    Scenario: A file, with nothing but a title
      Given I have added "doom2.wad" to the IWADs tool
      When I import "Sunlust" from a file, and type nothing but its title
      Then it has the author, the year and the description on its page on the Doom Wiki
      And it is set to the IWAD "doom2", as the page says that it is for Doom II

    Scenario Outline: '<title>', when the wiki has a page about "<page>"
      Given the only page the Doom Wiki finds for '<title>' is about "<page>"
      When I import a file with the title '<title>'
      Then <what is filled in> from that page

      Examples:
        | title          | page            | what is filled in   |
        | erkattanne     | Erkattäññe      | its author is taken |
        | tnt revilution | TNT: Revilution | its author is taken |
        | Scythe         | Scythe 2        | nothing is taken    |

    Scenario: What is known already
      Given the Doom Wiki gives "Sunlust" another year, and names its authors in another way
      When I import "Sunlust" from idgames
      Then its author and its year are the ones idgames gives
      And its description is the one on idgames, with the wiki's below it under "From Doom Wiki:"

    Scenario: With the look-up turned off
      Given "Look up what I import on the Doom Wiki" is off in Settings
      When I import "Sunlust" from a file, and type nothing but its title
      Then the Doom Wiki isn't asked about it
      And its author, year and description are left for me to fill in

  Rule: The Enrich tool reads a WAD's file first, and asks the Doom Wiki only for what is left

    Scenario: A WAD with a file to read
      Given the file of "Sunlust" is on this machine, and calls for "doom2" and the complevel 9
      When I press "Enrich Library" in the Enrich tool
      Then "Sunlust" is set to the IWAD "doom2" and the complevel 9
      And the Doom Wiki isn't asked about it

    Scenario: A WAD with no file to read
      Given the file of "Sunlust" is not on this machine
      And its page on the Doom Wiki says "Doom II" and "Boom-compatible"
      When I press "Enrich Library" in the Enrich tool
      Then "Sunlust" has the complevel 9
      And it still has no IWAD set, since the tool only takes one from a file

    Scenario: A WAD I have set something for myself
      Given "Sunlust" has the complevel 2, and no IWAD set
      And its file is on this machine, and calls for "doom2" and the complevel 9
      When I enrich "All WADs"
      Then "Sunlust" is set to the IWAD "doom2"
      And it still has the complevel 2

  Rule: I choose which WADs it goes over, and whether it changes them

    Scenario Outline: Enriching "<which>"
      Given "Scythe" has the complevel 2, and "Sunlust" has no complevel set
      When I enrich "<which>"
      Then it goes over <these>

      Examples:
        | which                  | these                              |
        | WADs with no complevel | "Sunlust", and not "Scythe"        |
        | All WADs               | both, for whatever else is missing |

    Scenario: Only looking
      Given "Only show what would change" is ticked in the Enrich tool
      When I press "Enrich Library"
      Then it reports what it would have filled in, starting with "Would change"
      And nothing in my library has changed

  Rule: It says how far it is, can be stopped, and ends with what it found

    Scenario: Stopping it
      Given the Enrich tool says "3 of 116", and which WAD it is on
      When I press "Stop"
      Then it stops when it is done with that WAD
      And what it has filled in so far stays
      And its report is about the WADs it got to, and says that it stopped

    Scenario: What it found
      When the Enrich tool has gone over 116 WADs, and has filled something in for one of them
      Then it says "Changed 1 of 116 WADs", and how many it looked up on the Doom Wiki
      And below that it says "Sunlust → complevel 9 (Boom), IWAD doom2"

    Scenario: Nothing was missing
      When the Enrich tool has gone over the library, and has found nothing to fill in
      Then it says "Nothing new detected."
