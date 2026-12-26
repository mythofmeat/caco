Feature: The files on a mirror
  A mirror is laid out so that anything can fill it or read it: a script, a web server, caco on
  another machine, or a caco newer than this one. This is what they can all rely on. A hash here is
  a SHA-256 cut short: on a mirror it is all 64 digits.

  Rule: A file is in a folder named after its SHA-256, and the index says what it is

    Scenario: A mirror with one file on it
      Given "home" is a new mirror
      When "lonesome-road.zip", whose SHA-256 is 9a3f…, is uploaded to it
      Then these are the files on "home":
        | file                    |
        | index/index.json        |
        | 9a3f…/lonesome-road.zip |

    Scenario: What the index says about a file
      "added" is when it got there, in UTC and written just like this, since the latest of several
      is found by comparing them as text.

      Given "Lonesome Road" is in my library, from its Doomworld thread, and won a Cacoward in 2025
      When its file is uploaded to a new mirror
      Then the index says this about it, in any order:
        """json
        {
          "version": 1,
          "files": [
            {
              "sha256": "9a3f…",
              "size": 48211034,
              "filename": "lonesome-road.zip",
              "content_sha256": "c10b…",
              "title": "Lonesome Road",
              "author": "Thomas Seifert (tourniquet)",
              "doomworld": 151858,
              "doomwiki": "Lonesome Road",
              "cacowards": ["2025-winner-lonesome-road"],
              "added": "2026-11-03T18:02:11Z"
            }
          ]
        }
        """
      And of a WAD that is on idgames it gives the number there as well, such as "idgames": 18168

    Scenario: A file that a script has put there
      Given caco has recorded what the file of "My House" is, which is not on this machine
      And a script has put that file on "home", in a folder named after its SHA-256
      And the index has nothing about it but its "sha256", "size" and "filename"
      When caco reads "home"
      Then "My House" is a WAD that caco can fetch

    Scenario Outline: An index with no "<field>"
      Given the index on "home" doesn't say "<field>"
      When caco reads "home"
      Then it goes by <what> instead

      Examples:
        | field          | what                                                                     |
        | version        | the first format                                                         |
        | files          | an empty list                                                            |
        | content_sha256 | "sha256", which is right for all but a zip that only wraps files to load |
        | added          | a time before any other's                                                |
        | stored_as      | "filename"                                                               |

    Scenario: An index that was just being replaced
      Given "home" has no "index/index.json", and has an "index/index.json.new"
      When caco reads "home"
      Then that is the index it goes by

  Rule: "content_sha256" is about what a sourceport loads, and not about a zip around it
    So a WAD, and a zip with nothing else to load in it, have the same one.

    Scenario Outline: The "content_sha256" of <a file>
      When <a file> is uploaded to "home"
      Then its "content_sha256" is the SHA-256 of <what>

      Examples:
        | a file                                         | what            |
        | a WAD by itself                                | that same file  |
        | a PK3, or another archive that is played whole | that same file  |
        | a zip that only wraps one file to load         | the file inside |

    Scenario: The "content_sha256" of a zip that wraps several files to load
      Given "scythe.zip" has "scythe.wad" in it, whose SHA-256 is 5e1f…
      And "scythe.deh", whose SHA-256 is 0b7a…, and "scythe.txt", which no sourceport loads
      When "scythe.zip" is uploaded to "home"
      Then its "content_sha256" is the SHA-256 of these lines, with a line feed after each:
        """
        caco-content-v1
        0b7a…
        5e1f…
        """
      And the hashes in them are sorted, whatever order the zip has the files in

  Rule: What caco doesn't understand in an index is left as it is

    Scenario: An index with more in it than this caco knows
      Given the index on "home" has all of these:
        | what                                                          |
        | a field called "owner" beside "files"                         |
        | a field called "licence" in what it says about "my-house.zip" |
        | a file with no "sha256"                                       |
      When I upload "lonesome-road.zip" to "home"
      Then the index still has all three, and says the same in them

    Scenario: An index in a newer format
      Given a newer caco has given "home" an index in format 2, and this one knows only format 1
      When caco reads "home"
      Then the status bar warns that "home" could not be read, because of the format of its index
      And caco goes by what "home" had the last time that it could be read

  Rule: What isn't safe, or doesn't fit the format, is left out, and the rest still counts
    An index comes from somewhere else, and names files that caco is going to write on this machine.

    Scenario Outline: A file whose "<field>" is <value>
      Given the index on "home" lists 42 files, one of which has <value> as its "<field>"
      When caco reads "home"
      Then the other 41 can be fetched
      And the status bar warns that one entry was left out

      Examples:
        | field          | value                                       |
        | filename       | "../../.bashrc"                             |
        | filename       | "/etc/passwd"                               |
        | filename       | an empty name                               |
        | stored_as      | "../lonesome-road.zip"                      |
        | sha256         | "9a3f"                                      |
        | content_sha256 | "none"                                      |
        | size           |                                          -1 |
        | size           | "48211034", as text                         |
        | idgames        | "18168", as text                            |
        | doomworld      | "151858", as text                           |
        | cacowards      | "2025-winner-lonesome-road", and not a list |

    Scenario: A hash in capitals
      Given the index on "home" gives a file's "sha256" in capital letters
      When caco reads "home"
      Then it is the same hash as in small letters
      And the file is looked for in a folder with its name in small letters

  Rule: A file has its own name on a mirror, unless the mirror's server refuses it

    Scenario Outline: "<name>", on a server that refuses such names
      Given "gitea" is on a server that refuses the name "<name>"
      When I upload "<name>" to it
      Then the file is stored there as "<stored as>"
      And the index has "<name>" as its "filename", and "<stored as>" as its "stored_as"
      And it is "<name>" again once it is fetched

      Examples:
        | name                   | stored as              |
        | Santa's Bender, v2.wad | Santa_s_Bender__v2.wad |
        | Piña Colada.zip        | Pi_a_Colada.zip        |

    Scenario: A name that is only out of the ordinary
      Given "gitea" is on a server that has nothing against the name "DATW Ver 1.8.wad"
      When I upload "DATW Ver 1.8.wad" to it
      Then the file is stored there under that very name
      And the index has no "stored_as" for it

  Rule: What is known about a file adds up

    Scenario: The same file from two machines
      Given the desktop has uploaded "road.zip", which it knows by a page on the Doom Wiki
      And the laptop has the same file as "road-1.0.zip", and knows it by a Doomworld thread
      When I upload it from the laptop
      Then the index still says it once, and now with both the page and the thread
      And its file name, its size and the day it was added are those from the desktop
      And its title and its author are those from the laptop
