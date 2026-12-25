Feature: Sharing one library between machines
  Each machine keeps a log of what happens on it, in a folder that something other than caco
  carries around, such as git, Syncthing or a shared drive. Every machine reads all of the logs and
  ends up with the same library. Two machines have synced, in these files, once the log of each has
  reached the other and caco has read it there.

  Background:
    Given caco is on my desktop and on my laptop
    And the sync folder is all that is carried between them

  Rule: What I do on one machine turns up on the others

    Scenario Outline: On the desktop, I have <done something>
      Given "Sunlust" is in my library, on both machines
      And on the desktop, I have <done something>
      When both machines have synced
      Then on the laptop, <what I find>

      Examples:
        | done something                         | what I find                                      |
        | given "Sunlust" 5 stars                | it has 5 stars                                   |
        | tagged "Sunlust" "slaughter"           | it has the tag "slaughter"                       |
        | played "Sunlust" for an hour           | that hour is one of its sessions                 |
        | set "Sunlust" to be played with uzdoom | it is set to be played with uzdoom there too     |
        | deleted "Sunlust"                      | it is in the Trash                               |
        | imported "Scythe"                      | "Scythe" is in the library                       |
        | saved a filter as a collection         | the collection is there, and shows the same WADs |
        | marked a Cacoward as unsupported       | that Cacoward is marked as unsupported there too |

    Scenario: An evening on each machine, before either has heard from the other
      Given "Sunlust" has one session, which both machines know of
      And since then I have played it twice on the desktop and once on the laptop
      When both machines have synced
      Then it has all four sessions on both
      And the same playtime

  Rule: Each machine has its own files, IWADs and sourceports

    Scenario Outline: Only on the desktop, I have <done something>
      Given "Sunlust" and "My House" are in my library, on both machines
      And on the desktop, I have <done something>
      When both machines have synced
      Then on the laptop, <what I find>

      Examples:
        | done something                               | what I find                          |
        | linked "My House" to a file I downloaded     | "My House" still has no file         |
        | set "Sunlust" to the IWAD "/games/doom2.wad" | "Sunlust" has the IWAD it had        |
        | added an IWAD in the IWADs tool              | the IWADs tool doesn't list it       |
        | made uzdoom my default sourceport            | my default sourceport is what it was |

  Rule: The logs are enough to build the library from
    All but what is each machine's own, such as the IWADs in its IWADs tool.

    Scenario: A machine that has never had caco on it
      Given my library has collections, years of sessions, and "Scythe" in its Trash
      And the sync folder has been copied to a machine that has never run caco
      When caco starts there
      Then its library has every WAD, with its sessions, stats, ratings, notes and tags
      And it has the collections, and "Scythe" in its Trash

    Scenario Outline: The laptop's "library.db" has been <replaced>
      Given I have closed caco on the laptop, with no game still running
      And its "library.db" has been <replaced>
      When caco starts on the laptop
      Then its library has every WAD, session, rating and tag that it had when I closed it
      And nothing is in it twice

      Examples:
        | replaced                                                              |
        | deleted                                                               |
        | replaced with a copy from last week                                   |
        | replaced with the desktop's, which hadn't heard from the laptop today |

  Rule: Logs can arrive in any order, and in pieces

    Scenario: A session that arrives before its WAD
      Given I imported "Sunlust" on the desktop, and later played it on the laptop
      And a third machine has the laptop's log, but not the desktop's yet
      When the desktop's log gets there as well
      Then "Sunlust" is in the library there, with the session from the laptop

    Scenario: A log that is still arriving
      Given only part of the laptop's log has reached the desktop, and its last line is cut short
      When caco reads it on the desktop
      Then everything before that line is in the library
      And the line itself counts once the rest of it is there

  Rule: Two copies of a library meet as one, and so does a WAD imported from one site on both

    Scenario: Two copies of a library from before there were logs
      Given I copied my library to the laptop when caco kept no logs yet
      And I have since played "Sunlust" on the desktop, and given "Scythe" 4 stars on the laptop
      When both machines have been upgraded, in either order, and have synced
      Then neither has any WAD or any session twice
      And both have the session from the desktop and the rating from the laptop

    Scenario Outline: The same WAD imported on both machines, from <source>
      Given I have imported "<WAD>" from <source> on the desktop, and on the laptop as well
      And I have played it on both, before either had heard from the other
      When both machines have synced
      Then both have one "<WAD>", with both sessions

      Examples:
        | WAD           | source             |
        | Sunlust       | idgames            |
        | Sunlust       | the Doom Wiki      |
        | Lonesome Road | a Doomworld thread |

    Scenario: The same file imported on both machines
      What comes from a file or a link has no name that both machines would know it by.

      Given I have imported "Castle" from a file on the desktop, and from a copy of it on the laptop
      And neither had heard from the other
      When both machines have synced
      Then both have two WADs called "Castle"

  Rule: Each machine finds its own file for a WAD, by what is in it

    Scenario: The file is already there
      Given "Lonesome Road" is in my library on the desktop, and its file is "road.wad"
      And I have put a copy of "road.wad" in the "wads" folder of the laptop's data directory
      When both machines have synced
      Then "Lonesome Road" can be played on the laptop, from that copy

    Scenario: The name is the same, but the file isn't
      Given "Lonesome Road" is in my library on the desktop, and its file is "road.wad"
      And the laptop's data directory has a "road.wad" that is some other WAD's
      When both machines have synced
      Then "Lonesome Road" is in the library on the laptop, with no file
      And that other "road.wad" is as it was

    Scenario: The file was never on this machine, but a mirror has it
      Given the file of "Lonesome Road" is on the desktop, and on a mirror that both machines use
      And the laptop has no file for it, but has heard about it, and since then read the mirror
      When I play "Lonesome Road" on the laptop
      Then that very file is fetched from the mirror, and played

    Scenario: The laptop has another version of the file
      Given "Sunlust" is on both machines, and the laptop's file is older than the desktop's
      And I last played it on the desktop, which the laptop has heard about
      When I play "Sunlust" on the laptop
      Then nothing is launched
      And the "File Changed" dialog opens
