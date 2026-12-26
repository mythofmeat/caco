Feature: Importing a thread from the Doomworld forums
  Many WADs are released in a thread on the Doomworld forums, and some are never anywhere else.
  The first post says what the WAD is and what it needs, in whatever words its author chose. caco
  goes by the words it knows, so it can be misled, and it leaves the rest for me to fill in.

  Rule: A thread's address will do, as the forum gives it now or as it used to

    Scenario Outline: The address '<address>'
      When I import the thread at '<address>'
      Then "Lonesome Road" is in my library, from a Doomworld thread

      Examples:
        | address                                                     |
        | https://www.doomworld.com/forum/topic/151858-lonesome-road/ |
        | https://www.doomworld.com/forum/topic/151858                |
        | https://www.doomworld.com/vb/thread/151858                  |
        | https://doomworld.com/vb/thread/151858/                     |

    Scenario Outline: An address that <is no use>
      When I import a thread from an address that <is no use>
      Then the status bar says that the import failed, and why
      And nothing is added to my library
      And the address is still in the form

      Examples:
        | is no use                               |
        | is a member's profile on Doomworld      |
        | is an upload on idgames                 |
        | is a thread on some other forum         |
        | was a thread, which has been taken down |

  Rule: The first post fills in what I leave empty, and what I type wins

    Scenario: Nothing but the address
      When I import the thread of "Lonesome Road" with nothing but its address filled in
      Then "Lonesome Road" is in my library with these details:
        | author | tourniquet, who posted it |
        | year   | 2025, when it was posted  |
      And its description starts with the words of the first post
      And the forum's own words around them are left out, such as who last edited the post

    Scenario: An author typed in the form
      When I import the thread of "Lonesome Road" with the author 'Thomas Seifert (tourniquet)'
      Then "Lonesome Road" is by Thomas Seifert (tourniquet)
      And its title and its year are still the thread's

    Scenario: A very long first post
      Given the first post of a thread is several pages of plain English
      When I import the thread
      Then the WAD's description starts with as many of its paragraphs as fit in 2,000 characters
      And the last of them ends in "..."

    Scenario Outline: A version in the <part>, as in "<words>"
      When I import a thread whose <part> says "<words>"
      Then the WAD has the version "<version>"

      Examples:
        | part       | words                      | version |
        | title      | Sewerlust RC3 \| 24 maps   | RC3     |
        | title      | Lonesome Road v1.2         | v1.2    |
        | first post | Version: 1.2.3             | 1.2.3   |
        | first post | Updated to v2.1 last week. | v2.1    |

    Scenario: A first post that says next to nothing
      Given the first post of a thread says nothing about what its WAD needs
      And the Doom Wiki has no page about it
      When I import the thread
      Then the WAD is imported all the same, with no IWAD and no complevel set

  Rule: A thread's title is cut down to what looks like the name of the WAD

    Scenario Outline: The thread "<thread>"
      When I import a thread called "<thread>"
      Then the WAD is called "<name>"

      Examples: What only describes the WAD is cut
        | thread                                      | name         |
        | [MBF21, UMapInfo, OGG] Falaz                | Falaz        |
        | In Bloom [MBF21 community project]          | In Bloom     |
        | Baronden (beta)                             | Baronden     |
        | Destiny Doom - Megawad for Doom2 (32 Maps)  | Destiny Doom |
        | FORLORN [RC2] \| 12 cl2 maps *updated 10/21 | FORLORN      |
        | The Pact NG+ VERSION RELEASED               | The Pact NG+ |

      Examples: What comes after a dash stays, unless it describes the WAD
        | thread                                           | name                                             |
        | Mercuria - Katakomby                             | Mercuria - Katakomby                             |
        | Pa'l Hipocampo - Journey into your dream islands | Pa'l Hipocampo - Journey into your dream islands |

    Scenario: What is cut from a title still counts
      When I import a thread called "[MBF21] Lonesome Road"
      Then the WAD is called "Lonesome Road", and has the complevel 21

  Rule: What a WAD needs is taken from its thread, and some passing mentions are told apart

    Scenario Outline: A first post that says "<words>"
      Given I have added "plutonia.wad" and "tnt.wad" to the IWADs tool
      When I import a thread whose first post says "<words>"
      Then the WAD <is given this>

      Examples:
        | words                                           | is given this                               |
        | Play it with -complevel 11.                     | has the complevel 11                        |
        | Compatibility: cl21                             | has the complevel 21                        |
        | It is Boom compatible.                          | has the complevel 9                         |
        | A vanilla compatible episode.                   | has the complevel 2                         |
        | I love Chocolate Doom, but this is complevel 9. | has the complevel 9                         |
        | IWAD: Plutonia, not Doom 2                      | is set to the IWAD "plutonia"               |
        | Play it over TNT: Evilution.                    | is set to the IWAD "tnt"                    |
        | GZDoom required                                 | is set to need a sourceport like "zdoom"    |
        | Requires DSDA-Doom.                             | is set to need a sourceport like "dsda"     |
        | Advanced engine required: Eternity Engine       | is set to need a sourceport like "eternity" |

    Scenario Outline: Only mentioned in passing: <words>
      When I import a thread whose first post says <words>
      Then the WAD isn't given <what> because of that

      Examples:
        | words                                              | what                  |
        | "Use the Vanilla Essence mod with it."             | a complevel           |
        | "H - Heretic/Hexen/Hexen 2 resource credits here." | an IWAD               |
        | "Tested with GZDoom v4.11.0 and newer."            | a version             |
        | "Tested with GZDoom v4.11.0."                      | a sourceport it needs |
        | "Recommended source port: GZDoom"                  | a sourceport it needs |
        | "GZDoom is not required."                          | a sourceport it needs |
        | "May Not Run With: PRBoom+"                        | a sourceport it needs |

  Rule: The links in the first post are kept for me to open, and caco downloads nothing from them

    Scenario: Importing a thread that links to a file
      Given the first post of "Lonesome Road" links to a zip
      When I import its thread
      Then nothing is downloaded
      And its details say "Not on this machine, and not on a mirror or idgames."

    Scenario Outline: A first post with a link to <what>
      Given the only link in the first post of a thread is to <what>
      When I import the thread
      Then what "Get in Browser" has to open for its WAD is <these pages>

      Examples:
        | what                           | these pages                                  |
        | a zip on its author's own site | the zip, and then the thread                 |
        | a file shared on Google Drive  | the page it is on, and then the thread       |
        | a release on GitHub            | the page of the release, and then the thread |
        | a video on YouTube             | only the thread                              |
        | some other thread              | only the one I imported                      |
