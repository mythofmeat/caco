Feature: Companion files
  A companion is a file that loads along with a WAD, such as a DeHackEd patch, a music pack or a
  fix for one map. caco keeps its own copy, so that the WAD goes on playing the same way once the
  download it came from has been thrown away.

  Background:
    Given nyan-doom is my default sourceport
    And "Scythe" and "Sunlust" are in my library

  Rule: caco keeps a copy of its own, and one copy is enough

    Scenario: Adding a companion
      Given the "companions" folder of caco's data directory is empty
      When I add "~/Downloads/music.wad" as a companion of "Scythe"
      Then there is a copy of "music.wad" in the "companions" folder
      And "Scythe" is still played with it after "~/Downloads/music.wad" has been deleted

    Scenario: The same file under another name
      Given "music.wad" is a companion of "Scythe"
      When I add "midi-pack.wad", the same file byte for byte, as a companion of "Sunlust"
      Then caco still has only the one copy, listed as "music.wad"
      And both WADs are played with it

    Scenario: Cancelling the Edit dialog afterwards
      Given I have typed another title for "Scythe" in its Edit dialog
      And I have added "fixes.deh" on the dialog's "Companions" tab
      When I press "Cancel"
      Then "Scythe" has the title it had
      And "fixes.deh" is one of its companions all the same

  Rule: Every companion that is ticked is loaded, in the order they were added

    Scenario: Several at once
      Given "Scythe" was given the companions "textures.wad" and "music.wad", in that order
      When I play "Scythe"
      Then nyan-doom loads "textures.wad", "music.wad" and then "Scythe" itself

    Scenario: One I don't want for now
      Given "Scythe" has the companions "music.wad" and "fixes.deh"
      And I have unticked "music.wad"
      When I play "Scythe"
      Then nyan-doom loads "fixes.deh" along with it, and not "music.wad"
      And "music.wad" is still there to be ticked again

  Rule: What becomes of a file that nothing uses any more is up to me

    Scenario: Taking a companion off the only WAD that uses it
      Given "music.wad" is a companion of "Scythe" and of nothing else
      When I remove it from "Scythe"
      Then I am asked whether to delete caco's copy of it too, or keep it for later
      And it is a companion of "Scythe" until I answer

    Scenario Outline: Answering "<answer>"
      Given caco has asked what to do with "music.wad", which only "Scythe" uses
      When I press "<answer>"
      Then "music.wad" <is it a companion> of "Scythe"
      And caco's copy of it is <what becomes of it>

      Examples:
        | answer               | is it a companion        | what becomes of it |
        | Remove & Delete File | is no longer a companion | deleted            |
        | Remove & Keep File   | is no longer a companion | kept               |
        | Cancel               | is still a companion     | kept               |

    Scenario Outline: Having said once and for all to <answer>
      Given "When a companion file is left unused" is set to "<answer>" in Settings
      And "music.wad" is a companion of "Scythe" and of nothing else
      When I remove it from "Scythe"
      Then nothing is asked
      And caco's copy of it is <what becomes of it>

      Examples:
        | answer | what becomes of it |
        | delete | deleted            |
        | keep   | kept               |

    Scenario: Taking a companion off one of two WADs that use it
      Given "music.wad" is a companion of both "Scythe" and "Sunlust"
      When I remove it from "Scythe"
      Then nothing is asked, whatever the setting says
      And "Sunlust" is still played with it

  Rule: The Storage tool shows every companion file and what still uses it

    Background:
      Given "music.wad" is a companion of "Scythe" and "Sunlust"
      And "old.deh" and "older.deh" are not companions of anything any more

    Scenario: Looking at them all
      When I open the "Files" tab of the Storage tool
      Then it lists all three with their sizes, and says that 2 are unused
      And selecting "music.wad" says "Used by: Scythe, Sunlust"

    Scenario: Only what nothing uses can be deleted
      When I select "music.wad" on the "Files" tab of the Storage tool
      Then "Delete Selected" is not offered, as it is for "old.deh"

    Scenario: Deleting everything unused
      When I press "Delete Unused Files" there, and confirm it
      Then "old.deh" and "older.deh" are gone
      And "music.wad" is not
