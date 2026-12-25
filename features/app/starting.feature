Feature: Starting and closing caco
  caco opens on the library as it was left. Whatever needs a slow disk, a network or another
  machine is seen to once the window is up, and is only mentioned if there is something to say.

  Rule: There is nothing to set up before the first start

    Scenario: The very first start
      Given caco has never run on this machine
      When caco starts
      Then it makes an empty library in its data directory, and opens it
      And the Cacowards view already has every year that this caco knows of

    Scenario Outline: Finding <installed> installed
      Given no sourceport is set in Settings
      And <installed> can be found on this machine's PATH
      When caco starts
      Then my default sourceport is <default>, and my ZDoom-family sourceport is <zdoom>
      And the status bar says "Detected <default>. Change it in Settings."

      Examples: nyan-doom and its relatives are preferred, and then ZDoom's
        | installed            | default        | zdoom         |
        | uzdoom and nyan-doom | nyan-doom      | uzdoom        |
        | woof and gzdoom      | gzdoom         | gzdoom        |
        | chocolate-doom       | chocolate-doom | still not set |

    Scenario: A sourceport I have chosen myself
      Given my default sourceport is dsda-doom, which isn't installed at the moment
      And only nyan-doom can be found on this machine's PATH
      When caco starts
      Then my default sourceport is still dsda-doom

  Rule: The library looks as it did when I left it

    Scenario: Closing caco and starting it again
      Given the library was a list sorted by rating, showing only what is Unplayed
      And I had put the details panel away
      When I close caco and start it again
      Then the library is still a list sorted by rating, showing only what is Unplayed
      And the details panel is still away

    Scenario: What was only for the moment
      Given I was on the Stats view, and had typed 'tag:caco*' in the library's filter
      When I close caco and start it again
      Then the library is on the screen, with nothing typed in its filter

  Rule: A library from an older caco is copied before it is changed

    Scenario: The first start after an upgrade
      Given the library was last opened by an older caco, which kept it differently
      When caco starts
      Then the library is copied to the "backups" folder beside it
      And only then brought up to date, with everything that was in it

    Scenario: Any other start
      Given the library is already up to date
      When caco starts
      Then nothing is added to the "backups" folder

  Rule: Nothing that caco looks into as it starts holds up the window

    Scenario: A drive that has stopped answering
      Given the files of my WADs are on a network drive that has stopped answering
      When caco starts
      Then the library opens, and can be used, while caco waits for the drive

    Scenario: No network
      Given this machine is offline
      When caco starts
      Then the library opens as it always does
      And nothing is said about the idgames index or the sourceports it couldn't ask after

  Rule: Another library can be opened instead of mine

    Scenario: Starting caco with a library of its own
      When I start caco with '--db-path /tmp/test/library.db'
      Then it opens that library, and makes it if it isn't there
      And that library's log, and the copy made of it before an upgrade, go in "/tmp/test"
      But everything else, such as saves, settings and the cache, is where my own library has it
