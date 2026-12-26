Feature: Cleaning up after finished WADs
  A finished WAD leaves its saves, stats, download and companion files behind, and some of that
  outlives the WAD itself. The Storage tool's Clean tab adds it all up, shows each WAD and each
  thing left over with a box to tick, and asks before it deletes what is ticked.

  Rule: Only WADs that I am finished with are offered

    Scenario Outline: A WAD that is <status>
      Given "Scythe" is <status>, and has saves
      When I open the "Clean" tab of the Storage tool
      Then "Scythe" <is it> among what can go

      Examples:
        | status      | is it |
        | Completed   | is    |
        | Abandoned   | is    |
        | In Progress | isn't |
        | Unplayed    | isn't |

    Scenario: Finished WADs with nothing left to give back
      Given nothing is left here of the WADs I have finished but their demos
      And there is nothing here that no WAD uses any more
      When I open the "Clean" tab of the Storage tool
      Then it says "Nothing to clean up."

  Rule: Folders, backups and companion files that no WAD uses any more are offered too

    Scenario Outline: Under "<heading>"
      Given there is <what was left>
      When I open the "Clean" tab of the Storage tool
      Then it is listed under "<heading>", and is ticked

      Examples:
        | heading                      | what was left                                                      |
        | Folders of WADs you deleted  | the folder of a WAD that I have deleted for good                   |
        | Backups of WADs you deleted  | a backup of the saves of a WAD that I have deleted for good        |
        | Companion files nothing uses | a companion file that I took off the only WAD it was for, and kept |

    Scenario: The folder of a WAD that this machine hasn't heard of yet
      Given I imported a WAD on another of my machines, and played it there
      And its folder has reached this machine, and the log that says which WAD it is hasn't
      When I open the "Clean" tab of the Storage tool
      Then the folder isn't among what can go

  Rule: A finished WAD keeps its demos, and its file if caco can't fetch that, until I say otherwise

    Scenario: What goes, and what stays
      Given "Scythe" is Completed, and I haven't changed what to keep
      When I clean up after it
      Then this is what becomes of what it had on this machine:
        | its saves and its stats              | deleted                                                |
        | its demos, and the notes beside them | kept                                                   |
        | its file                             | deleted, as caco can fetch it again                    |
        | its companion files                  | taken off it, and deleted unless another WAD uses them |

    Scenario Outline: What happens once I have <changed what to keep>
      Given "Scythe" is Completed, with its file, its folder, a demo and a companion file here
      And there is another companion file here, which nothing uses
      And I have <changed what to keep> beside "Keep"
      When I press "Clean", and confirm it
      Then <what happens>

      Examples:
        | changed what to keep      | what happens                                             |
        | ticked "Saves"            | its saves stay, though its stats still go                |
        | ticked "Everything saved" | its whole folder stays, and so do its map stats          |
        | ticked "Downloads"        | its file stays on this machine                           |
        | ticked "Companion files"  | its companion file stays, and so does the unused one     |
        | ticked "Finished WADs"    | nothing of "Scythe" goes, only the unused companion file |
        | unticked "Demos"          | its demo goes along with the rest                        |

    Scenario: A finished WAD that caco can't fetch again
      Given "My House" is Completed, and its file is on this machine
      When I open the "Clean" tab of the Storage tool
      Then "My House" is among what can go, and isn't ticked

    Scenario: A finished WAD that caco can't fetch again, with its file to be kept
      Given "My House" is Completed, and has saves, and its file is on this machine
      When I tick "Downloads" beside "Keep" on the "Clean" tab
      Then "My House" is ticked, as its file would stay

    Scenario Outline: Pressing "All" with the box for such files <ticked>
      Given "Scythe" and "My House" are Completed, and their files are on this machine
      And "Include 1 file caco can't download again" is <ticked>
      When I press "All" beside "Completed and abandoned WADs"
      Then "Scythe" is ticked, and "My House" <is it>

      Examples:
        | ticked     | is it  |
        | not ticked | isn't  |
        | ticked     | is too |

  Rule: No file is deleted that wasn't shown, ticked and confirmed

    Scenario: Being asked first
      Given something is ticked on the "Clean" tab of the Storage tool
      When I press "Clean"
      Then I am asked whether to delete it permanently, and told how much there is of it
      And nothing has been deleted yet

    Scenario: Unticking one of two WADs
      Given "Scythe" and "Going Down" can both be cleaned up, and I have unticked "Going Down"
      When I press "Clean", and confirm it
      Then what was listed for "Scythe" is gone, and nothing of "Going Down" is
      And the tab says how much was freed
      And "Scythe" is still in my library, with its status, its sessions and its finishes

    Scenario: Not going ahead
      Given I am asked whether to delete what is ticked
      When I press "Cancel"
      Then nothing is deleted, and what was ticked still is

  Rule: A companion file that another WAD uses is never deleted

    Scenario: A companion of a WAD that I am still playing
      Given "music.wad" is a companion of "Scythe", which is Completed, and has saves
      And it is a companion of "Sunlust" too, which is In Progress
      When I clean up after "Scythe"
      Then caco's copy of "music.wad" is still there
      And "Sunlust" is still played with it
