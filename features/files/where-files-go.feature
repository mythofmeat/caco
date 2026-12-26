Feature: Where a WAD's file goes
  A file that caco can fetch again goes in the cache, and one that it can't goes in the data
  directory, with the library and the saves, which is what I back up and carry to another machine.
  Wherever a file goes, it never costs another WAD its own. Only what I import from a folder of
  mine is put nowhere, and is played from where it is.

  Rule: A file is put in the cache if caco can fetch it again, and in the data directory if not

    Scenario Outline: The file of a WAD <from where>
      Given "<WAD>" is in my library, <from where>
      And the file of "<WAD>" is not on this machine
      When I link a file to "<WAD>"
      Then it goes in the "wads" folder of <directory>

      Examples:
        | WAD           | from where                                             | directory          |
        | Scythe        | from idgames                                           | the cache          |
        | Lonesome Road | from a Doomworld thread                                | the data directory |
        | Lonesome Road | from a Doomworld thread, and held by one of my mirrors | the cache          |
        | Lonesome Road | from a Doomworld thread, and given an idgames ID since | the cache          |
        | Sepia         | from a link                                            | the data directory |

    Scenario: A WAD that caco turns out to be able to fetch
      Given the file of "Lonesome Road" is in the data directory
      When I add a mirror that has "Lonesome Road" on it
      Then the file stays where it is

  Rule: A file I pick for a WAD is copied, and stays where it was

    Scenario: Picking a file on a drive of mine
      Given "When linking a download" is set to "move" in Settings
      When I pick "/mnt/usb/road.zip" as the file of "Lonesome Road"
      Then there is a copy of it in the data directory
      And "/mnt/usb/road.zip" is still there

  Rule: A file that Get finds is moved out of my Downloads folder, unless I would rather copy it

    Scenario Outline: Linking what Get found, with the setting at "<setting>"
      Given "When linking a download" is set to "<setting>" in Settings
      And Get has found "road.zip" in my Downloads folder, for "Lonesome Road"
      When I press "Link"
      Then "road.zip" is in the data directory
      And it is <still there> in my Downloads folder

      Examples:
        | setting | still there |
        | move    | no longer   |
        | copy    | still       |

    Scenario: A setting that is neither
      Given "link_mode" is misspelt in "config.toml", as "mvoe"
      And Get has found "road.zip" in my Downloads folder, for "Lonesome Road"
      When I press "Link"
      Then "road.zip" is in the data directory
      And it is still in my Downloads folder

  Rule: A file never takes the place of another WAD's

    Scenario: Another WAD has a file of the same name
      Given the file of "My House" is "map01.wad", in the data directory
      When I link another file called "map01.wad" to "Lonesome Road"
      Then it is kept with the start of its SHA-256 in its name, such as "map01-1a2b3c4d.wad"
      And the file of "My House" is as it was

    Scenario: The same file is there already
      Given "road.zip" is in the data directory, left over from another time
      When I link another copy of that very "road.zip" to "Lonesome Road"
      Then the file of "Lonesome Road" is the one that was there
      And there is still only one copy of it in the data directory

  Rule: A file is put in place whole, or not at all

    Scenario: There is no room for it
      Given the disk that the data directory is on has too little room left for "road.zip"
      When I pick "road.zip" as the file of "Lonesome Road"
      Then the "WAD Unavailable" dialog says why it couldn't be put there, and stays open
      And nothing of "road.zip" is left in the data directory
