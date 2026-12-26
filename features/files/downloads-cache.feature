Feature: The WAD files on this machine
  caco downloads a WAD when I play it, and the files pile up. The Storage tool opens on its Cache
  tab, which lists every WAD's file that is here and deletes the ones I can spare. A WAD stays in
  the library without its file, and so does everything I have done with it.

  Background:
    Given the files of "Scythe" and "Sunlust" are in the cache
    And the file of "My House" is in the data directory, as caco can't fetch it again

  Rule: The Cache tab lists the file of every WAD in my library, whichever directory it is in

    Scenario: What is on the list
      When I open the Storage tool
      Then it lists the files of "My House", "Scythe" and "Sunlust", with where each is and its size
      And it says how many files that is, and what they come to

    Scenario: A file that has gone while caco was running
      Given the file of "Scythe" has been deleted since caco started, and not by caco
      When I open the Storage tool
      Then "Scythe" is listed with "missing" for its size
      And what the files come to doesn't count it

    Scenario: Nothing to list
      Given the files of all three have been deleted in the Storage tool
      When I open the Storage tool
      Then it says "No WAD files on this machine."

  Rule: Clearing leaves alone what caco can't fetch again, unless I say otherwise

    Scenario: One of them can't be fetched again
      When I press "Clear 2 Files caco Can Fetch Again" in the Storage tool
      Then the files of "Scythe" and "Sunlust" are deleted
      And the file of "My House" is still there

    Scenario: All of them can be fetched again
      Given "My House" has been uploaded to one of my mirrors since
      When I open the Storage tool
      Then the button that clears them is "Clear All (3)"

    Scenario: None of them can be fetched again
      Given the files of "Scythe" and "Sunlust" have been deleted in the Storage tool
      When I open the Storage tool
      Then it has no button that clears them all

    Scenario: Clearing everything all the same
      Given I have ticked "Include 1 file caco can't download again" in the Storage tool
      When I press "Clear All (3)"
      Then all three files are deleted
      And "My House" is lost

    Scenario: The box is only for the list it was ticked on
      Given I have ticked "Include 1 file caco can't download again" in the Storage tool
      When I delete the file of "Scythe" there
      Then the box is no longer ticked

  Rule: Deleting a file takes nothing else from its WAD, and the button says if it is for good

    Scenario: What is left of the WAD
      When I delete the file of "Scythe" in the Storage tool
      Then "Scythe" is still in my library, with its saves, its map stats and its sessions
      And its details say "Not here yet. Downloads when you play it."

    Scenario: A file that would be gone for good
      When I select "My House" in the Storage tool
      Then the button that deletes its file is "Delete Selected, for Good"
      And for "Scythe" it is "Delete Selected"
