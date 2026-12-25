Feature: Importing a WAD that is in the library already
  The same WAD can be found in several places, and more than once in the same one. When caco can
  tell that it is one I have, an import adds nothing and changes nothing, and says which it is.

  Rule: The same upload, page, thread, link or file is the same WAD

    Scenario Outline: Importing "<WAD>" again from <where>
      Given "<WAD>" is in my library, from <where>
      When I import <the same thing>
      Then the status bar says "Already in your library, as <WAD>."
      And my library has one "<WAD>", with nothing about it changed

      Examples:
        | WAD           | where              | the same thing                                |
        | Sunlust       | idgames            | the same upload                               |
        | Scythe        | the Doom Wiki      | the same page                                 |
        | Lonesome Road | a Doomworld thread | the same thread, by another of its addresses  |
        | Castle        | a link             | the same link, copied with a space at the end |
        | Burrow        | a file             | the same file                                 |

    Scenario: A WAD I have since renamed
      Given "Sunlust" is in my library, from idgames, and I have renamed it "Sunlust (again)"
      When I import "Sunlust" from idgames
      Then the status bar says "Already in your library, as Sunlust (again)."

  Rule: The same file is known by what is in it, whatever it is called and wherever it is

    Scenario Outline: Importing <the same WAD>
      Given "Eviternity" is in my library, and its file "eviternity.zip" is on this machine
      When I import <the same WAD> from the "Local File" tab
      Then the status bar says "Already in your library, as Eviternity."

      Examples:
        | the same WAD                                      |
        | a copy of "eviternity.zip" in another folder      |
        | a copy of "eviternity.zip" called "new.zip"       |
        | "eviternity.wad", extracted from "eviternity.zip" |

    Scenario: Another WAD in a file of the same name
      Given "Eviternity" is in my library, from a file called "eviternity.wad"
      When I import "Eviternity II" from another folder, in a file that is also "eviternity.wad"
      Then both are in my library

  Rule: An upload is also known by its file's name and its author together

    Scenario: A WAD I had before I found it on idgames
      Given "Sunlust" is in my library from a file, "sunlust.zip", by Ribbiks & Dannebubinga
      When I import "Sunlust" from idgames
      Then the status bar says "Already in your library, as Sunlust."

    Scenario Outline: Two uploads with nothing in common but <what>
      Given <one of them> is in my library, from idgames
      When I import <another> from idgames
      Then both are in my library

      Examples:
        | what        | one of them                                  | another                                |
        | a title     | the "Corruption" of 2007                     | the "Corruption" of 2023               |
        | a file name | one of the seven uploads called "castle.zip" | another of the seven, by somebody else |

  Rule: A WAD in the Trash is still one that I have

    Scenario: Importing something I have deleted
      Given "Sunlust", which I had imported from idgames, is in the Trash
      When I import "Sunlust" from idgames
      Then no second "Sunlust" is added
      And the one I had is still in the Trash, and can still be restored

  Rule: Having it already is not an error

    Scenario: Going to the one I have
      Given the library is showing only what is Completed, and "Sunlust" is Unplayed
      And an import has just said "Already in your library, as Sunlust."
      When I press "Show" in the status bar
      Then the library shows every WAD again, with "Sunlust" selected

    Scenario: The form afterwards
      Given I have filled in a form for a WAD that is in my library already
      When I press "Import"
      Then the status bar says which one it is, and not that anything failed
      And the form still has what I typed

    Scenario: Enter on a result that is in my library
      Given the page about "Scythe" is selected in the results from the Doom Wiki
      And it says "✓ In your library", since I have imported it before
      When I press Enter
      Then "Scythe" is shown in the library, and nothing is imported
