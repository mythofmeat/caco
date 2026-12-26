Feature: A WAD's file that isn't where it was
  Files go without caco deleting them: a drive isn't mounted, the library came from another
  machine, or somebody tidied a folder. caco looks for every file when it starts, and for a WAD's
  own before playing it. It finds what has only moved, and remembers where the rest were.

  Rule: I am told about a file that has gone only if caco can't fetch it again

    Scenario: Files that can't be fetched again
      Given the files of "Lonesome Road" and "My House" have been deleted since caco last ran
      When caco starts
      Then the status bar warns that 2 WAD files are no longer on this machine
      And it says that caco can't download them

    Scenario: A file that can be fetched again
      Given the file of "Scythe" has been deleted since caco last ran
      When caco starts
      Then the status bar says nothing about it
      And the details of "Scythe" say "Not here yet. Downloads when you play it."

    Scenario: The file of a WAD in the Trash
      Given "My House" is in the Trash, and its file has been deleted since caco last ran
      When caco starts
      Then the status bar says nothing about it

    Scenario: A file I had caco delete
      Given I have deleted the file of "My House" in the Storage tool
      When caco starts
      Then the status bar says nothing about it

  Rule: A file that has only moved between places caco knows of is found again
    It looks where the file was, and in the two folders of its own that it keeps WADs in, one in the
    cache and one in the data directory. It doesn't search the rest of the disk.

    Scenario Outline: A file that is now in <folder>
      Given the file of "My House" was "<path>", and isn't there any more
      And "myhouse.pk3" is now in <folder>
      When caco starts
      Then the file of "My House" is the one in <folder>
      And the status bar says "Relinked 1 WAD file."

      Examples:
        | folder                             | path                            |
        | the cache                          | /old/disk/caco/wads/myhouse.pk3 |
        | the data directory's "wads" folder | /Users/me/caco/wads/myhouse.pk3 |

    Scenario: The drive a file is on is mounted again
      Given the file of "My House" was last seen at "/mnt/nas/myhouse.pk3"
      And the drive it is on has been mounted since
      When caco starts
      Then the file of "My House" is "/mnt/nas/myhouse.pk3" again
      And the status bar says "Relinked 1 WAD file."

    Scenario: The drive is mounted while caco is running
      Given caco started without the drive that "/mnt/nas/myhouse.pk3" is on
      And the drive has been mounted since
      When I play "My House"
      Then it is launched with "/mnt/nas/myhouse.pk3", and nothing is asked

    Scenario: A file of the same name somewhere else
      Given the file of "My House" is "/mnt/nas/myhouse.pk3"
      And there is a "myhouse.pk3" in the cache as well
      When caco starts
      Then the file of "My House" is still "/mnt/nas/myhouse.pk3"

  Rule: What opens instead of the WAD says where its file was, and how to get one

    Scenario: A file that has gone since caco started
      Given "/mnt/nas/myhouse.pk3", the file of "My House", has gone since caco started
      When I play "My House"
      Then the "WAD Unavailable" dialog opens, and says it was last seen at "/mnt/nas/myhouse.pk3"
      And it says that Play will find the file once it is back there

    Scenario Outline: A WAD <from where> that has never had a file here
      Given "My House" is in my library, <from where>
      And it has never had a file on this machine
      When I play "My House"
      Then the "WAD Unavailable" dialog opens, and offers <ways to get one>

      Examples:
        | from where                            | ways to get one                                      |
        | from a Doomworld thread               | "Get in Browser" and "Link Local File"               |
        | from a file on another of my machines | only "Link Local File", as caco knows no page for it |

    Scenario: A file that caco tried to fetch, and couldn't
      Given the file of "Scythe" is not on this machine
      And nowhere that has it can be reached
      When I play "Scythe"
      Then the "WAD Unavailable" dialog opens, and says what went wrong

  Rule: Linking a file in the "WAD Unavailable" dialog goes on with the launch

    Scenario: Linking the file of a WAD I was about to play
      Given I have tried to play "My House", and the "WAD Unavailable" dialog has opened
      When I pick "myhouse.pk3" with "Link Local File"
      Then the status bar says "WAD file linked; launching..."
      And "My House" is launched with it
