Feature: Knowing what a WAD's file is
  A name says little about a file. "map01.wad" could be anything, and one WAD turns up as a zip here
  and on its own there. caco goes by what is in it, which is how it knows a WAD it already has, and
  a file that has changed under the saves made with it. The File section, at the foot of the Sources
  tab in a WAD's Edit dialog, says what it knows.

  Rule: Two files are the same WAD if there is the same to load in both, whatever zip it is in
    An archive that is played whole, such as a PK3, goes by the archive itself. The same things
    packed again make another file.

    Scenario Outline: "scythe.wad", and <another file>
      Given the file of "Scythe" is "scythe.wad"
      And the file of "Scythe (2003)" is <another file>
      When I look at the File section of "Scythe"
      Then it <says> "Same WAD as Scythe (2003)"

      Examples: The same WAD
        | another file                              | says |
        | the same file under another name          | says |
        | "scythe.zip", holding it and "scythe.txt" | says |
        | a zip that has it in a folder             | says |

      Examples: Another WAD
        | another file                                | says        |
        | a later version of it                       | doesn't say |
        | "scythe.zip", holding it and "scythe.deh"   | doesn't say |
        | "scythe.7z", which caco doesn't look inside | doesn't say |

  Rule: I am asked before playing a WAD whose file has changed since I last played it
    Saves and demos made with one version of a WAD often don't work with another.

    Scenario: A new version has taken the place of the old one
      Given I last played "Lonesome Road" three days ago
      And a newer version of its file has taken its place since
      When I play "Lonesome Road"
      Then nothing is launched
      And the "File Changed" dialog opens, and says when I last played it
      And it says that saves and demos from before may not work with the new file

    Scenario: Playing the new version anyway
      Given the "File Changed" dialog is asking about "Lonesome Road"
      When I press "Play Anyway"
      Then "Lonesome Road" is launched with the new version
      And I am not asked about that change again

    Scenario: Leaving a new version for now
      Given the "File Changed" dialog is asking about "Lonesome Road"
      When I press "Cancel"
      Then nothing is launched
      And I am asked again the next time I play it

    Scenario: The new version is the one that gets downloaded
      Given I have played "Scythe", and deleted its file in the Storage tool since
      And there is a newer version of it on idgames now
      When I play "Scythe"
      Then the newer version is downloaded
      And the "File Changed" dialog opens before anything is launched

    Scenario Outline: Nothing is asked, because <why>
      Given <what has happened>
      When I play "Scythe"
      Then it is launched, and nothing is asked

      Examples:
        | why                                 | what has happened                                                      |
        | it is the same WAD                  | the file of "Scythe" has been zipped up again since I last played it   |
        | it is the same file                 | the file of "Scythe" was put back from a backup since I last played it |
        | there is nothing to compare it with | the file of "Scythe" was replaced before I ever played it              |

  Rule: A library built again from its logs finds the files that are still here
    The logs say what the file of each WAD is, and not where. A file is only taken for a WAD's if it
    is the very same one, as several WADs can have a file of the same name.

    Scenario Outline: "library.db" has gone, and the file of "<WAD>" was <where>
      Given the file of "<WAD>" was <where>
      And "library.db" has been deleted since, and the file hasn't
      When caco starts
      Then "<WAD>" is in my library, and its file is that one

      Examples:
        | WAD           | where                        |
        | Scythe        | in the cache                 |
        | Lonesome Road | in the data directory        |
        | Burrow        | where I had imported it from |

  Rule: The File section in Edit says where a WAD's file is, and exactly which file it is

    Scenario Outline: The files inside <a file>
      Given the file of "Sunlust" is <a file>
      When I look at the File section of "Sunlust"
      Then it gives the file's path, size, SHA-256 and SHA-1
      And it gives the size and SHA-1 of "<inside>", under "<heading>"

      Examples:
        | a file                                 | inside         | heading |
        | "sunlust.zip", which only wraps a WAD  | sunlust.wad    | Plays   |
        | "sunlust.pk3", with its maps in "maps" | maps/map01.wad | Inside  |

    Scenario: A file that is no longer here
      Given the file of "My House" had gone when caco started
      When I look at the File section of "My House"
      Then it says "Not on this machine. Last seen at:", and gives that path
      And it still gives the size and the hashes that the file had

    Scenario: Mirrors with the file, and without it
      Given I can upload to my mirrors "home" and "nas", and only "home" has "Lonesome Road"
      And the file of "Lonesome Road" is on this machine
      When I look at the File section of "Lonesome Road"
      Then it says "On mirror: home"
      And it has a button to "Upload to nas"
