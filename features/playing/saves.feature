Feature: A WAD's save games
  Sourceports save their games for a WAD in the WAD's own folder, so what has been saved for one
  WAD can be looked through, backed up and put back without touching any other. That is done in
  the WAD's Saves & Demos dialog, on its Saves and Backups tabs.

  Background:
    Given "Scythe" is in my library

  Rule: Every save in a WAD's folder is listed, whichever sourceport made it

    Scenario: Saves from more than one sourceport
      Given I have saved my game in "Scythe" with nyan-doom, uzdoom and helion
      When I open the Saves tab of its Saves & Demos dialog
      Then it lists all three, with where in the folder each is, its size and when it was saved
      And how much space they take up between them

    Scenario Outline: A WAD with no saves to show: <why>
      Given <given>
      When I open the Saves tab of its Saves & Demos dialog
      Then it says "No saves yet."
      And there is nothing there to delete

      Examples:
        | why                       | given                                                                                         |
        | never played              | "Scythe" has never been played                                                                |
        | played, but never saved   | I have played "Scythe" without saving in it                                                   |
        | saves kept somewhere else | I saved in "Scythe" with "Keep each WAD's saves, stats and config in a folder of its own" off |

  Rule: A backup is of the whole folder, and is kept apart from it

    Scenario: Backing up
      Given "Scythe" has saves, stats and a demo
      When I press "Back Up Now"
      Then a zip named for "Scythe" and the time is in the "backups" folder of the data directory
      And it holds the saves, the stats, the demo and everything else in the WAD's folder
      And they are all still in the folder too

    Scenario: Nothing to back up
      Given "Scythe" has never been played
      When I press "Back Up Now"
      Then the dialog says "'Scythe' has nothing to back up yet."

    Scenario: Backups made before the WAD was retitled
      Given I have backed up "Scythe" twice, and since retitled it "Scythe (2003)"
      When I open the Backups tab of "Scythe (2003)"
      Then both backups are listed, the newer one first

  Rule: Restoring a backup puts its files back in the WAD's folder

    Scenario: Going back to an earlier save
      Given I backed up "Scythe" on Monday, and have saved over "save0.dsg" since
      When I restore Monday's backup, and confirm the question
      Then "save0.dsg" is as it was on Monday
      And so are the stats and the demos in the WAD's folder

    Scenario: Restoring once the folder has gone
      Given I have a backup of "Scythe", and its folder has been cleaned away since
      When I restore it
      Then the WAD's folder is there again, with everything the backup holds

  Rule: Deleting saves is asked about first, and takes only the saves

    Scenario: Deleting them all
      Given "Scythe" has 3 saves, stats, a demo and a backup
      When I press "Delete Saves", and "Delete" to the question it asks
      Then the 3 saves are gone
      And its stats, its demo and its backup are all still there

    Scenario: Backing out of deleting my saves
      Given I have pressed "Delete Saves", and been asked "Delete 3 save files?"
      When I press Escape
      Then nothing is deleted
      And the dialog is still open
