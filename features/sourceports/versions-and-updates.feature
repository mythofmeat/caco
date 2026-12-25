Feature: Versions of a sourceport, and updates to it
  A sourceport is built from its project's latest release, unless I pick another version. What I
  picked also decides what is news to me later on: caco looks for something newer of that kind,
  says so, and leaves the building to me.

  Background:
    Given uzdoom's releases are 5.0.3, 5.0.2, 5.0.0 and 4.14.3
    And its project develops it on a branch called "trunk"

  Rule: The latest release is built, unless I pick another version

    Scenario: What there is to pick from
      Given uzdoom isn't built
      When I look at it in the Sourceports tool
      Then "Latest release (5.0.3)" is picked
      And I can pick "trunk (development)" instead, or an older release: 5.0.2, 5.0.0 or 4.14.3
      And none of its project's other branches and tags are there to pick

    Scenario Outline: A tag called "<tag>"
      A release is a tag that is a version number, after a name if it has one, and nothing after
      that. ZDoom's own old releases are in uzdoom's history, but they aren't uzdoom.

      Given uzdoom's project has also tagged something "<tag>"
      When I look at uzdoom in the Sourceports tool
      Then "<tag>" is <what it is>

      Examples:
        | tag          | what it is                                |
        | 5.0.10       | the latest release                        |
        | v5.1.0       | the latest release                        |
        | uzdoom_5.1.0 | the latest release                        |
        | 5.0.1        | an older release, between 5.0.2 and 5.0.0 |
        | 5.1.0-rc.1   | not there to pick                         |
        | x-testing    | not there to pick                         |
        | 2.8.1        | not there to pick                         |

    Scenario: A branch with the name of a release
      Given uzdoom's project has a branch called "4.14.3" too, with newer code than the release
      When I pick 4.14.3 and build it
      Then what is built is the release

    Scenario: A project that has never made a release
      Given I have a recipe for a sourceport with no releases, developed on "main"
      When I look at it in the Sourceports tool
      Then "main (development)" is picked, and there is no release to pick

    Scenario: A repository that doesn't answer
      Given uzdoom is built from an older release, 5.0.2, and its repository can't be reached
      When I look at uzdoom in the Sourceports tool
      Then it says that it couldn't check which versions there are, and why
      And all there is to pick is "Latest release" and 5.0.2
      And it offers "Try Again"

    Scenario: Picking another version than the one that is built
      Given uzdoom is built from an older release, 5.0.2, so that is what is picked in the tool
      When I pick "Latest release (5.0.3)"
      Then the tool says "Rebuild to switch to 5.0.3."
      And 5.0.2 goes on being used, and is what is picked the next time I open the tool

  Rule: What I picked decides what an update is

    Scenario Outline: Built from <what I picked>, when <what is new>
      Given uzdoom is built from <what I picked>
      When <what is new>
      Then the Sourceports tool says <what it says>

      Examples:
        | what I picked             | what is new                    | what it says                                           |
        | the latest release, 5.0.3 | 5.0.4 comes out                | "5.0.4 is out. Rebuild to update."                     |
        | the latest release, 5.0.3 | there are new changes on trunk | nothing about an update                                |
        | the latest release, 5.0.3 | the tag of 5.0.3 is moved      | nothing about an update                                |
        | trunk                     | there are new changes on trunk | "There are new changes on trunk. Rebuild to get them." |
        | an older release, 5.0.2   | 5.0.4 comes out                | nothing about an update                                |

  Rule: An update takes the place of the release it updates, and other builds are kept

    Scenario: Updating to a new release
      Given uzdoom is built from the latest release, which was 5.0.3 then and is 5.0.4 now
      When I press "Rebuild", and it is done
      Then WADs are played with 5.0.4
      And the build of 5.0.3 has been deleted

    Scenario: Going back to an older release
      Given uzdoom is built from the latest release, 5.0.3
      When I pick 5.0.2 and rebuild it
      Then WADs are played with 5.0.2
      And the build of 5.0.3 is kept

  Rule: caco says when there is an update, and never builds one by itself

    Scenario Outline: Starting caco with <which> to update
      Given there is an update to <which>
      When caco starts
      Then the status bar says "<message>"
      And it offers "Open Sourceports"
      And nothing is built unless I say so there

      Examples:
        | which                | message                                        |
        | uzdoom               | uzdoom has an update.                          |
        | uzdoom and nyan-doom | 2 sourceports have updates: nyan-doom, uzdoom. |

    Scenario: After the message has gone
      Given the status bar said that uzdoom has an update, and I did nothing about it
      When the message goes
      Then Sourceports is still marked in the sidebar
      And it stays marked until I open the Sourceports tool

    Scenario Outline: Starting caco again <when>
      Given caco <how it went> when it last looked for an update to uzdoom
      When caco starts again <when>
      Then uzdoom's repository is <asked or not>

      Examples:
        | how it went       | when          | asked or not                                   |
        | had an answer     | an hour later | not asked, and what it said last is still said |
        | had an answer     | a day later   | asked again                                    |
        | couldn't reach it | an hour later | asked again                                    |

    Scenario: Not looking for updates
      Given "Check built sourceports for updates every (days)" is 0 in Settings
      When caco starts
      Then no repository is asked, and nothing is said about updates
      And the Sourceports tool still asks when I open it
