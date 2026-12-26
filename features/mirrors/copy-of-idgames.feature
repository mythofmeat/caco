Feature: A copy of idgames
  All of idgames is about 64 GB, which is not much of a disk. With a copy on a drive or a server of
  my own, every WAD on it is there at once, and offline too. Making the copy and keeping it up to
  date is up to me. To caco it is a mirror that it only reads.

  Rule: A file on the copy is found by its place in the archive

    Scenario: Playing a WAD that is on the copy
      Given I have a copy of idgames in "/mnt/nas/idgames"
      And the file of "Sunlust" is not on this machine
      When I play "Sunlust"
      Then "levels/doom2/Ports/megawads/sunlust.zip" is copied from there, and launched
      And no public mirror is asked for it

    Scenario: A copy that a web server shares
      Given I have a copy of idgames at "https://files.example.org/idgames"
      And the file of "Sunlust" is not on this machine
      When I play "Sunlust"
      Then this is what caco downloads:
        """
        https://files.example.org/idgames/levels/doom2/Ports/megawads/sunlust.zip
        """

    Scenario: A copy of only part of the archive
      Given my copy of idgames has nothing in it but "levels"
      And "Batman Doom" is in my library, from idgames, where it is in "themes"
      When I play "Batman Doom", whose file isn't here
      Then its file is downloaded from a public mirror, and it is launched
      And nothing is said about its not being on the copy

    Scenario: A WAD that was never on idgames
      Given I have a copy of idgames
      And the file of "Lonesome Road" is not on this machine
      When I play "Lonesome Road"
      Then the "WAD Unavailable" dialog opens

  Rule: caco never writes to a copy of idgames

    Scenario: A copy that caco is told it may upload to
      Given "config.toml" says "write = true" for my copy of idgames
      When caco has a file to offer to my mirrors
      Then it isn't offered to the copy
      And there is nothing to upload to it with in the Mirrors tool, or in the Edit dialog

    Scenario: Trying a copy that isn't there
      Given there is no folder "/mnt/nas/idgames"
      When I press "Test It" for a copy of idgames there
      Then the test fails, and no such folder is made

    Scenario: Clearing the cache after playing from the copy
      Given I have played "Sunlust" from my copy of idgames
      When I delete its file from the cache, in the Storage tool
      Then "sunlust.zip" is still on the copy

  Rule: caco can tell a copy of idgames from any other folder

    Scenario Outline: Trying a folder that <has what>
      Given I have filled in "/mnt/nas" as a copy of idgames, and it <has what>
      When I press "Test It"
      Then it says "<message>"

      Examples:
        | has what                                    | message                                                                                                     |
        | has "ls-laR.gz", the listing of the archive | It's there, and its listing has 21384 uploads in it.                                                        |
        | has "levels", and no listing                | It's there, with no ls-laR.gz. caco can copy files from it, and will read its listing from a public mirror. |
        | is the folder above the copy                | Could not use it: there is no ls-laR.gz or levels folder directly under /mnt/nas                            |

    Scenario: Trying an address with no listing
      Given I have filled in an address as a copy of idgames, and there is no "ls-laR.gz" there
      When I press "Test It"
      Then the test fails, since that is all there is to know a copy by at an address

  Rule: A copy that can't be read is no reason not to play

    Scenario: The drive with the copy on it isn't mounted
      Given my copy of idgames, called "disk", is on a drive that isn't mounted
      When caco starts
      Then the status bar warns "Could not read mirror disk: /mnt/nas/idgames is not there"
      And WADs on idgames are downloaded from the public mirrors until it is back

  Rule: caco's index of idgames comes from the copy, if its listing is less than two weeks old

    Scenario: Adding a copy with a listing in it
      Given my copy of idgames has a listing from this week
      When I finish adding it in the Mirrors tool
      Then the index is brought up to date, however lately that was last done
      And the listing and the text files for it are read from the copy
