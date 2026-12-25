Feature: Deleting a WAD, and the Trash
  Deleting a WAD puts it in the Trash with all of its history, so a slip costs nothing, and nor
  does a change of heart months later. It is gone for good only once it is deleted from there.

  Background:
    Given "Scythe" is in my library, by Erik Alm
    And it is Completed, and has 5 stars and the tag "megawad"
    And I have played it for 5 hours in 12 sessions, and there are saves in its folder

  Rule: Deleting a WAD is asked about first, and can be undone at once

    Scenario: Being asked
      When I press "Delete" in the menu of "Scythe"
      Then the "Delete WAD" dialog opens, about "Scythe by Erik Alm"
      And it says "12 sessions, 5h 0m played.", and that the WAD can be restored from the Trash
      And pressing "Cancel" leaves "Scythe" where it was

    Scenario: Undoing it
      Given I have just deleted "Scythe", and "Sunlust" is selected
      When I press "Undo" in the status bar
      Then "Scythe" is in my library again
      And it is selected, and is on the screen

  Rule: A WAD in the Trash keeps its files, its sessions and all I have said about it

    Scenario: What stays on disk
      When I delete "Scythe"
      Then its file and its folder are still where they were
      And the "Clean" tab of the Storage tool doesn't list its folder

    Scenario: Restoring a WAD
      Given "Scythe" is in the Trash
      When I restore it on the "Trash" tab of the Storage tool
      Then it is in my library again, Completed, with 5 stars and the tag "megawad"
      And it has its 12 sessions and its saves

  Rule: A WAD is gone for good once it is deleted from the Trash

    Scenario: Emptying the Trash
      Given "Scythe" and "Sunlust" are in the Trash
      When I press "Empty Trash" on the "Trash" tab of the Storage tool
      Then it asks "Permanently delete 2 WADs? Their play history goes too."
      And both are still there until I press "Delete Permanently"

    Scenario: What is left of a WAD deleted for good
      Given "Scythe" is in the Trash
      When I empty the Trash
      Then its sessions, its rating and its tags are gone
      And its folder is still on this machine, with its saves
      And the "Clean" tab lists that under "Folders of WADs you deleted"

    Scenario: Importing it again
      Given I have deleted "Scythe" for good, and its folder is still on this machine
      When I import "Scythe" from idgames
      Then it is a WAD I have never had: Unplayed, with no sessions, no rating and no saves
